#include "qwen-asr/config.hpp"
#include "qwen-asr/weights.hpp"

#include "format/safetensors.hpp"

#include <algorithm>
#include <initializer_list>

namespace zero::asr {
namespace {
struct TensorSpec {
  std::string_view name;
  std::initializer_list<uint64_t> shape;
};

constexpr TensorSpec kAudio[] = {
    {"conv2d1.weight", {480, 1, 3, 3}},
    {"conv2d1.bias", {480}},
    {"conv2d2.weight", {480, 480, 3, 3}},
    {"conv2d2.bias", {480}},
    {"conv2d3.weight", {480, 480, 3, 3}},
    {"conv2d3.bias", {480}},
    {"conv_out.weight", {896, 7680}},
    {"ln_post.weight", {896}},
    {"ln_post.bias", {896}},
    {"proj1.weight", {896, 896}},
    {"proj1.bias", {896}},
    {"proj2.weight", {1024, 896}},
    {"proj2.bias", {1024}},
};

constexpr TensorSpec kAudioLayer[] = {
    {"self_attn.q_proj.weight", {896, 896}},
    {"self_attn.q_proj.bias", {896}},
    {"self_attn.k_proj.weight", {896, 896}},
    {"self_attn.k_proj.bias", {896}},
    {"self_attn.v_proj.weight", {896, 896}},
    {"self_attn.v_proj.bias", {896}},
    {"self_attn.out_proj.weight", {896, 896}},
    {"self_attn.out_proj.bias", {896}},
    {"self_attn_layer_norm.weight", {896}},
    {"self_attn_layer_norm.bias", {896}},
    {"fc1.weight", {3584, 896}},
    {"fc1.bias", {3584}},
    {"fc2.weight", {896, 3584}},
    {"fc2.bias", {896}},
    {"final_layer_norm.weight", {896}},
    {"final_layer_norm.bias", {896}},
};

constexpr TensorSpec kText[] = {
    {"model.embed_tokens.weight", {151936, 1024}},
    {"model.norm.weight", {1024}},
    {"lm_head.weight", {151936, 1024}},
};

constexpr TensorSpec kTextLayer[] = {
    {"self_attn.q_proj.weight", {2048, 1024}},
    {"self_attn.k_proj.weight", {1024, 1024}},
    {"self_attn.v_proj.weight", {1024, 1024}},
    {"self_attn.o_proj.weight", {1024, 2048}},
    {"self_attn.q_norm.weight", {128}},
    {"self_attn.k_norm.weight", {128}},
    {"input_layernorm.weight", {1024}},
    {"post_attention_layernorm.weight", {1024}},
    {"mlp.gate_proj.weight", {3072, 1024}},
    {"mlp.up_proj.weight", {3072, 1024}},
    {"mlp.down_proj.weight", {1024, 3072}},
};

constexpr uint32_t kAudioLayers = 18, kTextLayers = 28;
constexpr size_t kTensorCount = std::size(kAudio) + std::size(kText) +
    kAudioLayers * std::size(kAudioLayer) + kTextLayers * std::size(kTextLayer);
static_assert(kTensorCount == 612);

[[nodiscard]] Status check_tensors(const SafeTensorsFile& file, std::string_view prefix,
                                   std::span<const TensorSpec> specs) {
  for (const auto& spec : specs) {
    std::string name(prefix);
    name += spec.name;
    ZERO_ASSIGN(tensor, file.find(name));
    if (tensor->dtype != "BF16")
      return failure("Qwen3-ASR tensor " + name + " requires BF16", ErrorCode::validation);
    if (!std::ranges::equal(tensor->shape, spec.shape))
      return failure("Qwen3-ASR tensor " + name + " has an unexpected shape", ErrorCode::validation);
    // SafeTensorsFile checks byte counts against dtype and shape, and ranges
    // against the mapping, before exposing a tensor.
  }
  return {};
}

[[nodiscard]] Status check_layers(const SafeTensorsFile& file, std::string_view prefix,
                                  uint32_t count, std::span<const TensorSpec> specs) {
  for (uint32_t index = 0; index < count; ++index)
    ZERO_CHECK(check_tensors(file, std::string(prefix) + std::to_string(index) + ".", specs));
  return {};
}
}

Status validate_weights(const SafeTensorsFile& file) {
  ZERO_CHECK(check_tensors(file, "thinker.audio_tower.", kAudio));
  ZERO_CHECK(check_tensors(file, "thinker.", kText));
  ZERO_CHECK(check_layers(file, "thinker.audio_tower.layers.", kAudioLayers, kAudioLayer));
  ZERO_CHECK(check_layers(file, "thinker.model.layers.", kTextLayers, kTextLayer));
  if (file.tensors().size() != kTensorCount)
    return failure("Qwen3-ASR checkpoint has unexpected tensors", ErrorCode::validation);
  return {};
}

Result<bool> vocabulary_payloads_equal(const SafeTensorsFile& file) {
  ZERO_ASSIGN(embedding, file.find("thinker.model.embed_tokens.weight"));
  ZERO_ASSIGN(head, file.find("thinker.lm_head.weight"));
  if (embedding->dtype != head->dtype || embedding->shape != head->shape ||
      embedding->bytes.size() != head->bytes.size())
    return failure("Qwen3-ASR vocabulary matrices have incompatible layouts", ErrorCode::validation);
  return std::ranges::equal(embedding->bytes, head->bytes);
}
}
