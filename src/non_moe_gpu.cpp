#include "non_moe_gpu.hpp"
#include <cmath>
#include <limits>
#include <stdexcept>
#include <tuple>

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
                                        command_pool_, VK_COMMAND_BUFFER_LEVEL_PRIMARY, 1};
    check(vkAllocateCommandBuffers(device, &ai, &command_), "vkAllocateCommandBuffers");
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
  if (recorded_ || dispatches_.size() == kDispatchCapacity)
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
  for (const auto& [index, buffer] : bindings) {
    if (index >= buffers.size() || !buffer.handle() ||
        buffer.size() > ctx_.properties().limits.maxStorageBufferRange)
      throw std::invalid_argument("invalid storage buffer for " + name);
    buffers[index] = {buffer.handle(), 0, buffer.size()};
  }
  vkUpdateDescriptorSets(ctx_.device(), writes.size(), writes.data(), 0, nullptr);
  dispatches_.push_back({&program.pipeline, set, grid});
  measurements_.push_back({std::move(name), program.diagnostic, modeled_bytes});
}

void KernelBatch::record() {
  if (dispatches_.empty()) throw std::logic_error("empty kernel batch");
  const VkCommandBufferBeginInfo bi{VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
  check(vkBeginCommandBuffer(command_, &bi), "vkBeginCommandBuffer");
  vkCmdResetQueryPool(command_, queries_, 0, dispatches_.size() * 2);
  VkMemoryBarrier2 barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER_2, nullptr, kCompute, kStorageWrite,
                           kCompute, VK_ACCESS_2_SHADER_STORAGE_READ_BIT | kStorageWrite};
  const VkDependencyInfo dependency{VK_STRUCTURE_TYPE_DEPENDENCY_INFO, nullptr, 0, 1, &barrier};
  for (uint32_t i = 0; i < dispatches_.size(); ++i) {
    if (i) vkCmdPipelineBarrier2(command_, &dependency);
    const auto& [pipeline, set, grid] = dispatches_[i];
    vkCmdBindDescriptorSets(command_, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline->layout(),
                            0, 1, &set, 0, nullptr);
    vkCmdWriteTimestamp2(command_, kCompute, queries_, 2 * i);
    pipeline->dispatch(command_, grid[0], grid[1], grid[2]);
    vkCmdWriteTimestamp2(command_, kCompute, queries_, 2 * i + 1);
  }
  barrier.dstStageMask = VK_PIPELINE_STAGE_2_HOST_BIT;
  barrier.dstAccessMask = VK_ACCESS_2_HOST_READ_BIT;
  vkCmdPipelineBarrier2(command_, &dependency);
  check(vkEndCommandBuffer(command_), "vkEndCommandBuffer");
  recorded_ = true;
}

void KernelBatch::run() {
  if (!recorded_) record();
  ctx_.submit_and_wait(command_);
}

KernelBatch::Times KernelBatch::timings() const {
  std::vector<uint64_t> ticks(dispatches_.size() * 2);
  check(vkGetQueryPoolResults(ctx_.device(), queries_, 0, ticks.size(),
                            ticks.size() * sizeof(uint64_t), ticks.data(), sizeof(uint64_t),
                            VK_QUERY_RESULT_64_BIT | VK_QUERY_RESULT_WAIT_BIT), "vkGetQueryPoolResults");
  const uint32_t bits = ctx_.timestamp_valid_bits();
  const uint64_t mask = bits == 64 ? UINT64_MAX : (uint64_t{1} << bits) - 1;
  const double scale = ctx_.properties().limits.timestampPeriod * 1e-6;
  Times result;
  for (size_t i = 0; i < ticks.size(); i += 2)
    result.dispatch_ms.push_back(double((ticks[i + 1] - ticks[i]) & mask) * scale);
  result.total_ms = double((ticks.back() - ticks.front()) & mask) * scale;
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
