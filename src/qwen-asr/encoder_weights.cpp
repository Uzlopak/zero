#include "qwen-asr/encoder.hpp"
#include "qwen-asr/config.hpp"
#include "qwen-asr/stem_conv1.hpp"
#include "format/safetensors.hpp"
#include <cstring>

namespace zero::asr {
namespace {
constexpr uint32_t width = 896, stride = width * 2;

// Transpose pairs of BF16 weights directly from the file mapping. Each SIMD8
// lane reads one adjacent output channel at the same pair of input channels.
[[nodiscard]] Status pack(ZeContext& ctx, ZeBuffer& dest, size_t projection, std::span<const uint8_t> source,
                          size_t depth, size_t channels) {
  // Each supported depth is a multiple of this tile. Bound staging to 224 KiB.
  const size_t tile = 128 * width / channels;
  if (!tile || depth % tile || tile % 2) return failure("invalid encoder weight tile");
  std::vector<uint32_t> pairs(tile / 2 * channels);
  for (size_t base = 0; base < depth; base += tile) {
    for (size_t c = 0; c < channels; ++c)
      for (size_t k = 0; k < tile; k += 2)
        std::memcpy(&pairs[k / 2 * channels + c], source.data() + (c * depth + base + k) * 2, 4);
    ZERO_CHECK(ctx.copy(dest.data<uint16_t>() + (projection * depth + base) * channels, pairs.data(),
                        tile * channels * 2));
  }
  return {};
}

[[nodiscard]] Status upload(ZeContext& ctx, auto& pair, const auto& tensors, size_t start, size_t depth = 0,
                            size_t channels = width, size_t projections = 1) {
  const size_t bias_bytes = channels * 2;
  ZERO_ASSIGN(weights, ZeBuffer::create(ctx, tensors[start].size() * projections, ZeMemory::device_unfilled));
  ZERO_ASSIGN(bias, ZeBuffer::create(ctx, bias_bytes * projections, ZeMemory::device_unfilled));
  for (size_t i = 0; i < projections; ++i) {
    auto source = tensors[start + 2 * i];
    if (depth)
      ZERO_CHECK(pack(ctx, weights, i, source, depth, channels));
    else
      ZERO_CHECK(ctx.copy(weights.mapped(), source.data(), stride));
    ZERO_CHECK(ctx.copy(bias.data<uint8_t>() + i * bias_bytes, tensors[start + 2 * i + 1].data(), bias_bytes));
  }
  weights.mark_weights();
  bias.mark_weights();
  pair.weight = std::move(weights);
  pair.bias = std::move(bias);
  return {};
}

template <size_t N>
[[nodiscard]] Result<std::array<std::span<const uint8_t>, 2 * N>>
read_pairs(const SafeTensorsFile& file, const std::string& prefix, const char* const (&names)[N]) {
  std::array<std::span<const uint8_t>, 2 * N> result;
  for (size_t i = 0; i < result.size(); ++i) {
    ZERO_ASSIGN(t, file.find(prefix + names[i / 2] + (i % 2 ? ".bias" : ".weight")));
    result[i] = t->bytes;
  }
  return result;
}

[[nodiscard]] Result<Qwen4ZeKernel> load_kernel(ZeContext& ctx, const std::string& dir, const char* name) {
  ZERO_ASSIGN(k, Qwen4ZeKernel::load(ctx, dir, name));
  const auto& info = k.kernel.info();
  if (info.spill_bytes || info.private_bytes || info.subgroup_size != 8)
    return failure("ASR encoder requires spill-free SIMD8 kernels", ErrorCode::unsupported);
  return k;
}
} // namespace

Status Encoder::append(ZeContext& ctx, const AttentionTensors& tensors, const MlpTensors* mlp) {
  if (mlp) {
    constexpr size_t sizes[] = {stride, stride, 3584 * stride, 3584 * 2, 3584 * stride, stride};
    for (size_t i = 0; i < mlp->size(); ++i)
      if ((*mlp)[i].size() != sizes[i]) return failure("invalid ASR MLP tensor size", ErrorCode::validation);
  }
  for (size_t i = 0; i < tensors.size(); ++i)
    if (tensors[i].size() != (i >= 2 && i % 2 == 0 ? width * stride : stride))
      return failure("invalid ASR encoder attention tensor size", ErrorCode::validation);

  Layer layer;
  ZERO_CHECK(upload(ctx, layer.norm, tensors, 0));
  ZERO_CHECK(upload(ctx, layer.qkv, tensors, 2, width, width, 3));
  ZERO_CHECK(upload(ctx, layer.out, tensors, 8, width));
  if (mlp) {
    ZERO_CHECK(upload(ctx, layer.final_norm, *mlp, 0));
    ZERO_CHECK(upload(ctx, layer.up, *mlp, 2, width, 3584));
    ZERO_CHECK(upload(ctx, layer.down, *mlp, 4, 3584));
  }
  layers_.push_back(std::move(layer));
  return {};
}

Result<Encoder> Encoder::create(ZeContext& ctx, const std::string& dir, const AttentionTensors& tensors,
                                const MlpTensors* mlp, uint32_t windows_per_group) {
  if (!windows_per_group || windows_per_group > max_windows_per_group)
    return failure("invalid ASR windows per group", ErrorCode::validation);
  ZERO_ASSIGN(norm, load_kernel(ctx, dir, "asr_encoder_norm"));
  ZERO_ASSIGN(linear, load_kernel(ctx, dir, "asr_encoder_project"));
  ZERO_ASSIGN(attention, load_kernel(ctx, dir, "asr_encoder_attention"));
  Encoder result(std::move(norm), std::move(linear), std::move(attention));
  result.windows_per_group_ = windows_per_group;
  ZERO_CHECK(result.append(ctx, tensors, mlp));
  if (mlp) {
    ZERO_ASSIGN(kernel, load_kernel(ctx, dir, "asr_encoder_mlp"));
    ZERO_ASSIGN(gelu, ZeBuffer::create(ctx, stem_gelu().size_bytes(), ZeMemory::device_unfilled));
    ZERO_CHECK(ctx.copy(gelu.mapped(), stem_gelu().data(), gelu.size()));
    result.gelu_ = std::move(gelu);
    result.mlp_.emplace(std::move(kernel));
  }
  ZERO_ASSIGN(hidden, ZeBuffer::create(ctx, window * windows_per_group * stride, ZeMemory::device_unfilled));
  ZERO_ASSIGN(workspace,
              ZeBuffer::create(ctx, (mlp ? 4 : 3) * window * windows_per_group * stride, ZeMemory::device_unfilled));
  result.hidden_ = std::move(hidden);
  result.workspace_ = std::move(workspace);
  return result;
}

Result<Encoder> Encoder::load(ZeContext& ctx, const std::string& dir, const SafeTensorsFile& file,
                              EncoderStage stage, uint32_t windows_per_group) {
  ZERO_CHECK(validate_weights(file));
  constexpr const char* attention[] = {"self_attn_layer_norm", "self_attn.q_proj", "self_attn.k_proj",
                                       "self_attn.v_proj", "self_attn.out_proj"};
  constexpr const char* mlp[] = {"final_layer_norm", "fc1", "fc2"};
  constexpr const char* post[] = {"ln_post", "proj1", "proj2"};
  const std::string root = "thinker.audio_tower.";
  const auto prefix = [&](uint32_t i) { return root + "layers." + std::to_string(i) + "."; };
  ZERO_ASSIGN(first, read_pairs(file, prefix(0), attention));
  if (stage == EncoderStage::attention) return create(ctx, dir, first, nullptr, windows_per_group);
  ZERO_ASSIGN(ff, read_pairs(file, prefix(0), mlp));
  ZERO_ASSIGN(result, create(ctx, dir, first, &ff, windows_per_group));
  if (stage == EncoderStage::block) return result;
  result.project_ = true;
  for (uint32_t i = 1; i < 18; ++i) {
    ZERO_ASSIGN(a, read_pairs(file, prefix(i), attention));
    ZERO_ASSIGN(m, read_pairs(file, prefix(i), mlp));
    ZERO_CHECK(result.append(ctx, a, &m));
  }
  ZERO_ASSIGN(output, read_pairs(file, root, post));
  ZERO_CHECK(upload(ctx, result.post_, output, 0));
  ZERO_CHECK(upload(ctx, result.proj1_, output, 2, width));
  ZERO_CHECK(upload(ctx, result.proj2_, output, 4, width, 1024));
  return result;
}
} // namespace zero::asr
