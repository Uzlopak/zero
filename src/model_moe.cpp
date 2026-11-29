#include "model_moe.hpp"
#include "model_moe_pack.hpp"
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
constexpr uint32_t kMaxBatch = INKLING_EXPERT_PREFILL_BATCH;
constexpr uint32_t kStepWords = 4 + 2 * INKLING_EXPERT_PREFILL_BATCH;
constexpr uint32_t kQ8Format = 1u << 31;  // Matches inkling_moe.glsl.
constexpr auto kIndirectUsage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT | VK_BUFFER_USAGE_INDIRECT_BUFFER_BIT;
static_assert(sizeof(ModelMoeRoute) == 8 && offsetof(ModelMoeRoute, weight) == 4);
static_assert(sizeof(VkDispatchIndirectCommand) == 3 * sizeof(uint32_t));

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
      partials_(kernel_buffer(ctx, size_t(batch) * s.top * s.hidden * sizeof(float))),
      logits_(kernel_buffer(ctx, size_t(batch) * s.experts * sizeof(float))) {
  if (batch == 1) return;
  std::array<uint32_t, kStepWords> full_step{};
  full_step[1] = batch;
  full_step_ = kernel_upload<uint32_t>(ctx, full_step);
  if (ctx.xmx_moe_supported() && ctx.xmx_anv_accumulator_layout()) {
    const auto routes = batch * s.top;
    const uint32_t job_rows = batch == INKLING_EXPERT_PREFILL_BATCH ? INKLING_PREFILL_BATCH : batch;
    const uint32_t max_jobs = batch == INKLING_EXPERT_PREFILL_BATCH ? routes : std::min(s.experts, routes);
    jobs_ = kernel_buffer(ctx, (1 + size_t(max_jobs) * (2 + job_rows)) * sizeof(uint32_t));
    packed_input_ = kernel_buffer(ctx, size_t(batch) * s.hidden * 3 * sizeof(uint16_t));
    packed_handoff_ = kernel_buffer(ctx, size_t(routes) * s.intermediate * 3 * sizeof(uint16_t));
    invalid_input_ = kernel_buffer(ctx, batch * sizeof(uint32_t));
    invalid_handoff_ = kernel_buffer(ctx, routes * sizeof(uint32_t));
    xmx_launch_ = Buffer(ctx, 2 * sizeof(VkDispatchIndirectCommand), kIndirectUsage);
    const size_t fallback_bytes = sizeof(VkDispatchIndirectCommand) + routes * sizeof(uint32_t);
    gate_fallback_ = Buffer(ctx, fallback_bytes, kIndirectUsage);
    down_fallback_ = Buffer(ctx, fallback_bytes, kIndirectUsage);
  }
}

std::span<const ModelMoeRoute> ModelMoeScratch::routes() const {
  return {routes_.data<ModelMoeRoute>(), size_t(batch_) * spec_.top};
}

