#include "moe_dispatch_status.hpp"
#include "nvfp4_gpu.hpp"
#include "nvfp4_phase_pack.hpp"
#include "specialization_ids.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <bitset>
#include <cstring>
#include <iostream>

namespace zero {

// Moving the public owner retains the context address borrowed by its resources.
struct Nvfp4Gpu::Impl {
  Impl(VkDeviceContext&& ctx, PipelineSpec spec, bool xmx, Nvfp4CacheMode cache);
  ~Impl();
  Status initialize(const Nvfp4GpuInputs&, bool timing, bool phased);
  void destroy_resources();
  Result<double> dispatch(uint32_t grid);
  Result<PipelineDiagnostics> diagnostics() const;
  Result<std::array<PipelineDiagnostics, 3>> phase_diagnostics() const;
  std::span<const float> output() const;
  std::span<const uint32_t> routed_experts() const;

  VkDeviceContext ctx_;
  PipelineSpec spec_;
  bool xmx_, xmx_int8_;
  Nvfp4CacheMode cache_;
  uint32_t grid_limit_ = 0;
  std::unique_ptr<ComputePipeline> pipeline_;
  std::unique_ptr<PhasePipelines> phases_;
  Buffer input_, norm_, router_, gate_, down_, gate_scale_, down_scale_;
  HostImportedBuffer gate_import_, down_import_;
  Buffer handoff_, output_, state_, routing_, eviction_;
  VkCommandPool pool_{};
  VkCommandBuffer command_{};
  VkDescriptorPool descriptors_{};
  VkDescriptorSet set_{};
  VkQueryPool queries_{};
  std::array<double, 3> phase_ms_{};
};

Nvfp4Gpu::Nvfp4Gpu(std::unique_ptr<Impl> impl) : impl_(std::move(impl)) {}
Nvfp4Gpu::~Nvfp4Gpu() = default;
Nvfp4Gpu::Nvfp4Gpu(Nvfp4Gpu&&) noexcept = default;
Nvfp4Gpu& Nvfp4Gpu::operator=(Nvfp4Gpu&&) noexcept = default;
Result<double> Nvfp4Gpu::dispatch(uint32_t grid) { return impl_->dispatch(grid); }
Result<PipelineDiagnostics> Nvfp4Gpu::diagnostics() const { return impl_->diagnostics(); }
Result<std::array<PipelineDiagnostics, 3>> Nvfp4Gpu::phase_diagnostics() const {
  return impl_->phase_diagnostics();
}
std::array<double, 3> Nvfp4Gpu::phase_ms() const { return impl_->phase_ms_; }
bool Nvfp4Gpu::uses_xmx_int8() const { return impl_->xmx_int8_; }
std::span<const float> Nvfp4Gpu::output() const { return impl_->output(); }
std::span<const uint32_t> Nvfp4Gpu::routed_experts() const { return impl_->routed_experts(); }
bool Nvfp4Gpu::gate_imported() const { return impl_->gate_import_.imported(); }
bool Nvfp4Gpu::down_imported() const { return impl_->down_import_.imported(); }

namespace {
constexpr auto kStorage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
constexpr uint32_t kReady = 0x40000000u;

Status check(VkResult result, const char* operation) {
  if (result != VK_SUCCESS)
    return failure(std::string(operation) + " VkResult=" + std::to_string(result), ErrorCode::vulkan);
  return {};
}

bool use_int8(const VkDeviceContext& ctx, PipelineSpec spec, bool xmx) {
  // Short intermediates have little projection work over which to amortize packing.
  return xmx && ctx.xmx_int8_supported() && ctx.xmx_anv_accumulator_layout() &&
         spec.batch_m <= 4 && spec.intermediate >= 128;
}

Result<const char*> shader_for(const VkDeviceContext& ctx, PipelineSpec spec, bool xmx, bool int8) {
  if (!xmx) return "build/moe_megakernel.spv";
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout())
    return failure("XMX NVFP4 requires the qualified SIMD8 ANV matrix layout and FP32 buffer atomic add", ErrorCode::unsupported);
  if (spec.weight_format != 1 || spec.batch_m > 8 || spec.hidden % 64 ||
      spec.intermediate % 64 || spec.experts < 8 || spec.experts > 128)
    return failure("unsupported XMX NVFP4 shape");
  const uint64_t shared_bytes = 2048u + 32u + 8u +
      spec.experts * (sizeof(float) + sizeof(uint32_t)) + spec.batch_m * 8u * sizeof(float) +
      std::min(spec.experts, spec.batch_m * 8u) * sizeof(uint32_t) + 16u;
  if (shared_bytes > ctx.properties().limits.maxComputeSharedMemorySize || shared_bytes > 32768u)
    return failure("XMX NVFP4 shape exceeds shared memory budget");
  return int8 ? "build/moe_xmx_megakernel_int8.spv" : "build/moe_xmx_megakernel_fp16.spv";
}

Result<std::unique_ptr<PhasePipelines>> make_phases(VkDeviceContext& ctx, PipelineSpec spec, bool xmx) {
  if (!xmx || !ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout() ||
      !ctx.synchronization2_supported())
    return failure("phase-split NVFP4 requires the Arc 140T ANV XMX layout and synchronization2", ErrorCode::unsupported);
  if (spec.weight_format != 1 || !spec.batch_m ||
      (spec.batch_m > 4 && spec.batch_m != 6 && spec.batch_m != 8) || !spec.hidden ||
      !spec.intermediate || spec.hidden % 64 || spec.intermediate % 64 ||
      spec.experts < 8 || spec.experts > 128)
    return failure("unsupported phase-split NVFP4 shape");
  const auto limits = ctx.properties().limits;
  if (limits.maxComputeWorkGroupInvocations < MOE_PHASE_ROUTE_LOCAL_SIZE ||
      limits.maxComputeWorkGroupSize[0] < MOE_PHASE_ROUTE_LOCAL_SIZE)
    return failure("device cannot launch the phase-split Route workgroup", ErrorCode::unsupported);
  ZERO_ASSIGN(phases, PhasePipelines::create(ctx, spec));
  return std::make_unique<PhasePipelines>(std::move(phases));
}

size_t routing_words(PipelineSpec spec, bool xmx, bool phased) {
  const size_t header = size_t(spec.batch_m) * 16u;
  if (phased)
    return header + 1u + 2u * std::min(spec.experts, spec.batch_m * 8u) +
           size_t(spec.batch_m) * (spec.hidden / 2u + spec.experts);
  if (xmx) return header + size_t(kXmxMaxGrid) * 4u * spec.hidden;
  return header + size_t(spec.batch_m) * spec.hidden;
}

Result<Buffer> interleave_phase_weights(VkDeviceContext& ctx, PipelineSpec spec,
                                std::span<const uint8_t> source, bool gate_up,
                                PhaseWeightPacking packing, Nvfp4PanelLayout layout) {
  ZERO_ASSIGN(buffer, Buffer::create(ctx, packing.bytes(), kStorage));
  pack_phase_weights(source, {buffer.data<uint8_t>(), packing.bytes()}, packing, layout,
                     spec.experts, gate_up ? spec.intermediate : spec.hidden,
                     (gate_up ? spec.hidden : spec.intermediate) / 64u, gate_up);
  return buffer;
}

template <typename T>
Result<Buffer> upload(VkDeviceContext& ctx, std::span<const T> values, size_t count) {
  if (values.size() != count) return failure("NVFP4 tensor size does not match shape");
  ZERO_ASSIGN(buffer, Buffer::create(ctx, values.size_bytes(), kStorage));
  std::memcpy(buffer.mapped(), values.data(), values.size_bytes());
  return buffer;
}

void reset_phase_output(VkCommandBuffer cmd, const Buffer& output) {
  constexpr auto compute = VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT;
  constexpr auto clear = VK_PIPELINE_STAGE_2_CLEAR_BIT;
  constexpr auto read = VK_ACCESS_2_SHADER_STORAGE_READ_BIT;
  constexpr auto write = VK_ACCESS_2_SHADER_STORAGE_WRITE_BIT;
  constexpr auto transfer_write = VK_ACCESS_2_TRANSFER_WRITE_BIT;
  // Complete the first pass before reusing RoutingScratch and SwiGluHandoff.
  VkMemoryBarrier2 barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER_2, nullptr,
                           compute, write, compute | clear, read | write | transfer_write};
  VkDependencyInfo dep{VK_STRUCTURE_TYPE_DEPENDENCY_INFO};
  dep.memoryBarrierCount = 1;
  dep.pMemoryBarriers = &barrier;
  vkCmdPipelineBarrier2(cmd, &dep);
  // Down uses atomics, so the second pass must start with zero output.
  vkCmdFillBuffer(cmd, output.handle(), 0, output.size(), 0);
  barrier = {VK_STRUCTURE_TYPE_MEMORY_BARRIER_2, nullptr,
             clear, transfer_write, compute, read | write};
  vkCmdPipelineBarrier2(cmd, &dep);
}

} // namespace

