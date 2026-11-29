#include "vk_pipeline.hpp"
#include "specialization_ids.hpp"

#include <algorithm>
#include <cctype>
#include <cstddef>
#include <fstream>
#include <iostream>
#include <limits>
#include <optional>
#include <stdexcept>
#include <vector>

namespace zero {
namespace {

struct PhaseInfo {
  uint32_t specialization;
  const char* name;
  const char* module;
  uint32_t register_limit;
};
constexpr std::array kPhases{
    PhaseInfo{MOE_PHASE_ROUTE, "Route", "build/moe_route.spv", 56},
    PhaseInfo{MOE_PHASE_GATE_UP, "GateUpSwiGLU", "build/moe_gate_up.spv", 64},
    PhaseInfo{MOE_PHASE_DOWN, "Down", "build/moe_down.spv", 64},
};

[[noreturn]] void fail(const char* what, VkResult result) {
  throw std::runtime_error(std::string(what) + " (VkResult=" +
                           std::to_string(static_cast<int>(result)) + ")");
}

std::vector<uint32_t> read_spirv(const std::string& path) {
  std::ifstream file(path, std::ios::binary | std::ios::ate);
  if (!file) throw std::runtime_error("cannot open SPIR-V module: " + path);
  const std::streamoff bytes = file.tellg();
  if (bytes <= 0 || bytes % sizeof(uint32_t) != 0)
    throw std::runtime_error("SPIR-V module has an invalid size: " + path);
  std::vector<uint32_t> code(static_cast<size_t>(bytes / sizeof(uint32_t)));
  file.seekg(0);
  file.read(reinterpret_cast<char*>(code.data()), bytes);
  if (!file || code.empty() || code.front() != 0x07230203u)
    throw std::runtime_error("invalid SPIR-V module: " + path);
  return code;
}

void destroy_layouts(VkDevice device, VkPipelineLayout layout, VkDescriptorSetLayout set_layout) {
  if (layout) vkDestroyPipelineLayout(device, layout, nullptr);
  if (set_layout) vkDestroyDescriptorSetLayout(device, set_layout, nullptr);
}

std::optional<uint64_t> statistic_value(const VkPipelineExecutableStatisticKHR& statistic) {
  if (statistic.format == VK_PIPELINE_EXECUTABLE_STATISTIC_FORMAT_UINT64_KHR)
    return statistic.value.u64;
  if (statistic.format == VK_PIPELINE_EXECUTABLE_STATISTIC_FORMAT_INT64_KHR && statistic.value.i64 >= 0)
    return static_cast<uint64_t>(statistic.value.i64);
  return std::nullopt;
}

std::string lowercase_name(const char* name) {
  std::string value(name);
  std::transform(value.begin(), value.end(), value.begin(),
                 [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
  return value;
}

void check_subgroup_size(const VkDeviceContext& ctx) {
  VkPhysicalDeviceSubgroupProperties subgroup{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SUBGROUP_PROPERTIES};
  VkPhysicalDeviceProperties2 properties{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2};
  properties.pNext = &subgroup;
  vkGetPhysicalDeviceProperties2(ctx.physical_device(), &properties);
  if ((subgroup.supportedStages & VK_SHADER_STAGE_COMPUTE_BIT) == 0 ||
      subgroup.subgroupSize < 16 || (subgroup.subgroupSize % 16) != 0)
    throw std::runtime_error("compute subgroup size 16 is unavailable");
}

VkDescriptorSetLayout create_descriptor_layout(VkDevice device, uint32_t count = kDownScale + 1) {
  std::vector<VkDescriptorSetLayoutBinding> bindings(count);
  for (uint32_t i = 0; i < bindings.size(); ++i) {
    bindings[i].binding = i;
    bindings[i].descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
    bindings[i].descriptorCount = 1;
    bindings[i].stageFlags = VK_SHADER_STAGE_COMPUTE_BIT;
  }
  VkDescriptorSetLayoutCreateInfo set_info{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
  set_info.bindingCount = bindings.size();
  set_info.pBindings = bindings.data();
  VkDescriptorSetLayout set_layout{};
  const auto result = vkCreateDescriptorSetLayout(device, &set_info, nullptr, &set_layout);
  if (result != VK_SUCCESS) fail("vkCreateDescriptorSetLayout failed", result);
  return set_layout;
}

VkPipelineLayout create_pipeline_layout(VkDevice device, VkDescriptorSetLayout set_layout) {
  VkPipelineLayoutCreateInfo layout_info{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
  layout_info.setLayoutCount = 1;
  layout_info.pSetLayouts = &set_layout;
  VkPipelineLayout layout{};
  const auto result = vkCreatePipelineLayout(device, &layout_info, nullptr, &layout);
  if (result != VK_SUCCESS) fail("vkCreatePipelineLayout failed", result);
  return layout;
}

VkPipeline create_compute_pipeline(VkDevice device, VkPipelineLayout layout,
                                   const std::string& module, const PipelineSpec& spec,
                                   std::optional<uint32_t> phase = std::nullopt) {
  const auto code = read_spirv(module);
  VkShaderModuleCreateInfo module_info{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
  module_info.codeSize = code.size() * sizeof(uint32_t);
  module_info.pCode = code.data();
  VkShaderModule shader{};
  const auto module_result = vkCreateShaderModule(device, &module_info, nullptr, &shader);
  if (module_result != VK_SUCCESS) fail("vkCreateShaderModule failed", module_result);

  struct SpecializationData {
    PipelineSpec spec;
    uint32_t phase;
  };
  const SpecializationData data{spec, phase.value_or(0)};
  // specialization_ids.hpp defines the SpecIds shared with the GLSL declarations.
  const VkSpecializationMapEntry entries[] = {
      {SPEC_ID_BATCH_M, offsetof(PipelineSpec, batch_m), sizeof(spec.batch_m)},
      {SPEC_ID_HIDDEN_DIM, offsetof(PipelineSpec, hidden), sizeof(spec.hidden)},
      {SPEC_ID_MOE_INTERMEDIATE_DIM, offsetof(PipelineSpec, intermediate), sizeof(spec.intermediate)},
      {SPEC_ID_NUM_EXPERTS, offsetof(PipelineSpec, experts), sizeof(spec.experts)},
      phase ? VkSpecializationMapEntry{SPEC_ID_PHASE, offsetof(SpecializationData, phase), sizeof(data.phase)}
            : VkSpecializationMapEntry{SPEC_ID_WEIGHT_FORMAT, offsetof(PipelineSpec, weight_format), sizeof(spec.weight_format)},
  };
  const VkSpecializationInfo specialization{std::size(entries), entries, sizeof(data), &data};

  VkPipelineShaderStageRequiredSubgroupSizeCreateInfo required{
      VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_REQUIRED_SUBGROUP_SIZE_CREATE_INFO};
  required.requiredSubgroupSize = 16;
  VkPipelineShaderStageCreateInfo stage{VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO};
  stage.pNext = &required;
  if (spec.full_subgroups) stage.flags |= VK_PIPELINE_SHADER_STAGE_CREATE_REQUIRE_FULL_SUBGROUPS_BIT;
  stage.stage = VK_SHADER_STAGE_COMPUTE_BIT;
  stage.module = shader;
  stage.pName = "main";
  stage.pSpecializationInfo = &specialization;
  VkComputePipelineCreateInfo info{VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO};
  info.stage = stage;
  info.layout = layout;
  // Keep compiler statistics attached to the production pipeline when the
  // device exposes VK_KHR_pipeline_executable_properties.
  if (vkGetDeviceProcAddr(device, "vkGetPipelineExecutablePropertiesKHR"))
    info.flags |= VK_PIPELINE_CREATE_CAPTURE_STATISTICS_BIT_KHR;
  VkPipeline pipeline{};
  const auto result = vkCreateComputePipelines(device, VK_NULL_HANDLE, 1, &info, nullptr, &pipeline);
  vkDestroyShaderModule(device, shader, nullptr);
  if (result != VK_SUCCESS) {
    if (pipeline) vkDestroyPipeline(device, pipeline, nullptr);
    fail("vkCreateComputePipelines failed", result);
  }
  return pipeline;
}

PipelineDiagnostics query_diagnostics(VkDevice device, VkPipeline pipeline, bool log_statistics) {
  PipelineDiagnostics result;
  auto properties = reinterpret_cast<PFN_vkGetPipelineExecutablePropertiesKHR>(
      vkGetDeviceProcAddr(device, "vkGetPipelineExecutablePropertiesKHR"));
  auto statistics = reinterpret_cast<PFN_vkGetPipelineExecutableStatisticsKHR>(
      vkGetDeviceProcAddr(device, "vkGetPipelineExecutableStatisticsKHR"));
  if (!properties || !statistics) return result;
  VkPipelineInfoKHR pipeline_info{VK_STRUCTURE_TYPE_PIPELINE_INFO_KHR};
  pipeline_info.pipeline = pipeline;
  uint32_t executable_count = 0;
  if (properties(device, &pipeline_info, &executable_count, nullptr) != VK_SUCCESS || !executable_count)
    return result;
  std::vector<VkPipelineExecutablePropertiesKHR> executables(executable_count,
      {VK_STRUCTURE_TYPE_PIPELINE_EXECUTABLE_PROPERTIES_KHR});
  if (properties(device, &pipeline_info, &executable_count, executables.data()) != VK_SUCCESS || !executable_count)
    return result;
  result.available = true;
  result.register_spill_stats = true;
  result.workgroup_memory_stats = true;
  result.subgroup_size = executables.front().subgroupSize;
  for (uint32_t i = 0; i < executable_count; ++i) {
    if (executables[i].subgroupSize != result.subgroup_size) result.subgroup_size = 0;
    VkPipelineExecutableInfoKHR info{VK_STRUCTURE_TYPE_PIPELINE_EXECUTABLE_INFO_KHR};
    info.pipeline = pipeline;
    info.executableIndex = i;
    uint32_t count = 0;
    if (statistics(device, &info, &count, nullptr) != VK_SUCCESS) {
      result.register_spill_stats = false;
      result.workgroup_memory_stats = false;
      continue;
    }
    std::vector<VkPipelineExecutableStatisticKHR> values(count,
        {VK_STRUCTURE_TYPE_PIPELINE_EXECUTABLE_STATISTIC_KHR});
    if (statistics(device, &info, &count, values.data()) != VK_SUCCESS) {
      result.register_spill_stats = false;
      result.workgroup_memory_stats = false;
      continue;
    }
    bool has_registers = false, has_spills = false, has_fills = false, has_slm = false;
    values.resize(count);
    for (const auto& statistic : values) {
      const auto value = statistic_value(statistic);
      if (log_statistics)
        std::cout << "pipeline_stat name=\"" << statistic.name << "\" value=" << value.value_or(0)
                  << " format=" << statistic.format << '\n';
      if (!value) continue;
      const auto name = lowercase_name(statistic.name);
      const uint32_t narrow = std::min<uint64_t>(*value, std::numeric_limits<uint32_t>::max());
      if (name == "max live registers") {
        result.registers = std::max(result.registers, narrow);
        has_registers = narrow > 0;
      } else if (name == "spill count") {
        result.spills = std::max(result.spills, narrow);
        has_spills = true;
      } else if (name == "fill count") {
        result.fills = std::max(result.fills, narrow);
        has_fills = true;
      } else if (name.find("workgroup memory") != std::string::npos || name.find("slm") != std::string::npos) {
        result.slm_bytes = std::max(result.slm_bytes, narrow);
        has_slm = true;
      } else if (name == "send count") {
        result.send_count = std::max(result.send_count, *value);
      } else if (name == "cycle count") {
        result.cycle_count = std::max(result.cycle_count, *value);
      } else if (name == "instruction count") {
        result.instruction_count = std::max(result.instruction_count, *value);
      }
    }
    result.register_spill_stats &= has_registers && has_spills && has_fills;
    result.workgroup_memory_stats &= has_slm;
  }
  return result;
}

}  // namespace

ComputePipeline::ComputePipeline(VkDeviceContext& ctx, const std::string& module,
                                 const PipelineSpec& spec)
    : ctx_(&ctx) {
  if (spec.batch_m == 0 || spec.hidden == 0 || spec.intermediate == 0 || spec.experts == 0)
    throw std::invalid_argument("pipeline specialization dimensions must be nonzero");
  check_subgroup_size(ctx);
  try {
    descriptor_set_layout_ = create_descriptor_layout(ctx.device(),spec.storage_bindings);
    layout_ = create_pipeline_layout(ctx.device(), descriptor_set_layout_);
    pipeline_ = create_compute_pipeline(ctx.device(), layout_, module, spec);
  } catch (...) {
    destroy_layouts(ctx.device(), layout_, descriptor_set_layout_);
    throw;
  }
}

PipelineDiagnostics ComputePipeline::diagnostics(bool log_statistics) const {
  auto result = pipeline_ ? query_diagnostics(ctx_->device(), pipeline_, log_statistics) : PipelineDiagnostics{};
  if (!result.subgroup_size) result.subgroup_size = subgroup_size_;
  result.register_spill_stats &= result.workgroup_memory_stats;
  return result;
}

ComputePipeline::~ComputePipeline() {
  if (ctx_) {
    if (pipeline_) vkDestroyPipeline(ctx_->device(), pipeline_, nullptr);
    destroy_layouts(ctx_->device(), layout_, descriptor_set_layout_);
  }
}

void ComputePipeline::dispatch(VkCommandBuffer command, uint32_t x, uint32_t y,
                               uint32_t z) const {
  if (!pipeline_ || !command || x == 0 || y == 0 || z == 0)
    throw std::invalid_argument("invalid compute pipeline dispatch");
  vkCmdBindPipeline(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline_);
  vkCmdDispatch(command, x, y, z);
}

void ComputePipeline::dispatch_indirect(VkCommandBuffer command, VkBuffer arguments,
                                        VkDeviceSize offset) const {
  if (!pipeline_ || !command || !arguments || offset % 4)
    throw std::invalid_argument("invalid indirect compute pipeline dispatch");
  vkCmdBindPipeline(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline_);
  vkCmdDispatchIndirect(command, arguments, offset);
}

PhasePipelines::PhasePipelines(VkDeviceContext& ctx, PipelineSpec spec)
    : device_(ctx.device()), spec_(spec) {
  if (!spec.batch_m || (spec.batch_m > 4 && spec.batch_m != 6 && spec.batch_m != 8) ||
      !spec.hidden || spec.hidden % 64 ||
      !spec.intermediate || spec.intermediate % 64 || spec.experts < 8 || spec.experts > 128)
    throw std::invalid_argument("unsupported phase-split NVFP4 shape");
  if (!ctx.synchronization2_supported())
    throw std::runtime_error("phase-split NVFP4 requires Vulkan synchronization2");
  check_subgroup_size(ctx);
  spec.full_subgroups = true;
  try {
    descriptor_set_layout_ = create_descriptor_layout(device_);
    layout_ = create_pipeline_layout(device_, descriptor_set_layout_);
    for (size_t i = 0; i < kPhases.size(); ++i)
      pipelines_[i] = create_compute_pipeline(device_, layout_, kPhases[i].module, spec,
                                              kPhases[i].specialization);
    route_finalize_ = create_compute_pipeline(device_, layout_, "build/moe_route_finalize.spv",
                                              spec, MOE_PHASE_ROUTE);
  } catch (...) {
    destroy_resources();
    throw;
  }
}

PhasePipelines::~PhasePipelines() { destroy_resources(); }

void PhasePipelines::destroy_resources() {
  for (auto pipeline : pipelines_)
    if (pipeline) vkDestroyPipeline(device_, pipeline, nullptr);
  if (route_finalize_) vkDestroyPipeline(device_, route_finalize_, nullptr);
  destroy_layouts(device_, layout_, descriptor_set_layout_);
}

void PhasePipelines::record(VkCommandBuffer command, VkDescriptorSet set, VkQueryPool queries) const {
  if (!command || !set) throw std::invalid_argument("invalid phase-split dispatch");
  if (queries) vkCmdResetQueryPool(command, queries, 0, kTimestampCount);
  vkCmdBindDescriptorSets(command, VK_PIPELINE_BIND_POINT_COMPUTE, layout_, 0, 1, &set, 0, nullptr);

  constexpr auto compute = VK_PIPELINE_STAGE_2_COMPUTE_SHADER_BIT;
  // Publish logits and the route directory in binding 9, then GateUpSwiGLU's
  // FP16 handoff in binding 6. There is no in-dispatch grid synchronization.
  const VkMemoryBarrier2 barrier{VK_STRUCTURE_TYPE_MEMORY_BARRIER_2, nullptr,
                                 compute, VK_ACCESS_2_SHADER_STORAGE_WRITE_BIT,
                                 compute, VK_ACCESS_2_SHADER_STORAGE_READ_BIT};
  VkDependencyInfo dependency{VK_STRUCTURE_TYPE_DEPENDENCY_INFO};
  dependency.memoryBarrierCount = 1;
  dependency.pMemoryBarriers = &barrier;

  const uint32_t capacity = std::min(spec_.experts, spec_.batch_m * 8u);
  const std::array x_counts{uint32_t(MOE_PHASE_ROUTE_EXPERT_GROUPS), spec_.intermediate / MOE_PHASE_ROWS_PER_WORKGROUP,
                           spec_.hidden / MOE_PHASE_ROWS_PER_WORKGROUP};
  for (uint32_t i = 0; i < pipelines_.size(); ++i) {
    if (i > 0) vkCmdPipelineBarrier2(command, &dependency);
    vkCmdBindPipeline(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipelines_[i]);
    if (queries) vkCmdWriteTimestamp2(command, compute, queries, 2 * i);
    vkCmdDispatch(command, x_counts[i], i == 0 ? spec_.batch_m : capacity,
                  i == 2 ? MOE_PHASE_DOWN_K_SPLITS : 1);
    if (i == 0) {
      vkCmdPipelineBarrier2(command, &dependency);
      vkCmdBindPipeline(command, VK_PIPELINE_BIND_POINT_COMPUTE, route_finalize_);
      vkCmdDispatch(command, 1, 1, 1);
    }
    if (queries) vkCmdWriteTimestamp2(command, compute, queries, 2 * i + 1);
  }
}

std::array<PipelineDiagnostics, 3> PhasePipelines::diagnostics() const {
  std::array<PipelineDiagnostics, 3> result;
  for (size_t i = 0; i < result.size(); ++i)
    result[i] = query_diagnostics(device_, pipelines_[i], false);
  const auto finish = query_diagnostics(device_, route_finalize_, false);
  auto& route = result[0];
  route.available &= finish.available;
  route.register_spill_stats &= route.registers > 0 && finish.register_spill_stats &&
                                finish.registers > 0;
  route.workgroup_memory_stats &= finish.workgroup_memory_stats;
  if (route.subgroup_size != finish.subgroup_size) route.subgroup_size = 0;
  route.registers = std::max(route.registers, finish.registers);
  route.spills += finish.spills;
  route.fills += finish.fills;
  route.slm_bytes = std::max(route.slm_bytes, finish.slm_bytes);
  route.send_count += finish.send_count;
  route.cycle_count += finish.cycle_count;
  route.instruction_count += finish.instruction_count;
  return result;
}

void PhasePipelines::require_diagnostics(const std::array<PipelineDiagnostics, 3>& diagnostics) {
  for (size_t i = 0; i < diagnostics.size(); ++i) {
    const auto& actual = diagnostics[i];
    const auto& phase = kPhases[i];
    if (!actual.register_spill_stats || actual.subgroup_size != 16 || !actual.registers ||
        actual.registers > phase.register_limit || actual.spills || actual.fills) {
      throw std::runtime_error(std::string(phase.name) + " requires verified SIMD16, at most " +
          std::to_string(phase.register_limit) + " live registers and zero spills/fills. Compiler reported subgroup=" +
          std::to_string(actual.subgroup_size) + " registers=" + std::to_string(actual.registers) +
          " spills=" + std::to_string(actual.spills) + " fills=" + std::to_string(actual.fills) +
          " register_spill_stats=" + std::to_string(actual.register_spill_stats));
    }
  }
}

}  // namespace zero
