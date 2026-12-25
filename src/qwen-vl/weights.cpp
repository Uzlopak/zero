#include "qwen-vl/weights.hpp"
#include <algorithm>
#include <cstring>
#include <limits>
#include <unordered_set>

namespace zero::vl {
Result<WeightPlan> plan_weight_spans(std::span<const GgufTensor> tensors, uint64_t file_bytes,
                                    size_t staging_bytes) {
  if (!staging_bytes) return failure("Qwen-VL weight staging capacity must be positive");
  if (tensors.empty()) return failure("Qwen-VL has no weight tensors", ErrorCode::validation);
  WeightPlan plan{staging_bytes, 0, {}};
  plan.tensors.reserve(tensors.size());
  std::unordered_set<std::string> names;
  for (const auto& t : tensors) {
    if (t.name.empty() || !names.insert(t.name).second)
      return failure("Qwen-VL duplicate or empty tensor name: " + t.name, ErrorCode::validation);
    if (!t.byte_size || t.byte_offset > file_bytes || t.byte_size > file_bytes - t.byte_offset)
      return failure("Qwen-VL tensor span outside file: " + t.name, ErrorCode::validation);
    if (t.byte_size > std::numeric_limits<uint64_t>::max() - plan.total_bytes)
      return failure("Qwen-VL weight byte count overflow: " + t.name, ErrorCode::validation);
    plan.total_bytes += t.byte_size;
    plan.tensors.push_back({t.name, t.type, t.shape, t.byte_offset, t.byte_size});
  }
  std::vector<const WeightSpan*> ordered;
  ordered.reserve(plan.tensors.size());
  for (const auto& t : plan.tensors) ordered.push_back(&t);
  std::ranges::sort(ordered, {}, [](const auto* t) { return t->file_offset; });
  for (size_t i = 1; i < ordered.size(); ++i)
    if (ordered[i]->file_offset < ordered[i - 1]->file_offset + ordered[i - 1]->bytes)
      return failure("Qwen-VL overlapping tensor span: " + ordered[i]->name, ErrorCode::validation);
  return plan;
}

Result<ValidatedWeights> plan_deepstack_weights(const GgufFile& file, size_t staging_bytes) {
  ZERO_ASSIGN(config, validate_deepstack_projector(file));
  ZERO_ASSIGN(plan, plan_weight_spans(file.tensors(), file.mapped_size(), staging_bytes));
  return ValidatedWeights{std::move(config), std::move(plan)};
}
Result<ValidatedWeights> plan_projector_weights(const GgufFile& file, const DecoderVisionConfig& decoder,
                                                size_t staging_bytes) {
  ZERO_ASSIGN(config, validate_projector(file, decoder));
  ZERO_ASSIGN(plan, plan_weight_spans(file.tensors(), file.mapped_size(), staging_bytes));
  return ValidatedWeights{std::move(config), std::move(plan)};
}
Result<ValidatedWeights> plan_projector_weights(const GgufFile& file, const GgufFile& decoder,
                                                const Qwen4Config& config, const Tokenizer& tokenizer,
                                                size_t staging_bytes) {
  ZERO_ASSIGN(validated, validate_projector(file, decoder, config, tokenizer));
  ZERO_ASSIGN(plan, plan_weight_spans(file.tensors(), file.mapped_size(), staging_bytes));
  return ValidatedWeights{std::move(validated), std::move(plan)};
}
}

namespace zero::vl {
Result<ProjectorWeights> ProjectorWeights::load(ZeContext& context, const GgufFile& file,
                                                const DecoderVisionConfig& decoder, size_t staging_bytes) {
  ZERO_ASSIGN(validated, plan_projector_weights(file, decoder, staging_bytes));
  return upload(context, file, std::move(validated));
}
Result<ProjectorWeights> ProjectorWeights::load(ZeContext& context, const GgufFile& file, const GgufFile& decoder,
                                                const Qwen4Config& config, const Tokenizer& tokenizer,
                                                size_t staging_bytes) {
  ZERO_ASSIGN(validated, plan_projector_weights(file, decoder, config, tokenizer, staging_bytes));
  return upload(context, file, std::move(validated));
}
Result<ProjectorWeights> ProjectorWeights::load_deepstack(ZeContext& context, const GgufFile& file, size_t staging_bytes,
                                                          TensorReader* from) {
  ZERO_ASSIGN(validated, plan_deepstack_weights(file, staging_bytes));
  return upload(context, file, std::move(validated), from);
}
Result<ProjectorWeights> ProjectorWeights::upload(ZeContext& context, const GgufFile& file,
                                                  ValidatedWeights validated, TensorReader* from) {
  const auto capacity = size_t(std::min<uint64_t>(validated.plan.staging_bytes, validated.plan.total_bytes));
  ZERO_ASSIGN(staging, ZeBuffer::create(context, capacity, ZeMemory::host));
  ZERO_ASSIGN(arena, ZeArena::create(context, size_t(64) << 20, ZeMemory::device_unfilled));
  ProjectorWeights weights(std::move(validated.config), std::move(arena), validated.plan.total_bytes, capacity);
  for (const auto& tensor : validated.plan.tensors) {
    if (tensor.bytes > std::numeric_limits<size_t>::max())
      return failure("Qwen-VL tensor exceeds host address range: " + tensor.name, ErrorCode::validation);
    auto allocation = weights.arena_.take(size_t(tensor.bytes));
    if (!allocation) {
      allocation.error().message = "Qwen-VL tensor " + tensor.name + ": " + allocation.error().message;
      return std::unexpected(std::move(allocation.error()));
    }
    auto device = *std::move(allocation);
    device.mark_weights();
    for (uint64_t offset = 0; offset < tensor.bytes;) {
      const size_t count = size_t(std::min<uint64_t>(capacity, tensor.bytes - offset));
      auto* host = static_cast<uint8_t*>(staging.mapped());
      Status read;
      if (from) {
        const auto got = from->get({file.data() + tensor.file_offset + offset, count});
        if (got) std::memcpy(host, got->data(), count);
        else read = std::unexpected(got.error());
      } else {
        read = file.read_into(tensor.file_offset + offset, {host, count});
      }
      if (!read) {
        read.error().message = "Qwen-VL tensor " + tensor.name + ": " + read.error().message;
        return std::unexpected(std::move(read.error()));
      }
      auto copied = context.copy(static_cast<uint8_t*>(device.mapped()) + size_t(offset), host, count);
      if (!copied) {
        copied.error().message = "Qwen-VL tensor " + tensor.name + ": " + copied.error().message;
        return std::unexpected(std::move(copied.error()));
      }
      offset += count;
    }
    weights.tensors_.emplace(tensor.name, std::move(device));
  }
  return weights;
}

const ZeBuffer* ProjectorWeights::find(std::string_view name) const {
  const auto it = tensors_.find(std::string(name));
  return it == tensors_.end() ? nullptr : &it->second;
}
}