void ModelMoeWeights::Projection::upload(VkDeviceContext& ctx, std::span<const uint8_t> raw,
                                         uint32_t columns, size_t rows, uint32_t experts,
                                         bool q8, bool packed, bool gate) {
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
  specialization = shard_size | (q8 ? kQ8Format : packed ? uint32_t(INKLING_MOE_PACKED) : 0u);
  for (uint32_t first = 0, part = 0; first < experts; first += per_buffer, ++part) {
    const size_t bytes = std::min(per_buffer, experts - first) * expert_bytes;
    const auto source = raw.subspan(first * expert_bytes, bytes);
    if (q8) {
      buffers[part] = kernel_buffer(ctx, bytes);
      upload_q8_pairs(source, buffers[part].data<uint8_t>());
    } else if (packed) {
      buffers[part] = kernel_buffer(ctx, bytes);
      pack_xmx_nvfp4(source, buffers[part].data<uint8_t>(), uint32_t(gate ? rows / 2 : rows),
                     columns / 64, uint32_t(bytes / expert_bytes), gate);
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
  const auto max_range = ctx.properties().limits.maxStorageBufferRange;
  xmx_layout_ = !inputs.q8 && ctx.xmx_moe_supported() && ctx.xmx_anv_accumulator_layout() &&
                inputs.gate_up.size() <= max_range && inputs.down.size() <= max_range;
  gate_up_.upload(ctx, inputs.gate_up, s.hidden, size_t(s.intermediate) * 2, s.experts,
                  inputs.q8, xmx_layout_, true);
  down_.upload(ctx, inputs.down, s.intermediate, s.hidden, s.experts, inputs.q8, xmx_layout_, false);
  router_ = kernel_upload(ctx, inputs.router);
  bias_ = kernel_upload(ctx, inputs.bias);
  gate_scale_ = kernel_upload(ctx, inputs.gate_scale);
  down_scale_ = kernel_upload(ctx, inputs.down_scale);
  const std::array params{s.beta, s.linear_beta, s.route_scale};
  params_ = kernel_upload<float>(ctx, params);
}

void ModelMoeWeights::record(KernelBatch& batch, const Buffer& input, const Buffer& output,
                             ModelMoeScratch& scratch, const Buffer* step, const Buffer* route_error,
                             const ModelMoeEpilogue* epilogue, bool routing_ready) const {
  const auto& s = spec_;
  const auto& t = scratch.spec_;
  const size_t row_bytes = size_t(s.hidden) * sizeof(float);
  const size_t input_bytes = scratch.batch_ * row_bytes;
  if (s.hidden != t.hidden || s.intermediate != t.intermediate ||
      s.experts != t.experts || input.size() < input_bytes || output.size() < input_bytes)
    throw std::invalid_argument("Inkling MoE input, output or scratch shape mismatch");
  // Existing M<=8 callers only need the four-word header. The runner's M=64
  // prompt graph supplies the expanded token and tau payload.
  if (scratch.batch_ > 1 && step && (!step->handle() || step->size() < 20u * sizeof(uint32_t)))
    throw std::invalid_argument("Inkling MoE step buffer is too small");
  if (route_error && route_error->size() < sizeof(uint32_t))
    throw std::invalid_argument("Inkling MoE route error buffer is too small");
  if (routing_ready && scratch.batch_!=1)
    throw std::invalid_argument("fused boundary routing currently requires M=1");
  if (epilogue && (!step || step->size() < 2 * sizeof(uint32_t) ||
      !epilogue->taps || !epilogue->state || !epilogue->residual ||
      !epilogue->tap_count || epilogue->ring_frames < epilogue->tap_count - 1 + scratch.batch_ ||
      epilogue->taps->size() < size_t(epilogue->tap_count) * row_bytes ||
      epilogue->state->size() < size_t(epilogue->ring_frames) * row_bytes ||
      epilogue->residual->size() < input_bytes))
    throw std::invalid_argument("invalid Inkling MoE fused epilogue buffers or ring shape");
  const auto& active = scratch.batch_ == 1 ? bias_ : (step ? *step : scratch.full_step_);
  const uint32_t rows = scratch.batch_;
  const uint32_t routes = rows * t.top;
  PipelineSpec pipeline{rows, s.hidden, s.intermediate, s.experts};
  PipelineSpec route_pipeline = pipeline;
  route_pipeline.weight_format = route_error ? 1u : 0u;
  if (!routing_ready) batch.add("moe router+route", "fused_moe_route", route_pipeline, {rows, 1, 1},
            {{0,input},{1,bias_},{2,router_},
             {3,route_error ? *route_error : bias_,route_error != nullptr},
             {7,scratch.logits_,true},{8,params_},{9,scratch.routes_,true},{10,active}},
            input_bytes + uint64_t(rows) * router_.size() + bias_.size());

  const bool xmx = rows > 1 && xmx_layout_;
  const bool expert_prefill = rows == INKLING_EXPERT_PREFILL_BATCH;
  const auto gate_xmx_shader = expert_prefill ? "inkling_moe_prefill_bucket_gate"
                                               : "inkling_moe_xmx_gate";
  const auto down_xmx_shader = expert_prefill ? "inkling_moe_prefill_bucket_down"
                                               : "inkling_moe_xmx_down";
  PipelineSpec xmx_pipeline = pipeline;
  std::string compact_shader = "inkling_moe_compact";
  if (expert_prefill) {
    xmx_pipeline.batch_m = INKLING_PREFILL_BATCH;
    compact_shader = "inkling_moe_compact_prefill";
  }
  const auto& gate_fallback = xmx ? scratch.gate_fallback_ : bias_;
  const auto& down_fallback = xmx ? scratch.down_fallback_ : bias_;
  if (xmx) {
    batch.add("moe compact", compact_shader, xmx_pipeline, {1, 1, 1},
              {{7, scratch.jobs_, true}, {8, scratch.xmx_launch_, true}, {9, scratch.routes_}, {10, active}});
    batch.add("split expert input", "inkling_moe_pack", {rows, s.hidden, 1, 1}, {rows, 1, 1},
              {{0, input}, {1, scratch.packed_input_, true}, {2, scratch.invalid_input_, true}, {10, active}});
    batch.add("compact gate fallback", "inkling_moe_fallback", {rows, s.intermediate, 1, 1}, {1, 1, 1},
              {{2, scratch.invalid_input_}, {7, gate_fallback, true}, {10, active}});
    batch.add("xmx gate and up", gate_xmx_shader, expert_prefill ? xmx_pipeline : pipeline, {},
              {{0, scratch.packed_input_}, {1, gate_up_.binding(0)}, {6, scratch.handoff_, true},
               {7, scratch.jobs_}, {8, params_}, {10, gate_scale_}, {11, scratch.invalid_input_}},
              0, &scratch.xmx_launch_);
  }

  // Direct projection also handles rows whose values do not split exactly.
  const uint32_t fallback = xmx ? uint32_t(INKLING_MOE_FALLBACK) : 0u;
  pipeline.weight_format = gate_up_.specialization | fallback;
  batch.add("moe_gate_up", "inkling_moe_gate", pipeline, {groups(s.intermediate,kProjectionRows),routes,1},
            {{0,input},{1,gate_up_.binding(0)},{2,gate_up_.binding(1)},
             {3,gate_up_.binding(2)},{4,gate_up_.binding(3)},{6,scratch.handoff_,true},
             {7,gate_fallback},{8,params_},{9,scratch.routes_},{10,gate_scale_},{11,active}},
            gate_up_.expert_bytes * routes, xmx ? &gate_fallback : nullptr);

  // The compute dependency publishes the complete FP32 SiTU handoff.
  if (xmx) {
    batch.add("split expert handoff", "inkling_moe_pack", {rows, s.intermediate, 1, 1}, {routes, 1, 1},
              {{0, scratch.handoff_}, {1, scratch.packed_handoff_, true},
               {2, scratch.invalid_handoff_, true}, {10, active}});
    batch.add("compact down fallback", "inkling_moe_fallback", {rows, s.hidden, 1, 1}, {1, 1, 1},
              {{2, scratch.invalid_handoff_}, {7, down_fallback, true}, {10, active}});
    batch.add("xmx down", down_xmx_shader, expert_prefill ? xmx_pipeline : pipeline, {},
              {{1, down_.binding(0)}, {5, scratch.partials_, true}, {6, scratch.packed_handoff_},
               {7, scratch.jobs_}, {9, scratch.routes_}, {10, scratch.invalid_handoff_}, {11, down_scale_}},
              0, &scratch.xmx_launch_, sizeof(VkDispatchIndirectCommand));
  }
  pipeline.weight_format = down_.specialization | fallback;
  if (rows == 1 && (!epilogue || (epilogue->tap_count <= INKLING_DOWN_EPILOGUE_MASK &&
                                epilogue->ring_frames <= INKLING_DOWN_EPILOGUE_MASK))) {
    // One workgroup owns eight complete columns, including every selected
    // expert. Routing-order FP32 additions precede the optional stateful tail;
    // no other workgroup produces or reads this column's reduction/state.
    pipeline.experts = epilogue ? epilogue->tap_count |
        (epilogue->ring_frames << INKLING_DOWN_EPILOGUE_SHIFT) : 1u;
    if (epilogue)
      batch.add("moe_down_reduce_post_residual", "inkling_moe_down_output", pipeline,
          {groups(s.hidden,kProjectionRows),1,1},
          {{1,down_.binding(0)},{2,down_.binding(1)},{3,down_.binding(2)},{4,down_.binding(3)},
           {5,output,true},{6,scratch.handoff_},{9,scratch.routes_},{10,*step},{11,down_scale_},
           {12,*epilogue->state,true},{13,*epilogue->residual},{14,*epilogue->taps}},
          down_.expert_bytes * routes);
    else
      batch.add("moe_down_reduce", "inkling_moe_down_output", pipeline,
          {groups(s.hidden,kProjectionRows),1,1},
          {{1,down_.binding(0)},{2,down_.binding(1)},{3,down_.binding(2)},{4,down_.binding(3)},
           {5,output,true},{6,scratch.handoff_},{9,scratch.routes_},{10,active},{11,down_scale_}},
          down_.expert_bytes * routes);
    return;
  }
  batch.add("moe_down", "inkling_moe_down", pipeline, {groups(s.hidden,kProjectionRows),routes,1},
            {{1,down_.binding(0)},{2,down_.binding(1)},{3,down_.binding(2)},{4,down_.binding(3)},
             {5,scratch.partials_,true},{6,scratch.handoff_},{7,down_fallback},
             {9,scratch.routes_},{10,active},{11,down_scale_}},
            down_.expert_bytes * routes, xmx ? &down_fallback : nullptr);

  if (epilogue) {
    batch.add("moe_reduce_post_residual", "fused_moe_output",
              {rows,s.hidden,epilogue->tap_count,epilogue->ring_frames,0},
              {groups(s.hidden,kReduceWidth),1,1},
              {{1,*epilogue->taps},{4,*epilogue->state,true},{5,scratch.partials_},
               {6,*epilogue->residual},{7,output,true},{10,*step}},
              scratch.partials_.size() + input_bytes);
    return;
  }
  pipeline.weight_format = 0;
  batch.add("moe_reduce", "inkling_moe_reduce", pipeline, {groups(s.hidden,kReduceWidth),rows,1},
            {{5,scratch.partials_},{7,output,true},{10,active}},
            scratch.partials_.size() + input_bytes);
}
}
