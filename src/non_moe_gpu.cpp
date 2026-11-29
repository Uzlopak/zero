#include "non_moe_gpu.hpp"
#include <cmath>
#include <limits>
#include <numeric>
#include <unordered_map>
#include <stdexcept>
#include <tuple>
#include <unordered_set>

namespace zero {
namespace {
constexpr auto kCompute = VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT;
constexpr auto kStorageWrite = VK_ACCESS_2_SHADER_STORAGE_WRITE_BIT;
constexpr uint32_t kGraphBindings = 16;

void check(VkResult result, const char* call) {
  if (result != VK_SUCCESS)
    throw std::runtime_error(std::string(call) + " returned " + std::to_string(result));
}

auto spec_key(const PipelineSpec& s) {
  return std::tie(s.batch_m, s.hidden, s.intermediate, s.experts, s.weight_format);
}
}

struct KernelBatch::Program {
  std::string shader;
  PipelineSpec spec;
  ComputePipeline pipeline;
  PipelineDiagnostics diagnostic;
};

struct KernelBatch::Dispatch {
  const ComputePipeline* pipeline;
  VkDescriptorSet set;
  std::array<uint32_t, 3> grid;
  std::vector<std::pair<VkBuffer, bool>> uses;
  VkBuffer indirect{};
  VkDeviceSize indirect_offset{};
};

KernelBatch::KernelBatch(VkDeviceContext& ctx, uint32_t capacity)
    : ctx_(ctx), capacity_(capacity), unused_descriptor_(kernel_buffer(ctx, 16)) {
  if (!capacity_ || capacity_ > UINT32_MAX / kGraphBindings ||
      ctx.properties().limits.maxPerStageDescriptorStorageBuffers < kGraphBindings)
    throw std::invalid_argument("Invalid Vulkan graph capacity");
  if (!ctx_.synchronization2_supported() || !ctx_.timestamp_valid_bits())
    throw std::runtime_error("Non-MoE kernels require synchronization2 and compute timestamps");
  const auto device = ctx_.device();
  try {
    VkCommandPoolCreateInfo ci{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
    ci.queueFamilyIndex = ctx_.queue_family();
    check(vkCreateCommandPool(device, &ci, nullptr, &command_pool_), "vkCreateCommandPool");
    const VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO, nullptr,
                                        command_pool_, VK_COMMAND_BUFFER_LEVEL_PRIMARY, uint32_t(commands_.size())};
    check(vkAllocateCommandBuffers(device, &ai, commands_.data()), "vkAllocateCommandBuffers");
    const VkDescriptorPoolSize size{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, capacity_ * kGraphBindings};
    const VkDescriptorPoolCreateInfo di{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO, nullptr,
                                       0, capacity_, 1, &size};
    check(vkCreateDescriptorPool(device, &di, nullptr, &descriptors_), "vkCreateDescriptorPool");
    const VkQueryPoolCreateInfo qi{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO, nullptr, 0,
                                   VK_QUERY_TYPE_TIMESTAMP, capacity_ * 2, 0};
    check(vkCreateQueryPool(device, &qi, nullptr, &queries_), "vkCreateQueryPool");
  } catch (...) {
    destroy();
    throw;
  }
}

KernelBatch::~KernelBatch() { destroy(); }

void KernelBatch::set_scope(DispatchScope scope) {
  if (recorded_[0]) throw std::logic_error("cannot label a sealed graph");
  graph_scope_ = uint32_t(graph_.scopes.size());
  graph_.scopes.push_back(std::move(scope));
}

const DispatchGraph& KernelBatch::recorded_graph() const {
  if (!recorded_[0]) throw std::logic_error("kernel graph has not been recorded");
  return graph_;
}

void KernelBatch::destroy() {
  const auto device = ctx_.device();
  if (command_pool_) vkDestroyCommandPool(device, command_pool_, nullptr);
  if (queries_) vkDestroyQueryPool(device, queries_, nullptr);
  if (descriptors_) vkDestroyDescriptorPool(device, descriptors_, nullptr);
}

void KernelBatch::add(std::string name, std::string_view shader, PipelineSpec spec,
                      std::array<uint32_t, 3> grid, std::initializer_list<KernelBinding> bindings,
                      uint64_t modeled_bytes, const Buffer* indirect, VkDeviceSize indirect_offset) {
  if (recorded_[0] || recorded_[1] || recorded_[2] || dispatches_.size() == capacity_)
    throw std::logic_error("Kernel batch is sealed or full");
  spec.full_subgroups = true;
  // Fused graph kernels append bindings 12..15; the existing tensor ABI stays
  // at bindings 0..11. Standalone Step 1 pipelines retain their 12-entry layout.
  spec.storage_bindings = kGraphBindings;
  const auto found = std::ranges::find_if(programs_, [&](const auto& entry) {
    return entry->shader == shader && spec_key(entry->spec) == spec_key(spec);
  });
  const Program* selected = found == programs_.end() ? nullptr : found->get();
  if (!selected) {
    auto program = std::unique_ptr<Program>(new Program{std::string(shader), spec,
        ComputePipeline(ctx_, "build/" + std::string(shader) + ".spv", spec), {}});
    auto& d = program->diagnostic;
    d = program->pipeline.diagnostics(false);
    if (!d.available || !d.register_spill_stats || d.subgroup_size != 16 ||
        d.registers == 0 || d.registers > 64 || d.spills || d.fills)
      throw std::runtime_error(name + " executable gate failed (SIMD=" +
          std::to_string(d.subgroup_size) + ", registers=" + std::to_string(d.registers) +
          ", spills=" + std::to_string(d.spills) + ", fills=" + std::to_string(d.fills) + ")");
    selected = program.get();
    programs_.push_back(std::move(program));
  }
  const auto& program = *selected;
  const auto layout = program.pipeline.descriptor_set_layout();
  const VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO,
                                       nullptr, descriptors_, 1, &layout};
  VkDescriptorSet set{};
  check(vkAllocateDescriptorSets(ctx_.device(), &ai, &set), "vkAllocateDescriptorSets");
  std::array<VkDescriptorBufferInfo, kGraphBindings> buffers{};
  std::array<VkWriteDescriptorSet, kGraphBindings> writes{};
  if (bindings.size() > writes.size()) throw std::invalid_argument("too many kernel bindings");
  // One shader module can retain descriptors for other specialization modes.
  for (uint32_t i = 0; i < buffers.size(); ++i) {
    buffers[i] = {unused_descriptor_.handle(), 0, unused_descriptor_.size()};
    writes[i] = {VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, nullptr, set, i, 0, 1,
                 VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, nullptr, &buffers[i], nullptr};
  }
  Dispatch dispatch{&program.pipeline, set, grid, {}};
  RecordedDispatch trace{std::string(name), std::string(shader), graph_scope_,
                         program.diagnostic.registers, grid, {}};
  const auto buffer_id = [&](VkBuffer handle) {
    return graph_buffers_.try_emplace(handle, uint32_t(graph_buffers_.size()+1)).first->second;
  };
  if (indirect) {
    if (!indirect->handle() || indirect_offset % 4 || indirect_offset > indirect->size() ||
        indirect->size() - indirect_offset < sizeof(VkDispatchIndirectCommand))
      throw std::invalid_argument("invalid dispatch arguments for " + name);
    dispatch.indirect = indirect->handle();
    dispatch.indirect_offset = indirect_offset;
    dispatch.uses.emplace_back(dispatch.indirect, false);
    trace.indirect_buffer = buffer_id(dispatch.indirect);
    trace.indirect_offset = indirect_offset;
    trace.buffers.push_back({trace.indirect_buffer, UINT32_MAX, indirect->size(), false});
  }
  for (const auto& [index, buffer, writes_buffer] : bindings) {
    if (index >= buffers.size() || !buffer.handle() ||
        buffer.size() > ctx_.properties().limits.maxStorageBufferRange)
      throw std::invalid_argument("invalid storage buffer for " + name);
    buffers[index] = {buffer.handle(), 0, buffer.size()};
    dispatch.uses.emplace_back(buffer.handle(), writes_buffer);
    trace.buffers.push_back({buffer_id(buffer.handle()), index, buffer.size(), writes_buffer});
  }
  vkUpdateDescriptorSets(ctx_.device(), writes.size(), writes.data(), 0, nullptr);
  dispatches_.push_back(std::move(dispatch));
  graph_.dispatches.push_back(std::move(trace));
  measurements_.push_back({std::move(name), program.diagnostic, modeled_bytes});
}

