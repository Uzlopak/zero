#include "check_shared.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "asm_message.hpp"
#include "asm_uses.hpp"
#include "check_pairs_effects.hpp"
#include "check_pairs_entry.hpp"
#include <algorithm>
#include <format>

namespace zero {
namespace { constexpr uint32_t kCacheLine=64; }

Result<std::vector<Finding>> check_shared(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  if (info.eufusion_off || program.code.empty()) return findings;
  std::vector<std::vector<Effect>> effects;
  for (const auto& in:program.code) {
    auto effect=thread_effects(in);
    if (!effect) return failure("line "+std::to_string(in.line)+": "+effect.error().message);
    effects.push_back(std::move(*effect));
  }
  std::unordered_map<uint64_t,ThreadUnits> states;
  asm_flow(states,0,pair_entry(program,info),[&](uint64_t at, const ThreadUnits& incoming, const auto& emit) {
    ThreadUnits state=incoming;
    thread_step(program.code[at],effects[at],state);
    pair_loaded_ids(program.code[at],info,state);
    for (const size_t next:asm_successors(program,at)) emit(next,state);
  });
  const auto looped=asm_in_loops(program);
  ZERO_ASSIGN(uses,asm_uses(program));
  const auto loops=asm_loops(program);
  // The global loads in loops, and whether the two of a pair send one with different addresses.
  struct Load { size_t at=0; bool differs=false; uint32_t bytes=0; };
  std::vector<Load> loads;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    const auto message=asm_message(in);
    if (!looped[i] || !states.contains(i) || !message || message->memory!=AsmMemory::ugm || !message->load() ||
        in.operands[1].file!=AsmFile::grf) continue;
    const auto& state=states.at(i);
    // The address, and where the extended descriptor is in a0, the surface.
    bool differs=std::ranges::any_of(asm_whole(in.operands[1].reg,message->payload),[&](uint32_t u) { return state[u]; });
    if (in.operands[3].file==AsmFile::address) {
      ZERO_ASSIGN(surface,asm_units(in.operands[3],1,false));
      differs=differs || std::ranges::any_of(surface.touched,[&](uint32_t u) { return state[u]; });
    }
    loads.push_back({i,differs,message->element_bytes*message->count*(message->transposed ? 1 : in.lanes)});
  }
  // A load whose result nothing reads, of a surface in a0 and split between the two, has the lines under way for both.
  const auto ahead=[&](size_t shared) {
    return std::ranges::any_of(loads,[&](const Load& load) {
      const auto& surface=program.code[load.at].operands[3];
      return load.differs && surface.file==AsmFile::address && surface.text==program.code[shared].operands[3].text &&
          std::ranges::any_of(loops,[&](const auto& loop) {
            return loop.second.body.contains(load.at) && loop.second.body.contains(shared);
          }) && !asm_result_read(program,uses,load.at);
    });
  };
  for (const Load& load:loads) {
    const auto& in=program.code[load.at];
    if (load.differs || !asm_message(in)->response) continue;
    const bool early=ahead(load.at);
    findings.push_back({in.line,"shared",load.bytes<kCacheLine || early ? AsmLevel::report : AsmLevel::speed,std::format(
        "both threads of a pair load the same {} bytes: {}",load.bytes,early ?
        "a load of this surface split between them may have the lines in the cache by then" :
        "split the lines between them, share rows by dpasw, or use SLM"),0,{}});
  }
  return findings;
}
}
