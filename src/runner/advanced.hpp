#pragma once
#include "core/filters.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

namespace zero {
inline constexpr uint32_t kSamplerBlocks=32,kBasicFilterSlot=5;
// A cached selection graph binds fixed buffers. The control block points to
// the current request's variable-size breaker list and token-history window.
class Qwen4Advanced {
 public:
  [[nodiscard]] static Result<std::unique_ptr<Qwen4Advanced>> create(ZeContext&,const std::string& directory,
      uint32_t vocab,const ZeBuffer& metadata,const ZeBuffer& bytes);
  [[nodiscard]] Status configure(const SamplingFilters&);
  [[nodiscard]] Status update(std::span<const uint32_t> tokens,uint32_t rows);
  bool compact() const { return compact_; }
  bool dense_typical() const { return dense_typical_; }
  [[nodiscard]] Status record(ZeBatch&,const ZeKernel& chain,const ZeKernel& shortlist,
                              const ZeBuffer& logits,uint32_t rows);
 private:
  Qwen4Advanced(ZeContext& ctx,uint32_t vocab,const ZeBuffer& metadata,const ZeBuffer& bytes,
                Qwen4ZeKernel dry,Qwen4ZeKernel compact_kernel,Qwen4ZeKernel typical_kernel)
    :context_(ctx),vocab_(vocab),metadata_(metadata),bytes_(bytes),dry_(std::move(dry)),
     compact_kernel_(std::move(compact_kernel)),typical_kernel_(std::move(typical_kernel)){}
  ZeContext& context_;
  uint32_t vocab_,window_=0;
  const ZeBuffer &metadata_,&bytes_;
  bool compact_=false,dense_typical_=false;
  Qwen4ZeKernel dry_,compact_kernel_,typical_kernel_;
  ZeBuffer candidates_,fallback_;
  ZeBuffer settings_,control_,lengths_,history_,breaks_,patterns_;
};
}