void KernelBatch::record(uint32_t command_index, size_t count) {
  if (!count || count > dispatches_.size()) throw std::logic_error("invalid kernel batch range");
  const bool profile_dispatches = command_index == 1;
  if (command_index == 0) graph_.commands.clear();
  auto command = commands_[command_index];
  const VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  check(vkBeginCommandBuffer(command, &bi), "vkBeginCommandBuffer");
  const auto query_count = profile_dispatches ? uint32_t(count * 2) : 2u;
  vkCmdResetQueryPool(command, queries_, 0, query_count);
  VkMemoryBarrier2 barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER_2, nullptr, kCompute, kStorageWrite,
                           kCompute, VK_ACCESS_2_SHADER_STORAGE_READ_BIT | kStorageWrite};
  constexpr auto kIndirect = VK_PIPELINE_STAGE_2_DRAW_INDIRECT_BIT;
  constexpr auto kIndirectRead = VK_ACCESS_2_INDIRECT_COMMAND_READ_BIT;
  std::unordered_set<VkBuffer> arguments;
  for (const auto& dispatch : std::span(dispatches_).first(count))
    if (dispatch.indirect) arguments.insert(dispatch.indirect);
  const VkDependencyInfo dependency{VK_STRUCTURE_TYPE_DEPENDENCY_INFO, nullptr, 0, 1, &barrier};
  const auto trace_barrier = [&](const char* purpose) {
    if (command_index == 0) graph_.commands.push_back({true,0,barrier,purpose});
  };
  // Recurrent storage is produced by the previous submission on this queue.
  if (carries_state_) {
    if (!arguments.empty()) {
      barrier.srcStageMask |= kIndirect;
      barrier.dstStageMask |= kIndirect;
      barrier.dstAccessMask |= kIndirectRead;
    }
    vkCmdPipelineBarrier2(command, &dependency);
    trace_barrier("previous submission / recurrent state");
  }
  std::vector<uint32_t> order(count);
  std::iota(order.begin(), order.end(), 0);
  {
    // Profiling must replay the same schedule and barriers as normal execution;
    // only timestamp commands differ. Preserve the ID map for query readback.
    // Group all independent work at each dependency depth. A write waits for
    // earlier readers as well as writers, so changing order preserves the KV ring.
    struct AccessDepth { uint32_t read_after{}, write_after{}; };
    std::unordered_map<VkBuffer, AccessDepth> after;
    std::vector<uint32_t> depths(count);
    for (uint32_t i : order) {
      for (const auto& [buffer, writes] : dispatches_[i].uses) {
        const auto& last = after[buffer];
        depths[i] = std::max(depths[i], writes ? std::max(last.write_after,last.read_after)
                                              : last.write_after);
      }
      for (const auto& [buffer, writes] : dispatches_[i].uses) {
        auto& last = after[buffer];
        auto& next = writes ? last.write_after : last.read_after;
        next = std::max(next, depths[i] + 1);
      }
    }
    std::ranges::stable_sort(order, {}, [&](uint32_t i) { return depths[i]; });
  }
  if (profile_dispatches) profile_order_ = order;
  std::unordered_set<VkBuffer> pending_reads, pending_writes;
  bool pending_argument_reads = false, pending_argument_writes = false;
  size_t barriers = 0;
  for (uint32_t i = 0; i < order.size(); ++i) {
    const auto& [pipeline, set, grid, uses, indirect, indirect_offset] = dispatches_[order[i]];
    // A global compute barrier publishes outstanding writes and also orders
    // read-before-write hazards, including GQA reads before KV-ring updates.
    const bool hazard = std::ranges::any_of(uses, [&](const auto& use) {
      const auto [buffer, writes] = use;
      return pending_writes.contains(buffer) || (writes && pending_reads.contains(buffer));
    });
    if (hazard) {
      barrier.srcStageMask = kCompute | (pending_argument_reads ? kIndirect : 0);
      barrier.dstStageMask = kCompute | (pending_argument_writes ? kIndirect : 0);
      barrier.dstAccessMask = VK_ACCESS_2_SHADER_STORAGE_READ_BIT | kStorageWrite |
                              (pending_argument_writes ? kIndirectRead : 0);
      vkCmdPipelineBarrier2(command, &dependency);
      trace_barrier("compute dependency");
      pending_argument_reads = pending_argument_writes = false;
      pending_reads.clear();
      pending_writes.clear();
      ++barriers;
    }
    for (const auto& [buffer, writes] : uses) {
      (writes ? pending_writes : pending_reads).insert(buffer);
      pending_argument_writes |= writes && arguments.contains(buffer);
    }
    pending_argument_reads |= indirect != VK_NULL_HANDLE;
    vkCmdBindDescriptorSets(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline->layout(),
                            0, 1, &set, 0, nullptr);
    if (profile_dispatches || i == 0)
      vkCmdWriteTimestamp2(command, kCompute, queries_, profile_dispatches ? 2 * i : 0);
    if (indirect) pipeline->dispatch_indirect(command, indirect, indirect_offset);
    else pipeline->dispatch(command, grid[0], grid[1], grid[2]);
    if (command_index == 0) graph_.commands.push_back({false,order[i]});
    if (profile_dispatches || i + 1 == count)
      vkCmdWriteTimestamp2(command, kCompute, queries_, profile_dispatches ? 2 * i + 1 : 1);
  }
  barrier.srcStageMask = kCompute;
  barrier.dstStageMask = VK_PIPELINE_STAGE_2_HOST_BIT;
  barrier.dstAccessMask = VK_ACCESS_2_HOST_READ_BIT;
  vkCmdPipelineBarrier2(command, &dependency);
  trace_barrier("host readback");
  check(vkEndCommandBuffer(command), "vkEndCommandBuffer");
  if (command_index == 0) compute_barriers_ = barriers;
  recorded_[command_index] = true;
}

