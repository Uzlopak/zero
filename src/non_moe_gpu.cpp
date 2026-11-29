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
constexpr uint32_t kDispatchCapacity = 64;
constexpr auto kCompute = VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT;
constexpr auto kStorageWrite = VK_ACCESS_2_SHADER_STORAGE_WRITE_BIT;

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
};

KernelBatch::KernelBatch(VkDeviceContext& ctx) : ctx_(ctx), unused_descriptor_(kernel_buffer(ctx, 16)) {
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
    const VkDescriptorPoolSize size{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, kDispatchCapacity * 12};
    const VkDescriptorPoolCreateInfo di{VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO, nullptr,
                                       0, kDispatchCapacity, 1, &size};
    check(vkCreateDescriptorPool(device, &di, nullptr, &descriptors_), "vkCreateDescriptorPool");
    const VkQueryPoolCreateInfo qi{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO, nullptr, 0,
                                   VK_QUERY_TYPE_TIMESTAMP, kDispatchCapacity * 2, 0};
    check(vkCreateQueryPool(device, &qi, nullptr, &queries_), "vkCreateQueryPool");
  } catch (...) {
    destroy();
    throw;
  }
}

KernelBatch::~KernelBatch() { destroy(); }

void KernelBatch::destroy() {
  const auto device = ctx_.device();
  if (command_pool_) vkDestroyCommandPool(device, command_pool_, nullptr);
  if (queries_) vkDestroyQueryPool(device, queries_, nullptr);
  if (descriptors_) vkDestroyDescriptorPool(device, descriptors_, nullptr);
}

void KernelBatch::add(std::string name, std::string_view shader, PipelineSpec spec,
                      std::array<uint32_t, 3> grid, std::initializer_list<KernelBinding> bindings,
                      uint64_t modeled_bytes) {
  if (recorded_[0] || recorded_[1] || dispatches_.size() == kDispatchCapacity)
    throw std::logic_error("Kernel batch is sealed or full");
  spec.full_subgroups = true;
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
  std::array<VkDescriptorBufferInfo, 12> buffers{};
  std::array<VkWriteDescriptorSet, 12> writes{};
  if (bindings.size() > writes.size()) throw std::invalid_argument("too many kernel bindings");
  // One shader module can retain descriptors for other specialization modes.
  for (uint32_t i = 0; i < buffers.size(); ++i) {
    buffers[i] = {unused_descriptor_.handle(), 0, unused_descriptor_.size()};
    writes[i] = {VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, nullptr, set, i, 0, 1,
                 VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, nullptr, &buffers[i], nullptr};
  }
  Dispatch dispatch{&program.pipeline, set, grid, {}};
  for (const auto& [index, buffer, writes_buffer] : bindings) {
    if (index >= buffers.size() || !buffer.handle() ||
        buffer.size() > ctx_.properties().limits.maxStorageBufferRange)
      throw std::invalid_argument("invalid storage buffer for " + name);
    buffers[index] = {buffer.handle(), 0, buffer.size()};
    dispatch.uses.emplace_back(buffer.handle(), writes_buffer);
  }
  vkUpdateDescriptorSets(ctx_.device(), writes.size(), writes.data(), 0, nullptr);
  dispatches_.push_back(std::move(dispatch));
  measurements_.push_back({std::move(name), program.diagnostic, modeled_bytes});
}

void KernelBatch::record(bool profile_dispatches) {
  if (dispatches_.empty()) throw std::logic_error("empty kernel batch");
  auto command = commands_[profile_dispatches];
  const VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  check(vkBeginCommandBuffer(command, &bi), "vkBeginCommandBuffer");
  const auto query_count = profile_dispatches ? uint32_t(dispatches_.size() * 2) : 2u;
  vkCmdResetQueryPool(command, queries_, 0, query_count);
  VkMemoryBarrier2 barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER_2, nullptr, kCompute, kStorageWrite,
                           kCompute, VK_ACCESS_2_SHADER_STORAGE_READ_BIT | kStorageWrite};
  const VkDependencyInfo dependency{VK_STRUCTURE_TYPE_DEPENDENCY_INFO, nullptr, 0, 1, &barrier};
  std::vector<uint32_t> order(dispatches_.size());
  std::iota(order.begin(), order.end(), 0);
  if (!profile_dispatches) {
    // Group all independent work at each dependency depth. A write waits for
    // earlier readers as well as writers, so changing order preserves the KV ring.
    struct AccessDepth { uint32_t read_after{}, write_after{}; };
    std::unordered_map<VkBuffer, AccessDepth> after;
    std::vector<uint32_t> depths(dispatches_.size());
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
  std::unordered_set<VkBuffer> pending_reads, pending_writes;
  size_t barriers = 0;
  for (uint32_t i = 0; i < order.size(); ++i) {
    const auto& [pipeline, set, grid, uses] = dispatches_[order[i]];
    // A global compute barrier publishes outstanding writes and also orders
    // read-before-write hazards, including GQA reads before KV-ring updates.
    const bool hazard = std::ranges::any_of(uses, [&](const auto& use) {
      const auto [buffer, writes] = use;
      return pending_writes.contains(buffer) || (writes && pending_reads.contains(buffer));
    });
    if (hazard) {
      vkCmdPipelineBarrier2(command, &dependency);
      pending_reads.clear();
      pending_writes.clear();
      ++barriers;
    }
    for (const auto& [buffer, writes] : uses)
      (writes ? pending_writes : pending_reads).insert(buffer);
    vkCmdBindDescriptorSets(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline->layout(),
                            0, 1, &set, 0, nullptr);
    if (profile_dispatches || i == 0)
      vkCmdWriteTimestamp2(command, kCompute, queries_, profile_dispatches ? 2 * i : 0);
    pipeline->dispatch(command, grid[0], grid[1], grid[2]);
    if (profile_dispatches || i + 1 == dispatches_.size())
      vkCmdWriteTimestamp2(command, kCompute, queries_, profile_dispatches ? 2 * i + 1 : 1);
  }
  barrier.dstStageMask = VK_PIPELINE_STAGE_2_HOST_BIT;
  barrier.dstAccessMask = VK_ACCESS_2_HOST_READ_BIT;
  vkCmdPipelineBarrier2(command, &dependency);
  check(vkEndCommandBuffer(command), "vkEndCommandBuffer");
  if (!profile_dispatches) compute_barriers_ = barriers;
  recorded_[profile_dispatches] = true;
}

void KernelBatch::run(bool profile_dispatches) {
  if (!recorded_[profile_dispatches]) record(profile_dispatches);
  ctx_.submit_and_wait(commands_[profile_dispatches]);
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
  if (*last_profiled_)
    for (size_t i = 0; i < ticks.size(); i += 2) {
      result.dispatch_ms.push_back(elapsed(ticks[i], ticks[i + 1]));
      result.dispatch_start_ms.push_back(elapsed(ticks.front(), ticks[i]));
    }
  result.total_ms = elapsed(ticks.front(), ticks.back());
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
