#include "vk_pipeline.hpp"
#include "specialization_ids.hpp"

#include <cstddef>
#include <fstream>
#include <stdexcept>
#include <string>
#include <vector>
#include <algorithm>
#include <cctype>
#include <iostream>

namespace zero {
namespace {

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

void destroy(VkDevice device, VkPipeline& pipeline, VkPipelineLayout& layout) {
  if (pipeline) vkDestroyPipeline(device, pipeline, nullptr);
  if (layout) vkDestroyPipelineLayout(device, layout, nullptr);
  pipeline = VK_NULL_HANDLE;
  layout = VK_NULL_HANDLE;
}

uint32_t statistic_value(const VkPipelineExecutableStatisticKHR& statistic) {
  if (statistic.format == VK_PIPELINE_EXECUTABLE_STATISTIC_FORMAT_UINT64_KHR)
    return static_cast<uint32_t>(statistic.value.u64);
  if (statistic.format == VK_PIPELINE_EXECUTABLE_STATISTIC_FORMAT_INT64_KHR)
    return statistic.value.i64 > 0 ? static_cast<uint32_t>(statistic.value.i64) : 0;
  return 0;
}

bool has_word(const char* name, const char* word) {
  std::string value(name);
  std::transform(value.begin(), value.end(), value.begin(),
                 [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
  return value.find(word) != std::string::npos;
}

}  // namespace

ComputePipeline::ComputePipeline(VkDeviceContext& ctx, const std::string& module,
                                 const PipelineSpec& spec)
    : ctx_(&ctx) {
  if (spec.batch_m == 0 || spec.hidden == 0 || spec.intermediate == 0 ||
      spec.experts == 0)
    throw std::invalid_argument("pipeline specialization dimensions must be nonzero");

  VkPhysicalDeviceSubgroupProperties subgroup{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SUBGROUP_PROPERTIES};
  VkPhysicalDeviceProperties2 properties{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2};
  properties.pNext = &subgroup;
  vkGetPhysicalDeviceProperties2(ctx.physical_device(), &properties);
  if ((subgroup.supportedStages & VK_SHADER_STAGE_COMPUTE_BIT) == 0 ||
      subgroup.subgroupSize < 16 || (subgroup.subgroupSize % 16) != 0)
    throw std::runtime_error("compute subgroup size 16 is unavailable");

  const auto code = read_spirv(module);
  VkShaderModuleCreateInfo module_info{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
  module_info.codeSize = code.size() * sizeof(uint32_t);
  module_info.pCode = code.data();
  VkShaderModule shader = VK_NULL_HANDLE;
  VkResult result = vkCreateShaderModule(ctx.device(), &module_info, nullptr, &shader);
  if (result != VK_SUCCESS) fail("vkCreateShaderModule failed", result);

  VkDescriptorSetLayoutBinding bindings[12]{};
  for (uint32_t i = 0; i < 12; ++i) {
    bindings[i].binding = i;
    bindings[i].descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
    bindings[i].descriptorCount = 1;
    bindings[i].stageFlags = VK_SHADER_STAGE_COMPUTE_BIT;
  }
  VkDescriptorSetLayoutCreateInfo set_info{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
  set_info.bindingCount = 12;
  set_info.pBindings = bindings;
  result = vkCreateDescriptorSetLayout(ctx.device(), &set_info, nullptr, &descriptor_set_layout_);
  if (result != VK_SUCCESS) {
    vkDestroyShaderModule(ctx.device(), shader, nullptr);
    fail("vkCreateDescriptorSetLayout failed", result);
  }
  VkPipelineLayoutCreateInfo layout_info{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
  layout_info.setLayoutCount = 1;
  layout_info.pSetLayouts = &descriptor_set_layout_;
  result = vkCreatePipelineLayout(ctx.device(), &layout_info, nullptr, &layout_);
  if (result != VK_SUCCESS) {
    vkDestroyDescriptorSetLayout(ctx.device(), descriptor_set_layout_, nullptr);
    vkDestroyShaderModule(ctx.device(), shader, nullptr);
    fail("vkCreatePipelineLayout failed", result);
  }

  VkSpecializationMapEntry entries[] = {
      {SPEC_ID_BATCH_M, offsetof(PipelineSpec, batch_m), sizeof(spec.batch_m)},
      {SPEC_ID_HIDDEN_DIM, offsetof(PipelineSpec, hidden), sizeof(spec.hidden)},
      {SPEC_ID_MOE_INTERMEDIATE_DIM, offsetof(PipelineSpec, intermediate), sizeof(spec.intermediate)},
      {SPEC_ID_NUM_EXPERTS, offsetof(PipelineSpec, experts), sizeof(spec.experts)},
      {SPEC_ID_WEIGHT_FORMAT, offsetof(PipelineSpec, weight_format), sizeof(spec.weight_format)},
  };
  VkSpecializationInfo specialization{};
  specialization.mapEntryCount = 5;
  specialization.pMapEntries = entries;
  specialization.dataSize = sizeof(spec);
  specialization.pData = &spec;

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
  info.layout = layout_;
  // Keep compiler statistics attached to the production pipeline when the
  // device exposes VK_KHR_pipeline_executable_properties.
  if (vkGetDeviceProcAddr(ctx.device(), "vkGetPipelineExecutablePropertiesKHR"))
    info.flags |= VK_PIPELINE_CREATE_CAPTURE_STATISTICS_BIT_KHR;
  result = vkCreateComputePipelines(ctx.device(), VK_NULL_HANDLE, 1, &info, nullptr, &pipeline_);
  vkDestroyShaderModule(ctx.device(), shader, nullptr);
  if (result != VK_SUCCESS) {
    destroy(ctx.device(), pipeline_, layout_);
    vkDestroyDescriptorSetLayout(ctx.device(), descriptor_set_layout_, nullptr);
    descriptor_set_layout_ = VK_NULL_HANDLE;
    fail("vkCreateComputePipelines failed", result);
  }
}

PipelineDiagnostics ComputePipeline::diagnostics() const {
  PipelineDiagnostics result;
  result.subgroup_size = subgroup_size_;
  if (!ctx_ || !pipeline_) return result;
  auto properties = reinterpret_cast<PFN_vkGetPipelineExecutablePropertiesKHR>(
      vkGetDeviceProcAddr(ctx_->device(), "vkGetPipelineExecutablePropertiesKHR"));
  auto statistics = reinterpret_cast<PFN_vkGetPipelineExecutableStatisticsKHR>(
      vkGetDeviceProcAddr(ctx_->device(), "vkGetPipelineExecutableStatisticsKHR"));
  if (!properties || !statistics) return result;
  VkPipelineInfoKHR pipeline_info{VK_STRUCTURE_TYPE_PIPELINE_INFO_KHR};
  pipeline_info.pipeline = pipeline_;
  uint32_t executable_count = 0;
  if (properties(ctx_->device(), &pipeline_info, &executable_count, nullptr) != VK_SUCCESS || !executable_count)
    return result;
  std::vector<VkPipelineExecutablePropertiesKHR> executables(executable_count,
      {VK_STRUCTURE_TYPE_PIPELINE_EXECUTABLE_PROPERTIES_KHR});
  if (properties(ctx_->device(), &pipeline_info, &executable_count, executables.data()) != VK_SUCCESS)
    return result;
  result.available = true;
  result.register_spill_stats = true;
  for (uint32_t i = 0; i < executable_count; ++i) {
    result.subgroup_size = executables[i].subgroupSize ? executables[i].subgroupSize : result.subgroup_size;
    VkPipelineExecutableInfoKHR info{VK_STRUCTURE_TYPE_PIPELINE_EXECUTABLE_INFO_KHR};
    info.pipeline = pipeline_; info.executableIndex = i;
    uint32_t count = 0;
    if (statistics(ctx_->device(), &info, &count, nullptr) != VK_SUCCESS) {
      result.register_spill_stats = false;
      continue;
    }
    std::vector<VkPipelineExecutableStatisticKHR> values(count,
        {VK_STRUCTURE_TYPE_PIPELINE_EXECUTABLE_STATISTIC_KHR});
    if (statistics(ctx_->device(), &info, &count, values.data()) != VK_SUCCESS) {
      result.register_spill_stats = false;
      continue;
    }
    bool has_registers = false, has_spills = false, has_fills = false, has_slm = false;
    for (const auto& statistic : values) {
      const uint32_t value = statistic_value(statistic);
      std::cout << "pipeline_stat name=\"" << statistic.name << "\" value=" << value << " format=" << statistic.format << '\n';
      if (has_word(statistic.name, "max live registers")) {
        result.registers = std::max(result.registers, value);
        has_registers = value > 0;
      } else if (has_word(statistic.name, "spill count")) {
        result.spills = std::max(result.spills, value);
        has_spills = true;
      } else if (has_word(statistic.name, "fill count")) {
        result.fills = std::max(result.fills, value);
        has_fills = true;
      } else if (has_word(statistic.name, "workgroup memory") || has_word(statistic.name, "slm")) {
        result.slm_bytes = std::max(result.slm_bytes, value);
        has_slm = true;
      }
    }
    result.register_spill_stats &= has_registers && has_spills && has_fills && has_slm;
  }
  return result;
}

ComputePipeline::~ComputePipeline() {
  if (ctx_) {
    destroy(ctx_->device(), pipeline_, layout_);
    if (descriptor_set_layout_) vkDestroyDescriptorSetLayout(ctx_->device(), descriptor_set_layout_, nullptr);
  }
}

void ComputePipeline::dispatch(VkCommandBuffer command, uint32_t x, uint32_t y,
                               uint32_t z) const {
  if (!pipeline_ || !command || x == 0 || y == 0 || z == 0)
    throw std::invalid_argument("invalid compute pipeline dispatch");
  vkCmdBindPipeline(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline_);
  vkCmdDispatch(command, x, y, z);
}

}  // namespace zero
