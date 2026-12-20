#pragma once
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

namespace zero {
class SafeTensorsFile;
namespace asr {
// Layer 0 norm, Q, K, V, output, each in checkpoint weight/bias order.
using AttentionTensors = std::array<std::span<const uint8_t>, 10>;
[[nodiscard]] Result<AttentionTensors> attention_tensors(const SafeTensorsFile& file);

// One recording per call. Batches sharing this workspace must execute serially.
class EncoderAttention {
public:
  [[nodiscard]] static Result<EncoderAttention> create(ZeContext& ctx, const std::string& dir,
                                                       const AttentionTensors& tensors);
  [[nodiscard]] Status record(ZeBatch& batch, const ZeBuffer& input, const ZeBuffer& output, uint32_t rows) const;
  size_t scratch_bytes() const { return hidden_.size() + qkv_.size(); }

private:
  EncoderAttention(Qwen4ZeKernel norm, Qwen4ZeKernel linear, Qwen4ZeKernel attention)
      : norm_(std::move(norm)), linear_(std::move(linear)), attention_(std::move(attention)) {}
  Qwen4ZeKernel norm_, linear_, attention_;
  ZeBuffer norm_weight_, norm_bias_, qkv_weight_, qkv_bias_, out_weight_, out_bias_, hidden_, qkv_;
};
} // namespace asr
} // namespace zero
