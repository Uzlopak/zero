#pragma once
#include "core/penalties.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

namespace zero {
// A sequence owns its history and scratch. Each selection graph caches a batch
// bound to its own projection, greedy partials and picks. Submissions are serial.
class Qwen4Penalties {
 public:
  [[nodiscard]] static Result<std::unique_ptr<Qwen4Penalties>> create(
      ZeContext&,const std::string& directory,uint32_t vocab,uint32_t positions,uint32_t max_rows);
  [[nodiscard]] Status update(std::span<const uint32_t> tokens,uint32_t rows,PenaltyParams);
  void rewind(size_t length) { if (mirrored_>length) mirrored_=length; }
  [[nodiscard]] Status prepare(std::optional<ZeBatch>&,const ZeBuffer& logits,const ZeBuffer& partials,
                               const ZeBuffer& picks,uint32_t rows);
  const ZeBuffer& original() const { return original_; }
  const ZeKernelInfo& info() const { return adjust_.kernel.info(); }
 private:
  Qwen4Penalties(ZeContext& context,uint32_t vocab,Qwen4ZeKernel adjust,Qwen4ZeKernel greedy)
      : context_(context),vocab_(vocab),adjust_(std::move(adjust)),greedy_(std::move(greedy)) {}
  ZeContext& context_;
  uint32_t vocab_;
  size_t mirrored_=0;
  Qwen4ZeKernel adjust_,greedy_;
  ZeBuffer history_,params_,counts_,original_;
};
}
