#include "qwen-asr/decoder.hpp"
#include "format/safetensors.hpp"
#include <algorithm>
#include <cstring>

namespace zero::asr {
namespace {
constexpr auto prefix = "thinker.model.layers.0.";

// Pack directly from the file into a bounded staging tile. Each SIMD8 lane
// consumes the next output channel at the same pair of BF16 input channels.
// Layout is [input tile][output block][16 pairs][64 output channels].
[[nodiscard]] Result<ZeBuffer> matrix(ZeContext& ctx, const SafeTensorsFile& file, uint32_t depth,
                                      std::initializer_list<const char*> names) {
  std::vector<std::span<const uint8_t>> planes;
  size_t channels = 0;
  for (auto name : names) {
    ZERO_ASSIGN(t, file.find(std::string(prefix) + name + ".weight"));
    planes.push_back(t->bytes);
    channels += t->bytes.size() / (depth * 2);
  }
  ZERO_ASSIGN(dst, ZeBuffer::create(ctx, depth * channels * 2, ZeMemory::device_unfilled));
  constexpr size_t tile = 32;
  std::vector<uint32_t> pairs(tile / 2 * channels);
  for (size_t k = 0; k < depth; k += tile) {
    size_t c = 0;
    for (auto plane : planes)
      for (size_t pos = k * 2; pos < plane.size(); pos += depth * 2, ++c)
        for (size_t j = 0; j < tile / 2; ++j)
          std::memcpy(&pairs[(c / 64 * 16 + j) * 64 + c % 64], plane.data() + pos + j * 4, 4);
    ZERO_CHECK(ctx.copy(dst.data<uint16_t>() + k * channels, pairs.data(), pairs.size() * 4));
  }
  dst.mark_weights();
  return dst;
}
} // namespace
Result<Decoder> Decoder::load(ZeContext& ctx, const std::string& dir, const SafeTensorsFile& file) {
  ZERO_CHECK(validate_weights(file));
  Decoder d;
  for (auto name : {"embed", "norm", "linear", "attention", "silu"}) {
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
  ZERO_CHECK(upload(d.norm_, std::string(prefix) + "input_layernorm"));
  ZERO_CHECK(upload(d.post_, std::string(prefix) + "post_attention_layernorm"));
  ZERO_CHECK(upload(d.qn_, std::string(prefix) + "self_attn.q_norm"));
  ZERO_CHECK(upload(d.kn_, std::string(prefix) + "self_attn.k_norm"));
  ZERO_ASSIGN(qkv, matrix(ctx, file, 1024, {"self_attn.q_proj", "self_attn.k_proj", "self_attn.v_proj"}));
  ZERO_ASSIGN(out, matrix(ctx, file, 2048, {"self_attn.o_proj"}));
  ZERO_ASSIGN(gu, matrix(ctx, file, 1024, {"mlp.gate_proj", "mlp.up_proj"}));
  ZERO_ASSIGN(down, matrix(ctx, file, 3072, {"mlp.down_proj"}));
  d.qkv_ = std::move(qkv);
  d.out_ = std::move(out);
  d.gate_up_ = std::move(gu);
  d.down_ = std::move(down);
  return d;
}
} // namespace zero::asr