void KernelBatch::prepare(size_t tail_dispatches, bool carries_state) {
  if (recorded_[0] || recorded_[1] || recorded_[2])
    throw std::logic_error("kernel batch already prepared");
  carries_state_ = carries_state;
  if (tail_dispatches >= dispatches_.size()) throw std::logic_error("invalid graph tail size");
  if (!recorded_[0]) record(0, dispatches_.size());
  if (tail_dispatches && !recorded_[2]) {
    prefix_count_ = dispatches_.size() - tail_dispatches;
    record(2, prefix_count_);
  }
}

void KernelBatch::run_prefix(const std::function<void()>& on_submitted) {
  if (!prefix_count_ || !recorded_[2]) throw std::logic_error("no kernel graph prefix");
  ctx_.submit_and_wait(commands_[2], on_submitted);
  last_profiled_ = false;
}

void KernelBatch::run(bool profile_dispatches, const std::function<void()>& on_submitted) {
  if (!recorded_[profile_dispatches]) record(profile_dispatches, dispatches_.size());
  ctx_.submit_and_wait(commands_[profile_dispatches], on_submitted);
  last_profiled_ = profile_dispatches;
}

KernelBatch::Times KernelBatch::timings() const {
  if (!last_profiled_.has_value()) throw std::logic_error("kernel batch has not run");
  std::vector<uint64_t> ticks(*last_profiled_ ? dispatches_.size() * 2 : 2);
  check(vkGetQueryPoolResults(ctx_.device(), queries_, 0, ticks.size(),
                            ticks.size() * sizeof(uint64_t), ticks.data(), sizeof(uint64_t),
                            VK_QUERY_RESULT_64_BIT | VK_QUERY_RESULT_WAIT_BIT), "vkGetQueryPoolResults");
  const uint32_t bits = ctx_.timestamp_valid_bits();
  const uint64_t mask = bits == 64 ? UINT64_MAX : (uint64_t{1} << bits) - 1;
  const double scale = ctx_.properties().limits.timestampPeriod * 1e-6;
  auto elapsed = [=](uint64_t start, uint64_t end) { return double((end - start) & mask) * scale; };
  Times result;
  if (*last_profiled_) {
    result.dispatch_ms.resize(profile_order_.size());
    result.dispatch_start_ms.resize(profile_order_.size());
    for (size_t i = 0; i < profile_order_.size(); ++i) {
      const auto registration = profile_order_[i];
      result.dispatch_ms[registration] = elapsed(ticks[2*i], ticks[2*i+1]);
      result.dispatch_start_ms[registration] = elapsed(ticks.front(), ticks[2*i]);
    }
  }
  result.total_ms = elapsed(ticks.front(), ticks.back());
  return result;
}

