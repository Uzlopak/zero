#include "qwen-asr/encoder.hpp"
#include "qwen-asr/encoder_ops.hpp"
#include "qwen-asr/config.hpp"
#include "format/safetensors.hpp"
#include <algorithm>
#include <cstring>

namespace zero::asr {
namespace {
constexpr uint32_t window = 104, width = 896, stride = width * 2;

// Transpose pairs of BF16 weights directly from the file mapping. Each SIMD8
// lane reads one adjacent output channel at the same pair of input channels.
Status pack(ZeContext& ctx, ZeBuffer& dest, size_t projection, std::span<const uint8_t> source) {
  constexpr size_t tile = 128;
  std::vector<uint32_t> pairs(tile / 2 * width);
  for (size_t base = 0; base < width; base += tile) {
    for (size_t c = 0; c < width; ++c)
      for (size_t k = 0; k < tile; k += 2)
        std::memcpy(&pairs[k / 2 * width + c], source.data() + c * stride + (base + k) * 2, 4);
    ZERO_CHECK(ctx.copy(dest.data<uint8_t>() + (projection * width + base) * stride, pairs.data(), tile * stride));
  }
  return {};
}
} // namespace

Result<AttentionTensors> attention_tensors(const SafeTensorsFile& file) {
  ZERO_CHECK(validate_weights(file));
  AttentionTensors result;
  constexpr const char* names[] = {"self_attn_layer_norm", "self_attn.q_proj", "self_attn.k_proj",
                                   "self_attn.v_proj", "self_attn.out_proj"};
  for (size_t i = 0; i < result.size(); ++i) {
    ZERO_ASSIGN(
        t, file.find(std::string("thinker.audio_tower.layers.0.") + names[i / 2] + (i % 2 ? ".bias" : ".weight")));
    result[i] = t->bytes;
  }
  return result;
}

Result<EncoderAttention> EncoderAttention::create(ZeContext& ctx, const std::string& dir,
                                                  const AttentionTensors& tensors) {
  for (size_t i = 0; i < tensors.size(); ++i)
    if (tensors[i].size() != (i >= 2 && i % 2 == 0 ? width * stride : stride))
      return failure("invalid ASR encoder attention tensor size", ErrorCode::validation);
  ZERO_ASSIGN(norm, Qwen4ZeKernel::load(ctx, dir, "asr_encoder_norm"));
  ZERO_ASSIGN(linear, Qwen4ZeKernel::load(ctx, dir, "asr_encoder_linear"));
  ZERO_ASSIGN(attention, Qwen4ZeKernel::load(ctx, dir, "asr_encoder_attention"));
  for (const auto* k : {&norm.kernel, &linear.kernel, &attention.kernel})
    if (k->info().spill_bytes || k->info().private_bytes || k->info().subgroup_size != 8)
      return failure("ASR attention requires spill-free SIMD8 kernels", ErrorCode::unsupported);
  EncoderAttention result(std::move(norm), std::move(linear), std::move(attention));
  const auto allocate = [&](size_t bytes) { return ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled); };
  const auto upload = [&](ZeBuffer& w, ZeBuffer& b, size_t start, size_t projections) -> Status {
    ZERO_ASSIGN(weights, allocate(tensors[start].size() * projections));
    ZERO_ASSIGN(bias, allocate(stride * projections));
    for (size_t i = 0; i < projections; ++i) {
      auto source = tensors[start + 2 * i];
      if (start)
        ZERO_CHECK(pack(ctx, weights, i, source));
      else
        ZERO_CHECK(ctx.copy(weights.mapped(), source.data(), stride));
      ZERO_CHECK(ctx.copy(bias.data<uint8_t>() + i * stride, tensors[start + 2 * i + 1].data(), stride));
    }
    weights.mark_weights();
    bias.mark_weights();
    w = std::move(weights);
    b = std::move(bias);
    return {};
  };
  ZERO_CHECK(upload(result.norm_weight_, result.norm_bias_, 0, 1));
  ZERO_CHECK(upload(result.qkv_weight_, result.qkv_bias_, 2, 3));
  ZERO_CHECK(upload(result.out_weight_, result.out_bias_, 8, 1));
  ZERO_ASSIGN(hidden, allocate(window * stride));
  ZERO_ASSIGN(qkv, allocate(3 * window * stride));
  result.hidden_ = std::move(hidden);
  result.qkv_ = std::move(qkv);
  return result;
}

Status EncoderAttention::record(ZeBatch& batch, const ZeBuffer& input, const ZeBuffer& output,
                                uint32_t rows) const {
  const size_t bytes = size_t(rows) * stride;
  const auto x = uintptr_t(input.mapped()), y = uintptr_t(output.mapped());
  if (!rows || rows > 65536 || (x <= y ? y - x : x - y) < bytes)
    return failure("invalid ASR attention length or alias", ErrorCode::validation);
  for (const auto* b : {&input, &output})
    if (b->allocation_context() != hidden_.allocation_context() || uintptr_t(b->mapped()) % 2 ||
        b->size() < bytes || b->size() > UINT32_MAX)
      return failure("invalid ASR attention buffer", ErrorCode::validation);
  for (uint32_t first = 0; first < rows; first += window) {
    const auto n = std::min(rows - first, window);
    batch.set_section("asr.encoder.0.window." + std::to_string(first / window));
    ZERO_CHECK(record_encoder_norm(batch, norm_.kernel, input, norm_weight_, norm_bias_, hidden_, first, n));
    ZERO_CHECK(record_encoder_linear(batch, linear_.kernel, hidden_, qkv_weight_, qkv_bias_, nullptr, qkv_, 0, n));
    // The projected Q/K/V planes are consumed in place. The context replaces
    // the normalized values after their last read by the QKV projection.
    ZERO_CHECK(record_encoder_attention(batch, attention_.kernel, qkv_, hidden_, n));
    ZERO_CHECK(
        record_encoder_linear(batch, linear_.kernel, hidden_, out_weight_, out_bias_, &input, output, first, n));
  }
  return {};
}
} // namespace zero::asr
