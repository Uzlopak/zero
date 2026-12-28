#include "check_shared.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "asm_message.hpp"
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
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    const auto message=asm_message(in);
    if (!looped[i] || !states.contains(i) || !message || message->memory!=AsmMemory::ugm || !message->load() ||
        !message->response || in.operands[1].file!=AsmFile::grf) continue;
    const auto& state=states.at(i);
    // The address, and where the extended descriptor is in a0, the surface.
    bool differs=std::ranges::any_of(asm_whole(in.operands[1].reg,message->payload),[&](uint32_t u) { return state[u]; });
    if (in.operands[3].file==AsmFile::address) {
      ZERO_ASSIGN(surface,asm_units(in.operands[3],1,false));
      differs=differs || std::ranges::any_of(surface.touched,[&](uint32_t u) { return state[u]; });
    }
    const uint32_t bytes=message->element_bytes*message->count*(message->transposed ? 1 : in.lanes);
    if (!differs)
      findings.push_back({in.line,"shared",bytes<kCacheLine ? AsmLevel::report : AsmLevel::speed,std::format(
          "both threads of a pair load the same {} bytes: split the lines between them, share rows by dpasw, or use SLM",bytes),
          0,{}});
  }
  return findings;
}
}