Nvfp4Gpu::Impl::Impl(VkDeviceContext&& ctx, PipelineSpec spec, bool xmx, Nvfp4CacheMode cache)
    : ctx_(std::move(ctx)), spec_(spec), xmx_(xmx), xmx_int8_(false), cache_(cache) {}

Result<Nvfp4Gpu> Nvfp4Gpu::create(
    PipelineSpec spec, const Nvfp4GpuInputs& tensors, bool xmx, bool timing,
    bool phased, Nvfp4CacheMode cache) {
  if (!spec.batch_m || spec.batch_m > 8 || !spec.hidden || !spec.intermediate ||
      spec.hidden % 64u || spec.intermediate % 64u || spec.experts < 8 ||
      spec.experts > 128 || spec.weight_format != 1)
    return failure("unsupported NVFP4 shape");
  if (!phased && cache == Nvfp4CacheMode::warm)
    return failure("warm L2 timing requires phase-split dispatch");
  const uint64_t expert_bytes = uint64_t(spec.hidden) * (spec.intermediate / 64u) * 36u;
  if (expert_bytes > SIZE_MAX / (2u * spec.experts))
    return failure("NVFP4 weight byte size overflows");
  const size_t down_bytes = expert_bytes * spec.experts;
  if (tensors.input.size() != uint64_t(spec.batch_m) * spec.hidden ||
      tensors.norm.size() != spec.hidden ||
      tensors.router.size() != uint64_t(spec.experts) * spec.hidden ||
      tensors.gate_scale.size() != spec.experts || tensors.down_scale.size() != spec.experts ||
      tensors.gate_up.size() != 2u * down_bytes || tensors.down.size() != down_bytes)
    return failure("NVFP4 tensor size does not match shape");
  ZERO_ASSIGN(ctx, VkDeviceContext::create());
  auto impl = std::unique_ptr<Impl>(new Impl(std::move(ctx), spec, xmx, cache));
  ZERO_CHECK(impl->initialize(tensors, timing, phased));
  return Nvfp4Gpu(std::move(impl));
}

