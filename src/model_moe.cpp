#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "specialization_ids.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <stdexcept>

namespace zero {
namespace {
constexpr uint32_t kExpertLimit = 512;  // 16 lanes with a 32-bit selected mask per lane.
constexpr uint32_t kProjectionRows = 8;
constexpr uint32_t kReduceWidth = 128;
constexpr uint32_t kMaxBatch = INKLING_PREFILL_BATCH;
constexpr uint32_t kStepWords = 20;
constexpr uint32_t kQ8Format = 1u << 31;  // Matches inkling_moe.glsl.
static_assert(sizeof(ModelMoeRoute) == 8 && offsetof(ModelMoeRoute, weight) == 4);

uint32_t groups(uint32_t count, uint32_t width) {
  return count / width + uint32_t(count % width != 0);
}

ModelMoeSpec validate(VkDeviceContext& ctx, ModelMoeSpec s, uint32_t batch = 1) {
  const auto& limits = ctx.properties().limits;
  if (!s.hidden || s.hidden % 64 || !s.intermediate || s.intermediate % 64 ||
      !s.top || s.top > s.experts || s.experts > kExpertLimit || !batch || batch > kMaxBatch ||
      !std::isfinite(s.beta) || s.beta <= 0.0f ||
      !std::isfinite(s.linear_beta) || s.linear_beta <= 0.0f ||
      !std::isfinite(s.route_scale))
    throw std::invalid_argument("invalid Inkling MoE shape or activation parameters");
  if (groups(s.hidden, kProjectionRows) > limits.maxComputeWorkGroupCount[0] ||
      groups(s.intermediate, kProjectionRows) > limits.maxComputeWorkGroupCount[0] ||
      s.top * batch > limits.maxComputeWorkGroupCount[1] ||
      uint64_t(s.hidden) * s.experts * sizeof(float) > limits.maxStorageBufferRange ||
      uint64_t(std::max(s.hidden, s.intermediate)) * s.top * batch * sizeof(float) > limits.maxStorageBufferRange)
    throw std::invalid_argument("Inkling MoE shape exceeds Vulkan storage or dispatch limits");
  return s;
}

void upload_q8_pairs(std::span<const uint8_t> raw, uint8_t* destination) {
  // Place the two binary16 scales in one word, then copy 64 signed bytes.
  // Each K64 pair keeps its original size and all shader loads are aligned.
  for (size_t offset = 0; offset < raw.size(); offset += 68) {
    const auto* src = raw.data() + offset;
    auto* dst = destination + offset;
    std::memcpy(dst, src, 2);
    std::memcpy(dst + 2, src + 34, 2);
    std::memcpy(dst + 4, src + 2, 32);
    std::memcpy(dst + 36, src + 36, 32);
  }
}
}

ModelMoeScratch::ModelMoeScratch(VkDeviceContext& ctx, ModelMoeSpec s, uint32_t batch)
    : spec_(validate(ctx, s, batch)), batch_(batch),
      routes_(kernel_buffer(ctx, size_t(batch) * s.top * sizeof(ModelMoeRoute))),
      handoff_(kernel_buffer(ctx, size_t(batch) * s.top * s.intermediate * sizeof(float))),
      partials_(kernel_buffer(ctx, size_t(batch) * s.top * s.hidden * sizeof(float))) {
  if (batch == 1) return;
  std::array<uint32_t, kStepWords> full_step{};
  full_step[1] = batch;
  full_step_ = kernel_upload<uint32_t>(ctx, full_step);
}

std::span<const ModelMoeRoute> ModelMoeScratch::routes() const {
  return {routes_.data<ModelMoeRoute>(), size_t(batch_) * spec_.top};
}

void ModelMoeWeights::Projection::upload(VkDeviceContext& ctx, std::span<const uint8_t> raw,
                                         uint32_t columns, size_t rows, uint32_t experts, bool q8) {
  const size_t row_bytes = size_t(columns / 64) * (q8 ? 68 : 36);
  const size_t range = ctx.properties().limits.maxStorageBufferRange;
  if (rows > range / row_bytes)
    throw std::invalid_argument("Inkling MoE expert exceeds Vulkan descriptor range");
  expert_bytes = rows * row_bytes;
  if (raw.size() != expert_bytes * experts)
    throw std::invalid_argument("invalid Inkling MoE quantized tensor size");

  // A zero shard size lets the shader compile away the lookup for a single descriptor.
  const uint32_t per_buffer = uint32_t(std::min<size_t>(experts, range / expert_bytes));
  if (groups(experts, per_buffer) > buffers.size())
    throw std::invalid_argument("Inkling MoE projection exceeds four storage descriptors");
  const uint32_t shard_size = per_buffer == experts ? 0u : per_buffer;
  specialization = shard_size | (q8 ? kQ8Format : 0u);
  for (uint32_t first = 0, part = 0; first < experts; first += per_buffer, ++part) {
    const size_t bytes = std::min(per_buffer, experts - first) * expert_bytes;
    const auto source = raw.subspan(first * expert_bytes, bytes);
    if (q8) {
      buffers[part] = kernel_buffer(ctx, bytes);
      upload_q8_pairs(source, buffers[part].data<uint8_t>());
    } else {
      buffers[part] = kernel_upload(ctx, source);
    }
  }
}

const Buffer& ModelMoeWeights::Projection::binding(size_t index) const {
  return buffers[index].handle() ? buffers[index] : buffers[0];
}

ModelMoeWeights::ModelMoeWeights(VkDeviceContext& ctx, ModelMoeSpec s, ModelMoeInputs inputs)
    : spec_(validate(ctx, s)) {
  if (inputs.router.size() != size_t(s.experts) * s.hidden || inputs.bias.size() != s.experts ||
      inputs.gate_scale.size() != s.experts || inputs.down_scale.size() != s.experts)
    throw std::invalid_argument("invalid Inkling MoE router, bias or expert scale size");
  gate_up_.upload(ctx, inputs.gate_up, s.hidden, size_t(s.intermediate) * 2, s.experts, inputs.q8);
  down_.upload(ctx, inputs.down, s.intermediate, s.hidden, s.experts, inputs.q8);
  router_ = kernel_upload(ctx, inputs.router);
  bias_ = kernel_upload(ctx, inputs.bias);
  gate_scale_ = kernel_upload(ctx, inputs.gate_scale);
  down_scale_ = kernel_upload(ctx, inputs.down_scale);
  const std::array params{s.beta, s.linear_beta, s.route_scale};
  params_ = kernel_upload<float>(ctx, params);
}

void ModelMoeWeights::record(KernelBatch& batch, const Buffer& input, const Buffer& output,
                             ModelMoeScratch& scratch, const Buffer* step) const {
  const auto& s = spec_;
  const auto& t = scratch.spec_;
  const size_t row_bytes = size_t(s.hidden) * sizeof(float);
  const size_t input_bytes = scratch.batch_ * row_bytes;
  if (s.hidden != t.hidden || s.intermediate != t.intermediate ||
      s.experts != t.experts || s.top != t.top || input.size() < input_bytes || output.size() < input_bytes)
    throw std::invalid_argument("Inkling MoE input, output or scratch shape mismatch");
  if (scratch.batch_ > 1 && step && (!step->handle() || step->size() < kStepWords * sizeof(uint32_t)))
    throw std::invalid_argument("Inkling MoE step buffer is too small");
  const auto& active = scratch.batch_ == 1 ? bias_ : (step ? *step : scratch.full_step_);
  const uint32_t rows = scratch.batch_;
  const uint32_t routes = rows * s.top;
  PipelineSpec pipeline{rows, s.hidden, s.intermediate, s.experts};
  batch.add("moe_route", "inkling_moe_route", pipeline, {rows, 1, 1},
            {{0, input}, {1, bias_}, {2, router_}, {8, params_},
             {.index = 9, .buffer = scratch.routes_, .writes = true}, {10, active}},
            input_bytes + uint64_t(rows) * (bias_.size() + router_.size()));

  // The host specialization map in vk_pipeline.cpp shares specialization_ids.hpp
  // with the shaders. weight_format encodes the quantization and descriptor shard size.
  pipeline.weight_format = gate_up_.specialization;
  batch.add("moe_gate_up", "inkling_moe_gate", pipeline, {groups(s.intermediate, kProjectionRows), routes, 1},
            {{0, input}, {1, gate_up_.binding(0)}, {2, gate_up_.binding(1)},
             {3, gate_up_.binding(2)}, {4, gate_up_.binding(3)},
             {.index = 6, .buffer = scratch.handoff_, .writes = true},
             {8, params_}, {9, scratch.routes_}, {10, gate_scale_}, {11, active}},
            gate_up_.expert_bytes * routes);

  // KernelBatch publishes the entire SiTU handoff SSBO before Down reads it.
  pipeline.weight_format = down_.specialization;
  batch.add("moe_down", "inkling_moe_down", pipeline, {groups(s.hidden, kProjectionRows), routes, 1},
            {{1, down_.binding(0)}, {2, down_.binding(1)}, {3, down_.binding(2)}, {4, down_.binding(3)},
             {.index = 5, .buffer = scratch.partials_, .writes = true}, {6, scratch.handoff_},
             {9, scratch.routes_}, {10, active}, {11, down_scale_}}, down_.expert_bytes * routes);

  pipeline.weight_format = 0;
  batch.add("moe_reduce", "inkling_moe_reduce", pipeline, {groups(s.hidden, kReduceWidth), rows, 1},
            {{5, scratch.partials_}, {.index = 7, .buffer = output, .writes = true}, {10, active}},
            scratch.partials_.size() + row_bytes);
}

}
