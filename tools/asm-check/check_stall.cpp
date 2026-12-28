#include "check_stall.hpp"
#include "asm_access.hpp"
#include "asm_cfg.hpp"
#include "asm_schedule.hpp"
#include <array>
#include <format>

namespace zero {
namespace {
// Tenths of a clock, of studio/_opcodes/timing.md: SIMD8 on a thread alone. Stretches that would save less are left out.
constexpr uint32_t kAlu=90, kThree=110, kMath=180, kGap=26, kMathGap=40, kWorth=200;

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

struct Stretch { size_t first=0, last=0; uint32_t saved=0; bool looped=false; };
}

Result<std::vector<Finding>> check_stall(const AsmProgram& program, const AsmInfo&) {
  const auto looped=asm_in_loops(program);
  std::vector<Stretch> stretches;
  std::vector<AsmStep> steps;
  Stretch open;
  const auto close=[&] {
    if (steps.size()>1) {
      const auto times=asm_schedule(steps);
      open.saved=times.written>times.moved ? times.written-times.moved : 0;
      if (open.saved>=kWorth) stretches.push_back(open);
    }
    steps.clear();
  };
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if (in.labelled) close();
    // A wait for a message or for earlier lines: after a reorder the waits are written anew.
    if (in.base=="sync" && in.opcode!="sync.bar") continue;
    if (hidden(in)) { close(); continue; }
    ZERO_ASSIGN(access,asm_access(in));
    if (access.boundary || access.opaque || in.has_tag("EOT")) { close(); continue; }
    if (steps.empty()) open={i,i,0,bool(looped[i])};
    open.last=i;
    steps.push_back(step_of(in,std::move(access)));
  }
  close();

  std::vector<Finding> findings;
  for (const bool loop:{true,false}) {
    uint32_t total=0, count=0;
    const Stretch* most=nullptr;
    for (const Stretch& stretch:stretches) {
      if (stretch.looped!=loop) continue;
      total+=stretch.saved;
      ++count;
      if (!most || stretch.saved>most->saved) most=&stretch;
    }
    if (!most) continue;
    findings.push_back({program.code[most->first].line,"stall",AsmLevel::report,std::format("up to {} clocks a thread {}, "
        "in {} stretch{} of straight code, pass in waiting for results that independent instructions could fill: the most, "
        "{}, from this line to line {}. Moving them keeps the bits; other threads of the EU fill part of it already",
        total/10,loop ? "in one turn of each loop" : "once",count,count==1 ? "" : "es",most->saved/10,
        program.code[most->last].line),program.code[most->last].line,{}});
  }
  std::ranges::sort(findings,{},&Finding::line);
  return findings;
}
}
