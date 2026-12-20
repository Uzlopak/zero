#pragma once
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

namespace zero {
class SafeTensorsFile;
namespace asr {
// Checkpoint order, BF16 OIHW convolutions followed by the bias-free projection.
using StemTensors = std::array<std::span<const uint8_t>,7>;
[[nodiscard]] Result<StemTensors> stem_tensors(const SafeTensorsFile& file);

// One reusable workspace per serial queue. The stem, mel and output allocations
// must outlive all recorded batches. Scratch is independent of audio duration.
class Stem {
 public:
  [[nodiscard]] static Result<Stem> create(ZeContext& ctx, const std::string& dir, const StemTensors& tensors);
  // Four dispatches per 100 frames. FP32 [128,frames] -> BF16 [live rows,896].
  [[nodiscard]] Status record(ZeBatch& batch, const ZeBuffer& mel, const ZeBuffer& output, uint32_t frames, uint32_t skip_rows=0) const;
  size_t scratch_bytes() const { return first_.size()+second_.size(); }
 private:
  Stem(Qwen4ZeKernel input, Qwen4ZeKernel conv, Qwen4ZeKernel project, Qwen4ZeKernel single)
    : input_(std::move(input)),conv_(std::move(conv)),project_(std::move(project)),single_(std::move(single)) {}
  Qwen4ZeKernel input_,conv_,project_,single_;
  std::array<ZeBuffer,7> weights_;
  ZeBuffer gelu_,positions_,first_,second_;
};
}
}
