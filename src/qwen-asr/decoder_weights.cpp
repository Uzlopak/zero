#include "qwen-asr/decoder.hpp"
#include "qwen-asr/weights.hpp"
#include "format/safetensors.hpp"
#include <algorithm>
#include <cstring>

namespace zero::asr {
namespace {

// Pack directly from the file into a bounded staging tile. Each SIMD8 lane
// consumes the next output channel at the same pair of BF16 input channels.
// Layout is [input tile][output block][16 pairs][64 output channels].
[[nodiscard]] Result<ZeBuffer> matrix(ZeContext& ctx, const SafeTensorsFile& file, const std::string& prefix,
                                      uint32_t depth, std::initializer_list<const char*> names) {
  std::vector<std::span<const uint8_t>> planes;
  size_t channels = 0;
  for (auto name : names) {
    ZERO_ASSIGN(t, file.find(prefix + name + ".weight"));
    planes.push_back(t->bytes);
    channels += t->bytes.size() / (depth * 2);
  }
  ZERO_ASSIGN(dst, ZeBuffer::create(ctx, depth * channels * 2, ZeMemory::device_unfilled));
  // Batch up to eight 32-channel tiles in a single upload. Keep the staging
  // footprint at or below 1 MiB even for the combined gate/up matrix.
  const size_t tile = channels > 4096 ? 64 : channels > 2048 ? 128 : 256;
  std::vector<uint32_t> pairs(tile / 2 * channels);
  for (size_t k = 0; k < depth; k += tile) {
    size_t c = 0;
    for (auto plane : planes)
      for (size_t pos = k * 2; pos < plane.size(); pos += depth * 2, ++c)
        for (size_t t = 0; t < tile / 32; ++t)
          for (size_t j = 0; j < 16; ++j)
            std::memcpy(&pairs[t * 16 * channels + (c / 64 * 16 + j) * 64 + c % 64],
                        plane.data() + pos + t * 64 + j * 4, 4);
    ZERO_CHECK(ctx.copy(dst.data<uint16_t>() + k * channels, pairs.data(), pairs.size() * 4));
  }
  dst.mark_weights();
  return dst;
}
} // namespace
Result<Decoder> Decoder::load(ZeContext& ctx, const std::string& dir, const SafeTensorsFile& file, bool full) {
  ZERO_CHECK(validate_weights(file));
  Decoder d;
  if (full) {
    ZERO_ASSIGN(tied, vocabulary_payloads_equal(file));
    if (!tied) return failure("ASR embedding and output weights differ", ErrorCode::validation);
  }
  for (auto name : {"embed", "norm", "linear", "linear_prefill", "attention", "silu", "head", "argmax", "linear_pair",
                    "head_pair"}) {
    if (!full && (std::string_view(name).ends_with("_pair") || std::string_view(name) == "head" ||
                  std::string_view(name) == "argmax")) continue;
    ZERO_ASSIGN(kernel, Qwen4ZeKernel::load(ctx, dir, (std::string("asr_decoder_") + name).c_str()));
    const auto& info = kernel.kernel.info();
    if (info.spill_bytes || info.private_bytes || info.subgroup_size != 8)
      return failure(std::string("ASR decoder requires spill-free SIMD8: ") + name, ErrorCode::unsupported);
    d.kernels_.emplace(name, std::move(kernel));
  }
  const auto upload = [&](ZeBuffer& dst, const std::string& name) -> Status {
    ZERO_ASSIGN(t, file.find(name + ".weight"));
    ZERO_ASSIGN(buf, ZeBuffer::create(ctx, t->bytes.size(), ZeMemory::device_unfilled));
    ZERO_CHECK(ctx.copy(buf.mapped(), t->bytes.data(), buf.size()));
    buf.mark_weights();
    dst = std::move(buf);
    return {};
  };
  ZERO_CHECK(upload(d.embedding_, "thinker.model.embed_tokens"));
  if (full) ZERO_CHECK(upload(d.final_, "thinker.model.norm"));
  d.layers_.resize(full ? 28 : 1);
  for (size_t i = 0; i < d.layers_.size(); ++i) {
    auto& l = d.layers_[i];
    const auto prefix = "thinker.model.layers." + std::to_string(i) + ".";
    ZERO_CHECK(upload(l.norm, prefix + "input_layernorm"));
    ZERO_CHECK(upload(l.post, prefix + "post_attention_layernorm"));
    ZERO_CHECK(upload(l.qn, prefix + "self_attn.q_norm"));
    ZERO_CHECK(upload(l.kn, prefix + "self_attn.k_norm"));
    ZERO_ASSIGN(qkv,
                matrix(ctx, file, prefix, 1024, {"self_attn.q_proj", "self_attn.k_proj", "self_attn.v_proj"}));
    ZERO_ASSIGN(out, matrix(ctx, file, prefix, 2048, {"self_attn.o_proj"}));
    ZERO_ASSIGN(gu, matrix(ctx, file, prefix, 1024, {"mlp.gate_proj", "mlp.up_proj"}));
    ZERO_ASSIGN(down, matrix(ctx, file, prefix, 3072, {"mlp.down_proj"}));
    l.qkv = std::move(qkv);
    l.out = std::move(out);
    l.gate_up = std::move(gu);
    l.down = std::move(down);
  }
  return d;
}
} // namespace zero::asr
