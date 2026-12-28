#include "check_memory.hpp"
#include "asm_cfg.hpp"
#include "asm_lanes.hpp"
#include "asm_message.hpp"
#include <algorithm>
#include <array>
#include <format>

namespace zero {
namespace {
constexpr uint32_t kCacheLine=64, kPage=4096, kBanks=16;
constexpr uint32_t kCompareExchange=0x12, kCompareExchangeFloat=0x17;
}

Result<std::vector<Finding>> check_lanes(const AsmProgram& program, const AsmInfo& info) {
  ZERO_ASSIGN(strides,asm_strides(program,info));
  const auto looped=asm_in_loops(program);
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    const auto message=asm_message(in);
    // A predicate is how a gather stops at the end of a buffer, which a block message cannot.
    if (!message || message->memory==AsmMemory::tgm || !(message->load() || message->store()) || message->transposed ||
        in.lanes<2 || !in.predicate_flag.empty() || !strides[i] || strides[i]->scaled) continue;
    const int64_t each=int64_t(message->element_bytes)*message->count, step=strides[i]->step;
    if (step==each) {
      const bool block=message->element_bytes>=4 && message->count==1;
      findings.push_back({in.line,"lanes",block ? AsmLevel::speed : AsmLevel::report,
          std::format("lanes take neighbouring {}-byte pieces: one block message with one address {}",each,
              block ? "does the same" : "would move them, to be unpacked"),0,{}});
    } else if (message->load() && step>=kPage && !(step&(step-1)))
      findings.push_back({in.line,"lanes",AsmLevel::speed,
          std::format("lanes {} bytes apart, a large power of two: they all want the same cache sets",step),0,{}});
    else if (message->load() && step>=kCacheLine && looped[i])
      findings.push_back({in.line,"lanes",AsmLevel::report,
          std::format("each lane reads its own cache line, {} bytes apart",step),0,{}});
  }
  return findings;
}

Result<std::vector<Finding>> check_slm_banks(const AsmProgram& program, const AsmInfo& info) {
  ZERO_ASSIGN(strides,asm_strides(program,info));
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    const auto message=asm_message(in);
    if (!message || message->memory!=AsmMemory::slm || message->transposed || in.lanes<2 || !strides[i] ||
        strides[i]->scaled || !strides[i]->step || strides[i]->step%4) continue;
    const uint32_t dwords=std::max(1u,message->element_bytes*message->count/4);
    std::array<uint32_t,kBanks> held{};
    for (uint32_t lane=0;lane<in.lanes;++lane)
      for (uint32_t d=0;d<dwords;++d) {
        const int64_t bank=(int64_t(lane)*(strides[i]->step/4)+d)%int64_t(kBanks);
        ++held[size_t(bank<0 ? bank+kBanks : bank)];
      }
    const uint32_t most=*std::ranges::max_element(held), least=(in.lanes*dwords+kBanks-1)/kBanks;
    if (most>least)
      findings.push_back({in.line,"slmbank",AsmLevel::speed,
          std::format("SLM lanes {} bytes apart: {} dwords fall on one bank, {} would with neighbours",
              strides[i]->step,most,least),0,{}});
  }
  return findings;
}

Result<std::vector<Finding>> check_atomics(const AsmProgram& program, const AsmInfo& info) {
  ZERO_ASSIGN(strides,asm_strides(program,info));
  const auto looped=asm_in_loops(program);
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    const auto message=asm_message(in);
    if (!message || !message->atomic()) continue;
    if (message->memory==AsmMemory::slm && looped[i])
      findings.push_back({in.line,"atomics",AsmLevel::report,
          "an SLM atomic every round: bins that fit in registers are counted faster there",0,{}});
    if (message->memory!=AsmMemory::ugm) continue;
    const size_t before=findings.size();
    // A predicate may leave one lane to do it.
    if (in.lanes>1 && in.predicate_flag.empty() && strides[i] && !strides[i]->scaled && !strides[i]->step)
      findings.push_back({in.line,"atomics",AsmLevel::speed,
          "all lanes update one global address, one after the other: combine them in registers first",0,{}});
    if ((message->code==kCompareExchange || message->code==kCompareExchangeFloat) && looped[i])
      findings.push_back({in.line,"atomics",AsmLevel::speed,
          "a compare-exchange in a loop retries under contention: use a native atomic on a sum per group",0,{}});
    if (looped[i] && findings.size()==before)
      findings.push_back({in.line,"atomics",AsmLevel::report,
          "a global atomic every round: where many threads hit few addresses, collect in SLM and update once a group",0,{}});
  }
  return findings;
}
}