KernelProfile KernelBatch::profile() const {
  if (!last_profiled_.has_value() || !*last_profiled_)
    throw std::logic_error("kernel batch was not run with dispatch profiling");
  const auto times = timings();
  KernelProfile result;
  result.total_ms = times.total_ms;
  result.entries.reserve(measurements_.size());
  for (uint32_t registration : profile_order_) {
    const auto& measurement = measurements_[registration];
    result.entries.push_back({measurement.name, times.dispatch_ms[registration], measurement.modeled_bytes});
  }
  return result;
}

Buffer kernel_buffer(VkDeviceContext& ctx, size_t bytes) {
  if (!bytes) throw std::invalid_argument("kernel storage buffer size must be nonzero");
  return Buffer(ctx, bytes, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
}

float kernel_max_error(std::span<const float> actual, std::span<const float> expected) {
  if (actual.size() != expected.size()) throw std::invalid_argument("kernel accuracy shape mismatch");
  float error = 0;
  for (size_t i = 0; i < actual.size(); ++i) {
    if (!std::isfinite(actual[i]) || !std::isfinite(expected[i]))
      return std::numeric_limits<float>::infinity();
    error = std::max(error, std::abs(actual[i] - expected[i]));
  }
  return error;
}

void require_kernel_accuracy(std::string_view name, float error, float limit) {
  if (!(error < limit))
    throw std::runtime_error(std::string(name) + " max_abs_err=" + std::to_string(error) +
                             " exceeded " + std::to_string(limit));
}
}
