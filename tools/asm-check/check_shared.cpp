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
namespace {
constexpr uint32_t kCacheLine=64;

// Whether a dpas takes what the load at `at` brought, or a value computed from it, as its last operand: the only one
// dpasw shares.
bool feeds_shared_operand(const AsmProgram& program, const std::vector<AsmUse>& uses, size_t at) {
  AsmList brought;
  for (const uint32_t slot:uses[at].writes)
    if (slot<kSlotFlag) brought.push_back(slot);
  if (brought.empty() || at+1>=program.code.size()) return false;
  bool feeds=false;
  std::unordered_map<uint64_t,AsmList> states;
  asm_flow(states,at+1,brought,[&](uint64_t node, const AsmList& incoming, const auto& emit) {
    const auto& in=program.code[node];
    const auto held=[&](uint32_t slot) { return std::ranges::binary_search(incoming,slot); };
    bool reads=false;
    for (const auto& source:uses[node].reads)
      if (std::ranges::any_of(source.slots,held)) {
        reads=true;
        feeds=feeds || (in.base=="dpas" && source.operand==3);
      }
    // A message's answer and a matrix sum are not the loaded data; the load itself brings it again.
    const bool carries=node==at || (reads && !in.base.starts_with("send") && !in.base.starts_with("dpas"));
    AsmList left;
    for (const uint64_t slot:incoming)
      if (uses[node].predicated || !std::ranges::binary_search(uses[node].writes,uint32_t(slot))) left.push_back(slot);
    if (carries) {
      AsmList written;
      for (const uint32_t slot:uses[node].writes)
        if (slot<kSlotFlag) written.push_back(slot);
      static_cast<void>(asm_join(left,written));
    }
    if (left.empty()) return;
    for (const size_t next:asm_successors(program,node)) emit(next,left);
  });
  return feeds;
}
}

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
  // The global loads in loops, whether the two of a pair send one with different addresses, and whether its predicate
  // may differ between them, so that it may already go to one of the two.
  struct Load { size_t at=0; bool differs=false, chosen=false; uint32_t bytes=0; };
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
    const auto& flag=in.predicate_flag;
    const bool chosen=!flag.empty() && state[asm_flag_unit(uint32_t(flag[1]-'0'),uint32_t(flag[3]-'0'))];
    loads.push_back({i,differs,chosen,message->element_bytes*message->count*(message->transposed ? 1 : in.lanes)});
  }
  // Splitting shared lines gained in matrix kernels (`dit_attn`, `dit_gemm`); in vector loops even a thread that loaded
  // nothing shared was no faster (`studio/dense_q6k`).
  const auto beside_matrix=[&](size_t shared) {
    return std::ranges::any_of(loops,[&](const auto& loop) {
      return loop.second.body.contains(shared) && std::ranges::any_of(loop.second.body,[&](size_t i) {
        return program.code[i].base=="dpas" || program.code[i].base=="dpasw";
      });
    });
  };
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
    const bool early=ahead(load.at), matrix=beside_matrix(load.at);
    const bool speed=load.bytes>=kCacheLine && !early && !load.chosen && matrix;
    const std::string advice=load.chosen ? "its predicate may already give the load to one of them" :
        early ? "a load of this surface split between them may have the lines in the cache by then" :
        feeds_shared_operand(program,uses,load.at) ? "split the lines between them, share rows by dpasw, or use SLM" :
        matrix ? "split the lines between them, or use SLM" :
        "no dpas in the loop, where sharing them has measured level";
    findings.push_back({in.line,"shared",speed ? AsmLevel::speed : AsmLevel::report,
        std::format("both threads of a pair load the same {} bytes: {}",load.bytes,advice),0,{}});
  }
  return findings;
}
}
