#include "non_moe_gpu.hpp"
#include "model_hotspots.hpp"
#include "kernel_alias.hpp"
#include "startup_trace.hpp"
#include <cstring>
#include <cmath>
#include <limits>
#include <numeric>
#include <unordered_map>
#include <tuple>
#include <unordered_set>

namespace zero {
Result<double> KernelBatch::Times::idle_ms() const {
  if (dispatch_ms.size() != dispatch_start_ms.size()) return failure("incomplete dispatch timestamps");
  std::vector<hotspots::Interval> intervals;
  for (size_t i = 0; i < dispatch_ms.size(); ++i)
    intervals.push_back({dispatch_start_ms[i], dispatch_ms[i]});
  ZERO_ASSIGN(timing, hotspots::attribute(intervals, total_ms));
  return timing.gap_ms;
}

namespace {
constexpr auto kCompute = VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT;
constexpr auto kStorageWrite = VK_ACCESS_2_SHADER_STORAGE_WRITE_BIT;
constexpr uint32_t kGraphBindings = 16;

Status check(VkResult result, const char* call) {
  if (result != VK_SUCCESS)
    return failure(std::string(call) + " returned " + std::to_string(result), ErrorCode::vulkan);
  return {};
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
  const uint32_t* indirect_args = nullptr;
  std::array<VkDescriptorBufferInfo,kGraphBindings> descriptors{};
};

KernelBatch::KernelBatch(VkDeviceContext& ctx, uint32_t capacity)
    : ctx_(ctx), capacity_(capacity) {}

Result<KernelBatch> KernelBatch::create(VkDeviceContext& ctx, uint32_t capacity) {
  KernelBatch batch(ctx, capacity);
  ZERO_CHECK(batch.initialize());
  return batch;
}

KernelBatch::KernelBatch(KernelBatch&& other) noexcept
    : ctx_(other.ctx_), capacity_(other.capacity_),
      unused_descriptor_(std::move(other.unused_descriptor_)),
      command_pool_(std::exchange(other.command_pool_, {})),
      descriptors_(std::exchange(other.descriptors_, {})),
      queries_(std::exchange(other.queries_, {})),
      commands_(std::exchange(other.commands_, {})), programs_(std::move(other.programs_)),
      dispatches_(std::move(other.dispatches_)), measurements_(std::move(other.measurements_)),
      replay_orders_(std::move(other.replay_orders_)), recorded_(std::exchange(other.recorded_, {})),
      prefix_count_(std::exchange(other.prefix_count_, 0)), carries_state_(other.carries_state_),
      last_command_(std::exchange(other.last_command_, {})),
      compute_barriers_(other.compute_barriers_), graph_(std::move(other.graph_)),
      graph_scope_(other.graph_scope_), graph_buffers_(std::move(other.graph_buffers_)), aliases_(other.aliases_),
      prefix_graph_(std::move(other.prefix_graph_)), profile_graphs_(std::move(other.profile_graphs_)),
      cache_queries_(std::move(other.cache_queries_)),recorded_cache_groups_(std::move(other.recorded_cache_groups_)) {}

Status KernelBatch::initialize() {
  if (!capacity_ || capacity_ > UINT32_MAX / kGraphBindings ||
      ctx_.properties().limits.maxPerStageDescriptorStorageBuffers < kGraphBindings)
    return failure("Invalid Vulkan graph capacity");
  if (!ctx_.synchronization2_supported() || !ctx_.timestamp_valid_bits())
    return failure("Non-MoE kernels require synchronization2 and compute timestamps", ErrorCode::unsupported);
  ZERO_ASSIGN(unused, kernel_buffer(ctx_, 16));
  unused_descriptor_ = std::move(unused);
  const auto device = ctx_.device();
  VkCommandPoolCreateInfo ci{VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
  ci.flags=VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
  ci.queueFamilyIndex = ctx_.queue_family();
  ZERO_CHECK(check(vkCreateCommandPool(device, &ci, nullptr, &command_pool_), "vkCreateCommandPool"));
  const VkCommandBufferAllocateInfo ai{VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO, nullptr,
                                      command_pool_, VK_COMMAND_BUFFER_LEVEL_PRIMARY, uint32_t(commands_.size())};
  ZERO_CHECK(check(vkAllocateCommandBuffers(device, &ai, commands_.data()), "vkAllocateCommandBuffers"));
  const VkDescriptorPoolSize size{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, capacity_ * kGraphBindings};
  const VkDescriptorPoolCreateInfo di{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO, nullptr,
                                     0, capacity_, 1, &size};
  ZERO_CHECK(check(vkCreateDescriptorPool(device, &di, nullptr, &descriptors_), "vkCreateDescriptorPool"));
  const VkQueryPoolCreateInfo qi{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO, nullptr, 0,
                                 VK_QUERY_TYPE_TIMESTAMP, capacity_ * 2 + 2, 0};
  ZERO_CHECK(check(vkCreateQueryPool(device, &qi, nullptr, &queries_), "vkCreateQueryPool"));
  return {};
}

KernelBatch::~KernelBatch() { destroy(); }

Status KernelBatch::set_scope(DispatchScope scope) {
  if (recorded_[0] || recorded_[1] || recorded_[2]) return failure("cannot label a sealed graph");
  graph_scope_ = uint32_t(graph_.scopes.size());
  graph_.scopes.push_back(std::move(scope));
  return {};
}

Result<const DispatchGraph*> KernelBatch::recorded_graph() const {
  if (!recorded_[0]) return failure("kernel graph has not been recorded");
  return &graph_;
}

void KernelBatch::destroy() {
  const auto device = ctx_.device();
  if (command_pool_) vkDestroyCommandPool(device, std::exchange(command_pool_, {}), nullptr);
  if (queries_) vkDestroyQueryPool(device, std::exchange(queries_, {}), nullptr);
  if (descriptors_) vkDestroyDescriptorPool(device, std::exchange(descriptors_, {}), nullptr);
}

Status KernelBatch::add(std::string name, std::string_view shader, PipelineSpec spec,
                      std::array<uint32_t, 3> grid, std::initializer_list<KernelBinding> bindings,
                      uint64_t modeled_bytes, const Buffer* indirect, VkDeviceSize indirect_offset,
                      DispatchTensorShape tensor_shape) {
  StartupScope startup("Register graph dispatch");
  if (!command_pool_ || !descriptors_ || !queries_) return failure("uninitialized kernel batch");
  if (recorded_[0] || recorded_[1] || recorded_[2] || dispatches_.size() == capacity_)
    return failure("Kernel batch is sealed or full");
  if (bindings.size() > kGraphBindings) return failure("too many kernel bindings");
  std::array<bool, kGraphBindings> bound{};
  for (const auto& binding : bindings) {
    if (binding.index >= kGraphBindings || bound[binding.index] || !binding.buffer.handle() ||
        !binding.buffer.size() || binding.buffer.size() > ctx_.properties().limits.maxStorageBufferRange)
      return failure("invalid storage buffer for " + name);
    bound[binding.index] = true;
  }
  if (indirect) {
    if (!indirect->handle() || indirect_offset % 4 || indirect_offset > indirect->size() ||
        indirect->size() - indirect_offset < sizeof(VkDispatchIndirectCommand))
      return failure("invalid dispatch arguments for " + name);
  } else {
    for (size_t i = 0; i < grid.size(); ++i)
      if (!grid[i] || grid[i] > ctx_.properties().limits.maxComputeWorkGroupCount[i])
        return failure("invalid dispatch grid for " + name);
  }
  if (gate_ && !indirect) {
    if (gate_->used == KernelGate::kSlots) return failure("dispatch gate is full at " + name);
    indirect_offset = VkDeviceSize(gate_->used) * 12;
    for (uint32_t i = 0; i < 3; ++i)
      gate_->args.data<uint32_t>()[gate_->used*3+i] = gate_->grids.data<uint32_t>()[gate_->used*3+i] = grid[i];
    indirect = &gate_->args;
    ++gate_->used;
  }
  spec.full_subgroups = true;
  // Fused graph kernels append bindings 12..15; the existing tensor ABI stays
  // at bindings 0..11. Standalone Step 1 pipelines retain their 12-entry layout.
  spec.storage_bindings = kGraphBindings;
  StartupScope lookup("Pipeline cache and layout lookup");
  const auto found = std::ranges::find_if(programs_, [&](const auto& entry) {
    return entry->shader == shader && spec_key(entry->spec) == spec_key(spec);
  });
  const Program* selected = found == programs_.end() ? nullptr : found->get();
  if (!selected) {
    ZERO_ASSIGN(pipeline, ComputePipeline::create(ctx_, "build/" + std::string(shader) + ".spv", spec));
    auto program = std::unique_ptr<Program>(new Program{std::string(shader), spec, std::move(pipeline), {}});
    auto& d = program->diagnostic;
    ZERO_ASSIGN(diagnostic, program->pipeline.diagnostics(false));
    d = diagnostic;
    if (!d.available || !d.register_spill_stats || d.subgroup_size != kernel_subgroup_size(shader,spec.weight_format) ||
        d.registers == 0 || d.registers > 64 || d.spills || d.fills)
      return failure(name + " executable gate failed (SIMD=" +
          std::to_string(d.subgroup_size) + ", registers=" + std::to_string(d.registers) +
          ", spills=" + std::to_string(d.spills) + ", fills=" + std::to_string(d.fills) +
          ", shader=" + std::string(shader) + ", M=" + std::to_string(spec.batch_m) +
          ", hidden=" + std::to_string(spec.hidden) +
          ", config=" + std::to_string(spec.weight_format) + ")", ErrorCode::validation);
    selected = program.get();
    programs_.push_back(std::move(program));
  }
  const auto& program = *selected;
  lookup.finish();
  StartupScope descriptor_allocation("Allocate descriptor sets");
  const auto layout = program.pipeline.descriptor_set_layout();
  const VkDescriptorSetAllocateInfo ai{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO,
                                       nullptr, descriptors_, 1, &layout};
  VkDescriptorSet set{};
  ZERO_CHECK(check(vkAllocateDescriptorSets(ctx_.device(), &ai, &set), "vkAllocateDescriptorSets"));
  descriptor_allocation.finish();
  StartupScope descriptor_writes("Build descriptors and dispatch metadata");
  std::array<VkDescriptorBufferInfo, kGraphBindings> buffers{};
  // One shader module can retain descriptors for other specialization modes.
  for (uint32_t i = 0; i < buffers.size(); ++i) {
    buffers[i] = {unused_descriptor_.handle(), 0, unused_descriptor_.size()};
  }
  Dispatch dispatch{&program.pipeline, set, grid, {}};
  RecordedDispatch trace{std::string(name), std::string(shader), graph_scope_,
                         program.diagnostic.registers, grid, {}};
  trace.workgroup = program.pipeline.workgroup_size();
  trace.shader_hash = program.pipeline.shader_hash();
  trace.specialization = {spec.batch_m,spec.hidden,spec.intermediate,spec.experts,spec.weight_format};
  trace.tensor_shape = tensor_shape;
  trace.requested_subgroup = program.pipeline.subgroup_size();
  const auto& diagnostic = program.diagnostic;
  if (diagnostic.available) trace.subgroup = diagnostic.subgroup_size;
  if (diagnostic.live_register_stats) trace.grfs = diagnostic.registers;
  if (diagnostic.spill_stats) trace.spills = diagnostic.spills;
  if (diagnostic.fill_stats) trace.fills = diagnostic.fills;
  if (diagnostic.workgroup_memory_stats) trace.slm_bytes = diagnostic.slm_bytes;
  const auto buffer_id = [&](VkBuffer handle) {
    return graph_buffers_.try_emplace(handle, uint32_t(graph_buffers_.size()+1)).first->second;
  };
  if (indirect) {
    dispatch.indirect = indirect->handle();
    dispatch.indirect_offset = indirect_offset;
    dispatch.indirect_args = indirect->data<uint32_t>() + indirect_offset/4;
    dispatch.uses.emplace_back(dispatch.indirect, false);
    trace.indirect_buffer = buffer_id(dispatch.indirect);
    trace.indirect_offset = indirect_offset;
    trace.buffers.push_back({trace.indirect_buffer, UINT32_MAX, indirect->size(), false});
  }
  for (const auto& [index, buffer, writes_buffer] : bindings) {
    buffers[index] = {buffer.handle(), 0, buffer.size()};
    dispatch.uses.emplace_back(buffer.handle(), writes_buffer);
    trace.buffers.push_back({buffer_id(buffer.handle()), index, buffer.size(), writes_buffer});
  }
  // Buffers may still be unbound during lifetime planning. Publish descriptors
  // only at prepare(), after surviving allocations have their backing memory.
  dispatch.descriptors=buffers;
  dispatches_.push_back(std::move(dispatch));
  graph_.dispatches.push_back(std::move(trace));
  measurements_.push_back({std::move(name), program.diagnostic, modeled_bytes});
  return {};
}

Result<KernelBatch::AliasSummary> KernelBatch::alias_transient(std::span<Buffer* const> transient, bool compact) {
  StartupScope startup("Resolve transient buffer aliases");
  if (recorded_[0] || recorded_[1] || recorded_[2]) return failure("Kernel batch is sealed");
  const auto id_of = [&](VkBuffer handle) {
    const auto found = graph_buffers_.find(handle);
    return found == graph_buffers_.end() ? 0u : found->second;
  };
  std::unordered_map<uint32_t, uint64_t> candidates;
  std::unordered_map<uint32_t, VkBuffer> handles;
  for (const auto* buffer : transient) {
    if (!buffer || !buffer->handle()) return failure("invalid transient buffer");
    if (const auto id = id_of(buffer->handle()); id) {
      candidates.emplace(id, buffer->size());
      handles.emplace(id, buffer->handle());
    }
  }
  // Indirect arguments keep their own memory.
  for (const auto& dispatch : dispatches_)
    if (dispatch.indirect) candidates.erase(id_of(dispatch.indirect));
  std::vector<std::vector<AliasUse>> uses(dispatches_.size());
  for (size_t i = 0; i < dispatches_.size(); ++i)
    for (const auto& [handle, writes] : dispatches_[i].uses) uses[i].push_back({id_of(handle), writes});
  StartupScope planning("Plan transient lifetimes");
  const auto plan = plan_aliases(uses, candidates, compact);
  planning.finish();
  StartupScope rebinding("Rebind aliased descriptors");
  const auto owner = [&](uint32_t id) {
    const auto found = plan.find(id);
    return found == plan.end() ? id : found->second;
  };
  for (size_t i = 0; i < dispatches_.size(); ++i) {
    auto& dispatch = dispatches_[i];
    for (auto& use : graph_.dispatches[i].buffers) {
      const auto shared = owner(use.buffer);
      if (shared == use.buffer) continue;
      const auto found = handles.find(shared);
      if (found == handles.end() || use.binding >= dispatch.descriptors.size())
        return failure("invalid alias owner or descriptor binding",ErrorCode::internal);
      // The range keeps the original size: shaders read buffer lengths.
      dispatch.descriptors[use.binding]={found->second,0,use.bytes};
      use.buffer = shared;
    }
    for (auto& [handle, writes] : dispatch.uses) {
      const auto id = id_of(handle);
      if (const auto shared = owner(id); shared != id) {
        const auto found = handles.find(shared);
        if (found == handles.end()) return failure("invalid alias owner",ErrorCode::internal);
        handle = found->second;
      }
    }
  }
  rebinding.finish();
  StartupScope release("Release aliased buffer owners");
  AliasSummary summary{plan.size(), 0};
  for (const auto& [id, shared] : plan) summary.slots += id == shared;
  // No command buffer has been recorded yet. Every descriptor and dependency
  // now names the surviving owner, so destroying an unused allocation is safe
  // both for the first submission and subsequent graph replays.
  for (auto* buffer : transient) {
    if (const auto id = id_of(buffer->handle()); owner(id) != id) {
      summary.released_bytes += buffer->size();
      graph_buffers_.erase(buffer->handle());
      *buffer = Buffer{};
    }
  }
  aliases_ = summary;
  graph_.released_transient_bytes += summary.released_bytes;
  return summary;
}

Status KernelBatch::record(uint32_t command_index, size_t count) {
  StartupScope startup("Record Vulkan command buffer");
  if (!count || count > dispatches_.size()) return failure("invalid kernel batch range");
  if (command_index >= commands_.size()) return failure("invalid command buffer index");
  if (!commands_[command_index] || !queries_) return failure("uninitialized kernel batch");
  if (std::ranges::none_of(recorded_,[](bool value){return value;})) {
    StartupScope descriptors("Update descriptor sets after buffer planning");
    std::array<VkWriteDescriptorSet,kGraphBindings> writes{};
    for (const auto& dispatch:dispatches_) {
      for (uint32_t i=0;i<writes.size();++i)
        writes[i]={VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET,nullptr,dispatch.set,i,0,1,
                   VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,nullptr,&dispatch.descriptors[i],nullptr};
      vkUpdateDescriptorSets(ctx_.device(),writes.size(),writes.data(),0,nullptr);
    }
  }
  const bool profile_dispatches = command_index & 1;
  const bool cache_profile=profile_dispatches && ctx_.cache_counter_group().has_value();
  if (cache_profile && (!cache_queries_ || cache_queries_->group()!=*ctx_.cache_counter_group()))
    return failure("cache query group does not match command recording",ErrorCode::internal);
  DispatchGraph* trace = command_index == 0 ? &graph_ : command_index == 2 ? &prefix_graph_ : nullptr;
  if (trace) trace->commands.clear();
  auto command = commands_[command_index];
  const VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  ZERO_CHECK(check(vkBeginCommandBuffer(command, &bi), "vkBeginCommandBuffer"));
  const auto query_count = profile_dispatches ? uint32_t(count * 2 + 2) : 2u;
  vkCmdResetQueryPool(command, queries_, 0, query_count);
  vkCmdWriteTimestamp2(command, VK_PIPELINE_STAGE_2_ALL_COMMANDS_BIT, queries_, 0);
  VkMemoryBarrier2 barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER_2, nullptr, kCompute, kStorageWrite,
                           kCompute, VK_ACCESS_2_SHADER_STORAGE_READ_BIT | kStorageWrite};
  constexpr auto kIndirect = VK_PIPELINE_STAGE_2_DRAW_INDIRECT_BIT;
  constexpr auto kIndirectRead = VK_ACCESS_2_INDIRECT_COMMAND_READ_BIT;
  std::unordered_set<VkBuffer> arguments;
  for (const auto& dispatch : std::span(dispatches_).first(count))
    if (dispatch.indirect) arguments.insert(dispatch.indirect);
  const VkDependencyInfo dependency{VK_STRUCTURE_TYPE_DEPENDENCY_INFO, nullptr, 0, 1, &barrier};
  const auto trace_barrier = [&](const char* purpose) {
    if (trace) trace->commands.push_back({true,0,barrier,purpose});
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
    StartupScope scheduling("Resolve dependency depths and dispatch schedule");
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
  replay_orders_[command_index] = order;
  StartupScope emission("Emit dispatch commands and dependency barriers");
  std::unordered_set<VkBuffer> pending_reads, pending_writes;
  bool pending_argument_reads = false, pending_argument_writes = false;
  size_t barriers = 0;
  for (uint32_t i = 0; i < order.size(); ++i) {
    const auto& [pipeline, set, grid, uses, indirect, indirect_offset, indirect_args, descriptor_infos] = dispatches_[order[i]];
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
    if (profile_dispatches)
      vkCmdWriteTimestamp2(command, kCompute, queries_, 2*i+1);
    if (cache_profile) cache_queries_->begin(command,i);
    if (indirect) ZERO_CHECK(pipeline->dispatch_indirect(command, indirect, indirect_offset));
    else ZERO_CHECK(pipeline->dispatch(command, grid[0], grid[1], grid[2]));
    if (trace) trace->commands.push_back({false,order[i]});
    if (cache_profile) cache_queries_->end(command,i);
    if (profile_dispatches) vkCmdWriteTimestamp2(command,kCompute,queries_,2*i+2);
  }
  barrier.srcStageMask = kCompute;
  barrier.dstStageMask = VK_PIPELINE_STAGE_2_HOST_BIT;
  barrier.dstAccessMask = VK_ACCESS_2_HOST_READ_BIT;
  vkCmdPipelineBarrier2(command, &dependency);
  trace_barrier("host readback");
  vkCmdWriteTimestamp2(command,VK_PIPELINE_STAGE_2_ALL_COMMANDS_BIT,queries_,query_count-1);
  ZERO_CHECK(check(vkEndCommandBuffer(command), "vkEndCommandBuffer"));
  if (command_index == 0) compute_barriers_ = barriers;
  recorded_[command_index] = true;
  return {};
}

Status KernelBatch::prepare(size_t tail_dispatches, bool carries_state) {
  if (recorded_[0] || recorded_[1] || recorded_[2])
    return failure("kernel batch already prepared");
  carries_state_ = carries_state;
  if (tail_dispatches >= dispatches_.size()) return failure("invalid graph tail size");
  if (!recorded_[0]) ZERO_CHECK(record(0, dispatches_.size()));
  if (tail_dispatches && !recorded_[2]) {
    prefix_graph_ = graph_;
    prefix_count_ = dispatches_.size() - tail_dispatches;
    ZERO_CHECK(record(2, prefix_count_));
  }
  return {};
}

Status KernelBatch::run_prefix(const std::function<Status()>& on_submitted, bool profile_dispatches) {
  if (!prefix_count_ || !recorded_[2]) return failure("no kernel graph prefix");
  const uint32_t index = profile_dispatches ? 3 : 2;
  if (profile_dispatches) ZERO_CHECK(prepare_cache_profile(index,prefix_count_));
  if (!recorded_[index]) ZERO_CHECK(record(index,prefix_count_));
  last_command_.reset();
  ZERO_CHECK(ctx_.submit_and_wait(commands_[index],on_submitted));
  last_command_ = index;
  return {};
}

Status KernelBatch::run(bool profile_dispatches, const std::function<Status()>& on_submitted) {
  const uint32_t index = profile_dispatches ? 1 : 0;
  if (profile_dispatches) ZERO_CHECK(prepare_cache_profile(index,dispatches_.size()));
  if (!recorded_[index]) ZERO_CHECK(record(index,dispatches_.size()));
  last_command_.reset();
  ZERO_CHECK(ctx_.submit_and_wait(commands_[index],on_submitted));
  last_command_ = index;
  return {};
}

Result<KernelBatch::Times> KernelBatch::timings() const {
  if (!last_command_) return failure("kernel batch has not run");
  const bool profiled = *last_command_ & 1;
  const auto& order = replay_orders_[*last_command_];
  std::vector<uint64_t> ticks(profiled ? order.size()*2+2 : 2);
  ZERO_CHECK(check(vkGetQueryPoolResults(ctx_.device(), queries_, 0, uint32_t(ticks.size()),
                            ticks.size() * sizeof(uint64_t), ticks.data(), sizeof(uint64_t),
                            VK_QUERY_RESULT_64_BIT | VK_QUERY_RESULT_WAIT_BIT), "vkGetQueryPoolResults"));
  const uint32_t bits = ctx_.timestamp_valid_bits();
  const uint64_t mask = bits == 64 ? UINT64_MAX : (uint64_t{1} << bits) - 1;
  const double scale = ctx_.properties().limits.timestampPeriod * 1e-6;
  auto elapsed = [=](uint64_t start, uint64_t end) { return double((end - start) & mask) * scale; };
  Times result;
  if (profiled) {
    result.dispatch_ms.resize(order.size());
    result.dispatch_start_ms.resize(order.size());
    for (size_t i = 0; i < order.size(); ++i) {
      const auto registration = order[i];
      result.dispatch_ms[registration] = elapsed(ticks[2*i+1], ticks[2*i+2]);
      result.dispatch_start_ms[registration] = elapsed(ticks.front(), ticks[2*i+1]);
    }
  }
  result.total_ms = elapsed(ticks.front(), ticks.back());
  return result;
}

Result<KernelProfile> KernelBatch::profile() const {
  if (!last_command_ || !(*last_command_ & 1))
    return failure("kernel batch was not run with dispatch profiling");
  ZERO_ASSIGN(times, timings());
  KernelProfile result;
  result.total_ms = times.total_ms;
  result.timestamp_resolution_us = ctx_.properties().limits.timestampPeriod*1e-3;
  const auto graph_index = *last_command_ == 3 ? 1u : 0u;
  if (!profile_graphs_[graph_index]) profile_graphs_[graph_index] = std::make_shared<const DispatchGraph>(graph_index ? prefix_graph_ : graph_);
  result.graph = profile_graphs_[graph_index];
  const auto& order = replay_orders_[*last_command_];
  result.entries.reserve(measurements_.size());
  std::vector<std::vector<CacheCounterValue>> cache_values;
  if (recorded_cache_groups_[*last_command_]) {
    if (!cache_queries_) return failure("cache query results unavailable");
    ZERO_ASSIGN(values,cache_queries_->read(uint32_t(order.size())));cache_values=std::move(values);
  }
  size_t slot=0;
  for (uint32_t registration : order) {
    const auto& measurement = measurements_[registration];
    result.entries.push_back({measurement.name, times.dispatch_ms[registration], measurement.modeled_bytes,
                             times.dispatch_start_ms[registration], registration});
    if (!cache_values.empty()) result.entries.back().cache_counters=std::move(cache_values[slot]);
    ++slot;
    const auto& dispatch = dispatches_[registration];
    // Mapped readback is an actual launch grid only when the argument storage
    // survives unchanged after this dispatch. Otherwise leave it unavailable.
    const auto position = std::ranges::find(order,registration);
    const bool overwritten = dispatch.indirect && std::any_of(position+1,order.end(),[&](auto id) {
      return std::ranges::any_of(dispatches_[id].uses,[&](auto use){return use.first == dispatch.indirect && use.second;});
    });
    if (dispatch.indirect_args && !overwritten)
      result.entries.back().runtime_grid = std::array{dispatch.indirect_args[0],dispatch.indirect_args[1],dispatch.indirect_args[2]};
  }
  return result;
}

Result<KernelGate> KernelGate::create(VkDeviceContext& ctx) {
  KernelGate gate;
  ZERO_ASSIGN(args, Buffer::create(ctx, kSlots*12, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT | VK_BUFFER_USAGE_INDIRECT_BUFFER_BIT));
  ZERO_ASSIGN(grids, kernel_buffer(ctx, kSlots*12));
  gate.args = std::move(args); gate.grids = std::move(grids);
  std::memset(gate.args.mapped(), 0, gate.args.size());
  std::memset(gate.grids.mapped(), 0, gate.grids.size());
  return gate;
}

Result<Buffer> kernel_buffer(VkDeviceContext& ctx, size_t bytes) {
  if (!bytes) return failure("kernel storage buffer size must be nonzero");
  return Buffer::create(ctx, bytes, VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
}

Result<float> kernel_max_error(std::span<const float> actual, std::span<const float> expected) {
  if (actual.size() != expected.size()) return failure("kernel accuracy shape mismatch");
  float error = 0;
  for (size_t i = 0; i < actual.size(); ++i) {
    if (!std::isfinite(actual[i]) || !std::isfinite(expected[i]))
      return std::numeric_limits<float>::infinity();
    error = std::max(error, std::abs(actual[i] - expected[i]));
  }
  return error;
}

Status require_kernel_accuracy(std::string_view name, float error, float limit) {
  if (!(error < limit))
    return failure(std::string(name) + " max_abs_err=" + std::to_string(error) +
                             " exceeded " + std::to_string(limit), ErrorCode::validation);
  return {};
}
}
