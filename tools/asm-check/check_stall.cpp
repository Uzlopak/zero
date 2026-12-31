#include "check_stall.hpp"
#include "asm_access.hpp"
#include "asm_cfg.hpp"
#include "asm_message.hpp"
#include "asm_schedule.hpp"
#include <array>
#include <format>

namespace zero {
namespace {
// Tenths of a clock, of studio/_opcodes/timing.md: SIMD8 on a thread alone. Stretches that would save less are left out.
constexpr uint32_t kAlu=90, kThree=110, kMath=180, kGap=26, kMathGap=40, kWorth=200;
// Global memory answers after 300 clocks at the soonest (the oneAPI guide, 298-301). Work that takes no longer, between
// a load's send and the wait for its data, costs nothing where it stands, and behind the wait it would.
constexpr uint32_t kHidden=3000;

// What one instruction costs: more than a register of results is issued as that many.
AsmStep step_of(const AsmInstruction& in, AsmAccess access) {
  constexpr std::array<std::string_view,7> kThrees{"mad","madm","add3","bfn","dp4a","bfe","bfi2"};
  const bool math=in.base=="math";
  uint32_t registers=1;
  if (!in.operands.empty() && !in.operands[0].type.empty())
    registers=std::max(1u,(in.lanes*asm_type_bytes(in.operands[0].type)+kRegisterBytes-1)/kRegisterBytes);
  access.reads.insert(access.reads.end(),access.guard.begin(),access.guard.end());
  return {math ? kMath : std::ranges::contains(kThrees,in.base) ? kThree : kAlu,(math ? kMathGap : kGap)*registers,
      std::move(access.reads),std::move(access.writes)};
}

// Registers reached through a0, and cr0 and its like, are not seen in the registers a line names: nothing moves past them.
bool hidden(const AsmInstruction& in) {
  return std::ranges::any_of(in.operands,[](const AsmOperand& o) { return o.indirect || o.file==AsmFile::special; });
}

// A straight stretch: its instructions, with what each costs and touches.
struct Stretch { std::vector<size_t> at; std::vector<AsmStep> steps; };

Result<std::vector<Stretch>> stretches_of(const AsmProgram& program) {
  std::vector<Stretch> found;
  Stretch open;
  const auto close=[&] {
    if (open.steps.size()>1) found.push_back(std::move(open));
    open={};
  };
  std::vector<uint32_t> loading;   // the tokens of global loads sent and not yet waited for
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if (in.labelled) { close(); loading.clear(); }
    if (std::ranges::any_of(in.result_waits,[&](uint32_t t) { return std::ranges::contains(loading,t); })) {
      if (!open.steps.empty() && asm_schedule(open.steps).written<=kHidden) open={};
      close();
      loading.clear();
    }
    if (in.token) {
      std::erase(loading,*in.token);
      const auto message=asm_message(in);
      if (message && message->load() && message->memory==AsmMemory::ugm) loading.push_back(*in.token);
    }
    // A wait for a message or for earlier lines: after a reorder the waits are written anew.
    if (in.base=="sync" && in.opcode!="sync.bar") continue;
    if (hidden(in)) { close(); continue; }
    ZERO_ASSIGN(access,asm_access(in));
    if (access.boundary || access.opaque || in.has_tag("EOT")) { close(); continue; }
    open.at.push_back(i);
    open.steps.push_back(step_of(in,std::move(access)));
  }
  close();
  return found;
}
}

Result<StallOrder> stall_order(const AsmProgram& program, size_t line) {
  ZERO_ASSIGN(stretches,stretches_of(program));
  for (const Stretch& stretch:stretches) {
    const size_t first=program.code[stretch.at.front()].line, last=program.code[stretch.at.back()].line;
    if (line<first || line>last) continue;
    std::vector<uint32_t> order;
    const auto times=asm_schedule(stretch.steps,&order);
    StallOrder found{first,last,times.written/10,times.moved/10,{}};
    for (const uint32_t i:order) found.lines.push_back(program.code[stretch.at[i]].line);
    return found;
  }
  return failure("no straight stretch of two instructions or more holds line "+std::to_string(line));
}

Result<std::vector<Finding>> check_stall(const AsmProgram& program, const AsmInfo&) {
  const auto looped=asm_in_loops(program);
  ZERO_ASSIGN(stretches,stretches_of(program));
  struct Slow { size_t first=0, last=0; uint32_t saved=0; bool looped=false; };
  std::vector<Slow> slow;
  for (const Stretch& stretch:stretches) {
    const auto times=asm_schedule(stretch.steps);
    const uint32_t saved=times.written>times.moved ? times.written-times.moved : 0;
    if (saved>=kWorth) slow.push_back({stretch.at.front(),stretch.at.back(),saved,bool(looped[stretch.at.front()])});
  }

  std::vector<Finding> findings;
  for (const bool loop:{true,false}) {
    uint32_t total=0, count=0;
    const Slow* most=nullptr;
    for (const Slow& stretch:slow) {
      if (stretch.looped!=loop) continue;
      total+=stretch.saved;
      ++count;
      if (!most || stretch.saved>most->saved) most=&stretch;
    }
    if (!most) continue;
    const size_t line=program.code[most->first].line;
    findings.push_back({line,"stall",AsmLevel::report,std::format("up to {} clocks a thread {}, "
        "in {} stretch{} of straight code, pass in waiting for results that independent instructions could fill: the most, "
        "{}, from this line to line {} (asm-check --order {} prints an order for it). Moving them keeps the bits; other "
        "threads of the EU fill part of it already",total/10,loop ? "in one turn of each loop" : "once",count,
        count==1 ? "" : "es",most->saved/10,program.code[most->last].line,line),program.code[most->last].line,{}});
  }
  std::ranges::sort(findings,{},&Finding::line);
  return findings;
}
}
