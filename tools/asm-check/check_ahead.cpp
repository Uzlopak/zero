#include "check_ahead.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "asm_message.hpp"
#include "asm_uses.hpp"
#include "check_latency_load.hpp"
#include "check_map.hpp"
#include <algorithm>
#include <bitset>
#include <format>
#include <set>

namespace zero {
namespace {
// A load takes 300-500 clocks and a thread issues an instruction every 2.6: a turn of fewer than this many ends first.
constexpr size_t kTurnWork=100;
// $0 to $15, with 256 registers too: the assembler refuses a higher one for this chip.
constexpr size_t kTokens=16;
using Slots=std::bitset<kSlots>;

bool memory_load(const AsmInstruction& in) {
  const auto message=asm_message(in);
  return global_load(in) && message && message->load() && message->response;
}

// A barrier or fence inside: a later turn's loads may have to stay behind it.
bool orders(const AsmInstruction& in) {
  if (in.base=="sync") return in.opcode=="sync.bar" || in.opcode=="sync.fence";
  const auto message=asm_message(in);
  return in.opcode=="send.gtwy" || (message && !message->load() && !message->store() && !message->atomic());
}

// Whether the load at `from` is waited for on every way back to the start of the loop.
bool waited(const AsmProgram& program, const AsmLoop& loop, size_t header, size_t from) {
  std::set<size_t> seen;
  std::vector<size_t> open{from};
  while (!open.empty()) {
    const size_t at=open.back();
    open.pop_back();
    for (const size_t n:asm_successors(program,at)) {
      // Back at the start is the next turn, even where the first instruction there waits.
      if (n==header) return false;
      if (!loop.body.contains(n) || waits_for(program.code[n],*program.code[from].token)) continue;
      if (seen.insert(n).second) open.push_back(n);
    }
  }
  return true;
}

// Whether an address or a way out of the loop comes from what the loop loads.
bool follows_loads(const AsmProgram& program, const std::vector<AsmUse>& uses, const AsmLoop& loop, size_t header) {
  bool follows=false;
  std::unordered_map<uint64_t,Slots> states;
  asm_flow(states,header,Slots{},[&](uint64_t node, const Slots& loaded, const auto& emit) {
    const size_t at=size_t(node);
    const AsmUse& use=uses[at];
    const bool load=memory_load(program.code[at]);
    bool from=false;
    for (const AsmRead& read:use.reads) {
      const bool hit=std::ranges::any_of(read.slots,[&](uint32_t slot) { return loaded[slot]; });
      from=from || hit;
      if (hit && load && read.operand==1) follows=true;
    }
    const auto next=asm_successors(program,at);
    const bool leaves=std::ranges::any_of(next,[&](size_t n) { return !loop.body.contains(n); });
    if (from && leaves) follows=true;
    Slots state=loaded;
    for (const uint32_t slot:use.writes) {
      if (load || from) state.set(slot);
      else if (!use.predicated) state.reset(slot);
    }
    for (const size_t n:next) if (loop.body.contains(n)) emit(n,state);
  });
  return follows;
}
}

Result<std::vector<Finding>> check_ahead(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  ZERO_ASSIGN(uses,asm_uses(program));
  const auto loops=asm_loops(program);
  for (const auto& [header,loop]:loops) {
    const bool inner=std::ranges::none_of(loops,[&](const auto& other) { return other.first!=header && loop.body.contains(other.first); });
    if (!inner || std::ranges::any_of(loop.body,[&](size_t at) { return orders(program.code[at]); })) continue;
    std::vector<size_t> loads;
    std::set<uint32_t> taken;
    size_t work=0, registers=0;
    for (const size_t at:loop.body) {
      const auto& in=program.code[at];
      if (in.token) taken.insert(*in.token);
      work+=works(in);
      if (memory_load(in)) loads.push_back(at), registers+=asm_message(in)->response;
    }
    if (loads.empty() || work>=kTurnWork || taken.size()+loads.size()>kTokens) continue;
    if (!std::ranges::all_of(loads,[&](size_t at) { return waited(program,loop,header,at); })) continue;
    if (follows_loads(program,uses,loop,header)) continue;
    const size_t end=program.code[*loop.latches.rbegin()].line;
    ZERO_ASSIGN(map,register_map(program,info.grf,program.code[header].line,end));
    const size_t free=size_t(std::ranges::count(map.state,'.'));
    if (free<registers) continue;
    findings.push_back({program.code[loads.front()].line,"ahead",AsmLevel::speed,std::format(
        "a turn of the loop to line {} does {} instructions and waits for its own {} of global memory, which take 300-500 clocks: "
        "their addresses do not come from loads, and {} registers and {} tokens are free to send the next turn's ahead",end,work,
        loads.size()==1 ? std::string("load") : std::format("{} loads",loads.size()),free,kTokens-taken.size()),end,{}});
  }
  std::ranges::sort(findings,{},&Finding::line);
  return findings;
}
}
