#include "qwen-asr/device_weights.hpp"
#include "qwen-asr/config.hpp"
#include "qwen-asr/weights.hpp"
#include "format/safetensors.hpp"

#include <limits>

namespace zero::asr {
Result<DeviceWeights> DeviceWeights::load(ZeContext& context, std::string_view model,
    std::string_view generation, std::string_view preprocessor, const SafeTensorsFile& file) {
  ZERO_CHECK(validate_config(model, generation, preprocessor));
  ZERO_CHECK(validate_weights(file));
  ZERO_ASSIGN(tied, vocabulary_payloads_equal(file));
  if (!tied)
    return failure("Qwen3-ASR tied vocabulary matrices have different payloads", ErrorCode::validation);
  ZERO_ASSIGN(arena, ZeArena::create(context, size_t(64) << 20, ZeMemory::device_unfilled));
  DeviceWeights weights(std::move(arena));
  constexpr std::string_view head = "thinker.lm_head.weight";
  constexpr std::string_view embedding = "thinker.model.embed_tokens.weight";
  for (const auto& tensor : file.tensors()) {
    if (tensor.bytes.size() > std::numeric_limits<size_t>::max() - weights.logical_bytes_)
      return failure("Qwen3-ASR logical weight bytes overflow", ErrorCode::validation);
    weights.logical_bytes_ += tensor.bytes.size();
    if (tensor.name == head) continue;
    ZERO_ASSIGN(buffer, weights.arena_.take(tensor.bytes.size()));
    buffer.mark_weights();
    ZERO_CHECK(context.copy(buffer.mapped(), tensor.bytes.data(), tensor.bytes.size()));
    weights.uploaded_bytes_ += tensor.bytes.size();
    weights.tensors_.emplace(tensor.name, std::move(buffer));
  }
  ZERO_ASSIGN(source, weights.find(embedding));
  ZERO_ASSIGN(alias, ZeBuffer::view(*source, 0, source->size()));
  weights.tensors_.emplace(std::string(head), std::move(alias));
  return weights;
}

Result<const ZeBuffer*> DeviceWeights::find(std::string_view name) const {
  const auto found = tensors_.find(name);
  if (found == tensors_.end())
    return failure("Qwen3-ASR device tensor not found: " + std::string(name), ErrorCode::validation);
  return &found->second;
}
}