Status Nvfp4Gpu::Impl::initialize(const Nvfp4GpuInputs& tensors, bool timing, bool phased) {
  const auto spec = spec_;
  const auto xmx = xmx_;
  const auto cache = cache_;
  xmx_int8_ = !phased && use_int8(ctx_, spec, xmx);
  if (phased) {
    ZERO_ASSIGN(phases, make_phases(ctx_, spec, xmx));
    phases_ = std::move(phases);
  } else {
    auto config = spec;
    config.full_subgroups = xmx;
    ZERO_ASSIGN(shader, shader_for(ctx_, spec, xmx, xmx_int8_));
    ZERO_ASSIGN(pipeline, ComputePipeline::create(ctx_, shader, config));
    pipeline_ = std::make_unique<ComputePipeline>(std::move(pipeline));
    ZERO_ASSIGN(resources,pipeline_->diagnostics(false));
    if(!resources.workgroup_memory_stats)
      return failure("NVFP4 bounded grid requires verified shared-memory statistics",ErrorCode::unsupported);
    grid_limit_=xmx_grid_limit(resources.slm_bytes);
  }
  ZERO_ASSIGN(input, upload(ctx_, tensors.input, size_t(spec.batch_m) * spec.hidden));
  input_ = std::move(input);
  ZERO_ASSIGN(norm, upload(ctx_, tensors.norm, spec.hidden));
  norm_ = std::move(norm);
  ZERO_ASSIGN(router, upload(ctx_, tensors.router, size_t(spec.experts) * spec.hidden));
  router_ = std::move(router);
  ZERO_ASSIGN(gate_scale, upload(ctx_, tensors.gate_scale, spec.experts));
  gate_scale_ = std::move(gate_scale);
  ZERO_ASSIGN(down_scale, upload(ctx_, tensors.down_scale, spec.experts));
  down_scale_ = std::move(down_scale);
  // INT8 handoff has 64 packed words and 8 scale words per K32 tile.
  ZERO_ASSIGN(handoff, Buffer::create(ctx_,
      (xmx ? std::min(spec.experts, spec.batch_m * 8u) : spec.batch_m) *
      (xmx_int8_ ? spec.intermediate / 32ull * 72u * sizeof(uint32_t)
                 : (phased ? spec.batch_m : 8u) * size_t(spec.intermediate) * sizeof(uint16_t)), kStorage));
  handoff_ = std::move(handoff);
  ZERO_ASSIGN(output, Buffer::create(ctx_, tensors.input.size_bytes(), kStorage |
      (cache == Nvfp4CacheMode::warm ? VK_BUFFER_USAGE_TRANSFER_DST_BIT : 0)));
  output_ = std::move(output);
  ZERO_ASSIGN(state, Buffer::create(ctx_, 4 * sizeof(uint32_t), kStorage));
  state_ = std::move(state);
  ZERO_ASSIGN(routing, Buffer::create(ctx_, routing_words(spec, xmx, phased) * sizeof(uint32_t), kStorage));
  routing_ = std::move(routing);
  if (timing && (!ctx_.timestamp_valid_bits() || ctx_.timestamp_valid_bits() > 64))
    return failure("compute queue has no valid timestamps", ErrorCode::unsupported);
  // Down can load dense token rows. Unselected rows start at zero and are never added to OutputY.
  if (phased) std::memset(handoff_.mapped(), 0, handoff_.size());
  const size_t down_bytes = size_t(spec.experts) * spec.hidden * (spec.intermediate / 64u) * 36u;

  // These Gate/Up formats are selected by the same batch specialization
  // as the payload loads in moe_gate_up.comp.
  using enum Nvfp4PanelLayout;
  const auto gate_format = !phased || spec.batch_m > 4 ? interleaved :
                           spec.batch_m == 4 ? split_k32 : split_k16;
  const auto down_format = phased ? split_k16 : interleaved;
  const size_t alignment = std::max<size_t>(64, ctx_.properties().limits.minStorageBufferOffsetAlignment);
  const auto gate_packing = phase_weight_packing(2u * down_bytes, alignment, gate_format);
  const auto down_packing = phase_weight_packing(down_bytes, alignment, down_format);
  if (phased) {
    ZERO_ASSIGN(gate, interleave_phase_weights(ctx_, spec, tensors.gate_up, true, gate_packing, gate_format));
    gate_ = std::move(gate);
    ZERO_ASSIGN(down, interleave_phase_weights(ctx_, spec, tensors.down, false, down_packing, down_format));
    down_ = std::move(down);
  } else {
    // GGUF spans may reference read-only file mappings. Copy into owned Vulkan
    // storage rather than importing them through an API requiring writable memory.
    ZERO_ASSIGN(gate, upload(ctx_, tensors.gate_up, 2u * down_bytes));
    gate_ = std::move(gate);
    ZERO_ASSIGN(down, upload(ctx_, tensors.down, down_bytes));
    down_ = std::move(down);
  }
  if (timing && cache == Nvfp4CacheMode::cold) {
    ZERO_ASSIGN(eviction, Buffer::create(ctx_, 20u * 1024u * 1024u, kStorage));
    eviction_ = std::move(eviction);
  }
  const auto gate = gate_.handle() ? gate_.handle() : gate_import_.handle();
  const auto down = down_.handle() ? down_.handle() : down_import_.handle();
  VkCommandPoolCreateInfo pool_info{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
  pool_info.queueFamilyIndex = ctx_.queue_family();
  pool_info.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
  ZERO_CHECK(check(vkCreateCommandPool(ctx_.device(), &pool_info, nullptr, &pool_), "NVFP4 command pool"));
  VkCommandBufferAllocateInfo allocate{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
  allocate.commandPool = pool_;
  allocate.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
  allocate.commandBufferCount = 1;
  ZERO_CHECK(check(vkAllocateCommandBuffers(ctx_.device(), &allocate, &command_), "NVFP4 command buffer"));
  if (timing) {
    VkQueryPoolCreateInfo info{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO};
    info.queryType = VK_QUERY_TYPE_TIMESTAMP;
    info.queryCount = phased ? PhasePipelines::kTimestampCount : 2u;
    ZERO_CHECK(check(vkCreateQueryPool(ctx_.device(), &info, nullptr, &queries_), "NVFP4 timestamp pool"));
  }
  // The phase shaders use the legacy Up and dispatch-state slots for
  // the separately aligned Gate/Up and Down header views.
  const std::array<VkDescriptorBufferInfo, 12> buffers{{
    {input_.handle(), 0, input_.size()}, {norm_.handle(), 0, norm_.size()},
    {router_.handle(), 0, router_.size()}, {gate, 0, gate_packing.payload_bytes},
    {gate, gate_packing.header_offset,
     gate_packing.header_bytes ? gate_packing.header_bytes : gate_packing.payload_bytes},
    {down, 0, down_packing.payload_bytes},
    {handoff_.handle(), 0, handoff_.size()}, {output_.handle(), 0, output_.size()},
    {phased ? down : state_.handle(), down_packing.header_offset,
     phased ? down_packing.header_bytes : state_.size()},
    {routing_.handle(), 0, routing_.size()},
    {gate_scale_.handle(), 0, gate_scale_.size()}, {down_scale_.handle(), 0, down_scale_.size()}
  }};
  VkDescriptorPoolSize size{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, uint32_t(buffers.size())};
  VkDescriptorPoolCreateInfo info{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
  info.maxSets = 1;
  info.poolSizeCount = 1;
  info.pPoolSizes = &size;
  ZERO_CHECK(check(vkCreateDescriptorPool(ctx_.device(), &info, nullptr, &descriptors_), "NVFP4 descriptor pool"));
  VkDescriptorSetLayout layout = phased ? phases_->descriptor_set_layout() : pipeline_->descriptor_set_layout();
  VkDescriptorSetAllocateInfo set_info{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
  set_info.descriptorPool = descriptors_;
  set_info.descriptorSetCount = 1;
  set_info.pSetLayouts = &layout;
  ZERO_CHECK(check(vkAllocateDescriptorSets(ctx_.device(), &set_info, &set_), "NVFP4 descriptor set"));
  std::array<VkWriteDescriptorSet, buffers.size()> writes{};
  for (uint32_t i = 0; i < writes.size(); ++i) {
    writes[i] = {VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET};
    writes[i].dstSet = set_;
    writes[i].dstBinding = i;
    writes[i].descriptorCount = 1;
    writes[i].descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
    writes[i].pBufferInfo = &buffers[i];
  }
  vkUpdateDescriptorSets(ctx_.device(), writes.size(), writes.data(), 0, nullptr);
  return {};
}

void Nvfp4Gpu::Impl::destroy_resources() {
  if (descriptors_) vkDestroyDescriptorPool(ctx_.device(), descriptors_, nullptr);
  if (queries_) vkDestroyQueryPool(ctx_.device(), queries_, nullptr);
  if (pool_) vkDestroyCommandPool(ctx_.device(), pool_, nullptr);
}
Nvfp4Gpu::Impl::~Impl() { destroy_resources(); }

Result<double> Nvfp4Gpu::Impl::dispatch(uint32_t grid) {
  if (phases_ && grid) return failure("phase-split dispatch has a shape-derived grid");
  if (!phases_ && (grid<2u || grid>grid_limit_))
    return failure("NVFP4 grid exceeds its verified shared-memory/scratch bounds");
  std::memset(state_.mapped(), 0, state_.size());
  std::memset(output_.mapped(), 0, output_.size()); // XMX Down accumulates with atomicAdd.
  if (queries_ && cache_ == Nvfp4CacheMode::cold) ZERO_CHECK(evict_cache(ctx_, eviction_));
  VkCommandBufferBeginInfo begin{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  begin.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
  ZERO_CHECK(check(vkBeginCommandBuffer(command_, &begin), "NVFP4 command begin"));
  if (phases_) {
    if (cache_ == Nvfp4CacheMode::warm) {
      ZERO_CHECK(phases_->record(command_, set_, VK_NULL_HANDLE));
      reset_phase_output(command_, output_);
    }
    ZERO_CHECK(phases_->record(command_, set_, queries_));
  } else {
    if (queries_) vkCmdResetQueryPool(command_, queries_, 0, 2);
    vkCmdBindDescriptorSets(command_, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline_->layout(), 0, 1, &set_, 0, nullptr);
    if (queries_) vkCmdWriteTimestamp(command_, VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT, queries_, 0);
    ZERO_CHECK(pipeline_->dispatch(command_, grid));
    if (queries_) vkCmdWriteTimestamp(command_, VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT, queries_, 1);
  }
  publish_moe_readback(command_);
  ZERO_CHECK(check(vkEndCommandBuffer(command_), "NVFP4 command end"));
  ZERO_CHECK(ctx_.submit_and_wait(command_));
  {
    std::bitset<128> active;
    for (uint32_t expert : routed_experts()) {
      if (expert >= spec_.experts) return failure("XMX returned an invalid expert ID", ErrorCode::vulkan);
      active.set(expert);
    }
    if (phases_) {
      if (active.count() != routing_.data<uint32_t>()[spec_.batch_m * 16u])
        return failure("phase-split routing active count differs from routed IDs", ErrorCode::vulkan);
    } else if(xmx_) {
      const auto* state = state_.data<uint32_t>();
      const auto check_claims = [&](uint32_t claims, uint32_t dimension, uint32_t rows_per_tile) {
        const size_t tiles = active.count() * (dimension / rows_per_tile);
        return claims >= tiles && claims <= tiles + grid * 16u;
      };
      const uint32_t rows_per_tile = xmx_int8_ ? 16u : 8u;
      if (active.count() < 8 || state[0] != 0x33333333u || state[1] != (kReady | grid) ||
          !check_claims(state[2], spec_.intermediate, rows_per_tile) ||
          !check_claims(state[3], spec_.hidden, rows_per_tile))
        return failure("XMX dispatch incomplete at grid=" + std::to_string(grid) +
            " arrivals=" + std::to_string(state[1]) + " gate_claims=" + std::to_string(state[2]) +
            " down_claims=" + std::to_string(state[3]), ErrorCode::vulkan);
    } else {
      ZERO_CHECK(check_scalar_completion(std::span<const uint32_t,4>(state_.data<uint32_t>(),4),grid,
          uint64_t(spec_.batch_m)*8*spec_.intermediate,uint64_t(spec_.batch_m)*spec_.hidden));
    }
  }
  if (!queries_) return 0.0;
  uint64_t timestamps[PhasePipelines::kTimestampCount]{};
  const uint32_t count = phases_ ? PhasePipelines::kTimestampCount : 2u;
  ZERO_CHECK(check(vkGetQueryPoolResults(ctx_.device(), queries_, 0, count, sizeof(timestamps),
                             timestamps, sizeof(uint64_t), VK_QUERY_RESULT_64_BIT), "NVFP4 timestamps"));
  const uint32_t valid_bits = ctx_.timestamp_valid_bits();
  const uint64_t mask = UINT64_MAX >> (64u - valid_bits);
  const auto duration = [&](uint32_t start, uint32_t end) {
    return double((timestamps[end] - timestamps[start]) & mask) *
           ctx_.properties().limits.timestampPeriod * 1e-6;
  };
  if (phases_) {
    for (uint32_t phase = 0; phase < phase_ms_.size(); ++phase)
      phase_ms_[phase] = duration(phase * 2u, phase * 2u + 1u);
  }
  return duration(0, count - 1u);
}

Result<PipelineDiagnostics> Nvfp4Gpu::Impl::diagnostics() const {
  if (!pipeline_) return failure("single-dispatch diagnostics require a single-dispatch pipeline");
  return pipeline_->diagnostics();
}

Result<std::array<PipelineDiagnostics, 3>> Nvfp4Gpu::Impl::phase_diagnostics() const {
  if (!phases_) return failure("phase diagnostics require the phase-split pipeline");
  ZERO_ASSIGN(result, phases_->diagnostics());
  constexpr std::array names{"route", "gate_up", "down"};
  for (size_t i = 0; i < result.size(); ++i) {
    const auto& diag = result[i];
    std::cout << "phase_pipeline=" << names[i] << " subgroup=" << diag.subgroup_size
              << " registers=" << diag.registers << " spills=" << diag.spills << " fills=" << diag.fills
              << " slm_bytes=" << diag.slm_bytes << " sends=" << diag.send_count
              << " cycles=" << diag.cycle_count << " instructions=" << diag.instruction_count << '\n';
  }
  ZERO_CHECK(PhasePipelines::require_diagnostics(result));
  return result;
}

std::span<const float> Nvfp4Gpu::Impl::output() const {
  return {output_.data<float>(), output_.size() / sizeof(float)};
}
std::span<const uint32_t> Nvfp4Gpu::Impl::routed_experts() const {
  return {routing_.data<uint32_t>(), size_t(spec_.batch_m) * 8u};
}
Status require_xmx_diagnostics(const PipelineDiagnostics& d, bool int8) {
  const uint32_t register_limit = int8 ? kXmxInt8RegisterLimit : 128u;
  const uint32_t subgroup = 8u;
  if (!d.register_spill_stats || d.subgroup_size != subgroup || d.registers > register_limit ||
      d.spills || d.fills || d.slm_bytes > 32768)
    return failure("XMX requires verified SIMD" + std::to_string(subgroup) + ", at most " + std::to_string(register_limit) +
                             " live registers, zero spills/fills and at most 32 KiB SLM", ErrorCode::vulkan);
  return {};
}

uint32_t xmx_grid_limit(uint32_t compiled_slm_bytes) {
  // Arc 140T has eight subslices and 64 KiB SLM per subslice. ANV rounds
  // pre-Xe2 allocations to powers of two. The bounded barrier is also
  // qualified at the resulting grid by the real-model preflight.
  if (compiled_slm_bytes > 65536u) return 0;
  const uint32_t allocated = std::bit_ceil(std::max(1024u, compiled_slm_bytes));
  return std::min(kXmxMaxGrid, 8u * (65536u / allocated));
}
} // namespace zero
