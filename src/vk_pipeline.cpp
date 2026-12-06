#include "vk_pipeline.hpp"
#include "startup_trace.hpp"
#include "specialization_ids.hpp"
#include "spirv_geometry.hpp"

#include <algorithm>
#include <cctype>
#include <cstddef>
#include <fstream>
#include <iostream>
#include <limits>
#include <optional>
#include <utility>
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

std::unexpected<Error> fail(const char* what, VkResult result) {
  return failure(std::string(what) + " (VkResult=" +
                 std::to_string(static_cast<int>(result)) + ")",ErrorCode::vulkan);
}

Result<std::vector<uint32_t>> read_spirv(const std::string& path) {
  StartupScope startup("Read SPIR-V files");
  std::ifstream file(path, std::ios::binary | std::ios::ate);
  if (!file) return failure("cannot open SPIR-V module: " + path,ErrorCode::io);
  const std::streamoff bytes = file.tellg();
  if (bytes < 0) return failure("cannot size SPIR-V module: " + path,ErrorCode::io);
  constexpr std::streamoff word_bytes = sizeof(uint32_t);
  if (bytes < 5*word_bytes || bytes % word_bytes != 0)
    return failure("SPIR-V module has an invalid size: " + path,ErrorCode::validation);
  if (static_cast<uint64_t>(bytes)>std::numeric_limits<size_t>::max() ||
      bytes>std::numeric_limits<std::streamsize>::max())
    return failure("SPIR-V module exceeds addressable size: " + path,ErrorCode::io);
  std::vector<uint32_t> code(static_cast<size_t>(bytes / word_bytes));
  file.seekg(0);
  file.read(reinterpret_cast<char*>(code.data()), bytes);
  if (!file) return failure("cannot read SPIR-V module: " + path,ErrorCode::io);
  if (code.front() != 0x07230203u)
    return failure("invalid SPIR-V module: " + path,ErrorCode::validation);
  startup.add({.source_bytes=uint64_t(bytes),.files=1});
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

Status check_subgroup_size(const VkDeviceContext& ctx, bool full_subgroups, uint32_t requested=kLegacySubgroupSize) {
  if (!ctx.device() || !ctx.physical_device()) return failure("pipeline requires an initialized device");
  return require_kernel_subgroup(ctx.subgroup_support(),requested,full_subgroups);
}

Result<VkDescriptorSetLayout> create_descriptor_layout(VkDevice device, uint32_t count = kDownScale + 1) {
  std::vector<VkDescriptorSetLayoutBinding> bindings(count);
  for (uint32_t i = 0; i < bindings.size(); ++i) {
    bindings[i].binding = i;
    bindings[i].descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
    bindings[i].descriptorCount = 1;
    bindings[i].stageFlags = VK_SHADER_STAGE_COMPUTE_BIT;
  }
  VkDescriptorSetLayoutCreateInfo set_info{VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
  set_info.bindingCount = count;
  set_info.pBindings = bindings.data();
  VkDescriptorSetLayout set_layout{};
  const auto result = vkCreateDescriptorSetLayout(device, &set_info, nullptr, &set_layout);
  if (result != VK_SUCCESS) return fail("vkCreateDescriptorSetLayout failed", result);
  return set_layout;
}

Result<VkPipelineLayout> create_pipeline_layout(VkDevice device, VkDescriptorSetLayout set_layout) {
  VkPipelineLayoutCreateInfo layout_info{VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
  layout_info.setLayoutCount = 1;
  layout_info.pSetLayouts = &set_layout;
  VkPipelineLayout layout{};
  const auto result = vkCreatePipelineLayout(device, &layout_info, nullptr, &layout);
  if (result != VK_SUCCESS) return fail("vkCreatePipelineLayout failed", result);
  return layout;
}

Result<VkPipeline> create_compute_pipeline(VkDevice device, VkPipelineLayout layout,
                                   const std::vector<uint32_t>& code, const PipelineSpec& spec,
                                   std::optional<uint32_t> phase = std::nullopt,
                                   uint32_t requested = kLegacySubgroupSize,
                                   uint32_t local_size_x = 128u) {
  StartupScope startup("Driver shader/pipeline creation");
  VkShaderModuleCreateInfo module_info{VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
  module_info.codeSize = code.size() * sizeof(uint32_t);
  module_info.pCode = code.data();
  VkShaderModule shader{};
  const auto module_result = vkCreateShaderModule(device, &module_info, nullptr, &shader);
  if (module_result != VK_SUCCESS) return fail("vkCreateShaderModule failed", module_result);

  const std::array<uint32_t,6> data{spec.batch_m,spec.hidden,spec.intermediate,spec.experts,
      phase.value_or(spec.weight_format),local_size_x};
  // specialization_ids.hpp defines the SpecIds shared with the GLSL declarations.
  const VkSpecializationMapEntry entries[] = {
      {SPEC_ID_BATCH_M, 0, sizeof(uint32_t)},
      {SPEC_ID_HIDDEN_DIM, 4, sizeof(uint32_t)},
      {SPEC_ID_MOE_INTERMEDIATE_DIM, 8, sizeof(uint32_t)},
      {SPEC_ID_NUM_EXPERTS, 12, sizeof(uint32_t)},
      {static_cast<uint32_t>(phase ? SPEC_ID_PHASE : SPEC_ID_WEIGHT_FORMAT), 16, sizeof(uint32_t)},
      {SPEC_ID_LOCAL_SIZE_X, 20, sizeof(uint32_t)},
  };
  const VkSpecializationInfo specialization{std::size(entries), entries, sizeof(data), &data};

  VkPipelineShaderStageRequiredSubgroupSizeCreateInfo required{
      VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_REQUIRED_SUBGROUP_SIZE_CREATE_INFO};
  required.requiredSubgroupSize = requested;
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
    return fail("vkCreateComputePipelines failed", result);
  }
  return pipeline;
}

template<class T, class Query>
Result<std::vector<T>> enumerate_diagnostics(Query query, VkStructureType type, const char* operation) {
  for (uint32_t attempt=0; attempt<4; ++attempt) {
    uint32_t count=0;
    auto status=query(&count,nullptr);
    if (status!=VK_SUCCESS && status!=VK_INCOMPLETE) return fail(operation,status);
    if (!count) return std::vector<T>{};
    std::vector<T> values(count,T{type});
    status=query(&count,values.data());
    if (status!=VK_SUCCESS && status!=VK_INCOMPLETE) return fail(operation,status);
    if (count>values.size()) return failure(std::string(operation)+" returned an invalid count",ErrorCode::vulkan);
    if (status==VK_SUCCESS) { values.resize(count); return values; }
  }
  return fail(operation,VK_INCOMPLETE);
}

Result<PipelineDiagnostics> query_diagnostics(VkDevice device, VkPipeline pipeline, bool log_statistics,
                                               uint32_t requested=kLegacySubgroupSize) {
  PipelineDiagnostics result;
  auto properties = reinterpret_cast<PFN_vkGetPipelineExecutablePropertiesKHR>(
      vkGetDeviceProcAddr(device, "vkGetPipelineExecutablePropertiesKHR"));
  auto statistics = reinterpret_cast<PFN_vkGetPipelineExecutableStatisticsKHR>(
      vkGetDeviceProcAddr(device, "vkGetPipelineExecutableStatisticsKHR"));
  if (!properties || !statistics) return result;
  VkPipelineInfoKHR pipeline_info{VK_STRUCTURE_TYPE_PIPELINE_INFO_KHR};
  pipeline_info.pipeline = pipeline;
  ZERO_ASSIGN(executables,enumerate_diagnostics<VkPipelineExecutablePropertiesKHR>(
      [&](uint32_t* count, VkPipelineExecutablePropertiesKHR* values) {
        return properties(device,&pipeline_info,count,values);
      },VK_STRUCTURE_TYPE_PIPELINE_EXECUTABLE_PROPERTIES_KHR,"vkGetPipelineExecutablePropertiesKHR"));
  if (executables.empty()) return result;
  ZERO_CHECK(require_subgroup_executables(executables,requested));
  result.available = true;
  result.register_spill_stats = true;
  result.workgroup_memory_stats = true;
  result.live_register_stats = result.spill_stats = result.fill_stats = true;
  result.subgroup_size = executables.front().subgroupSize;
  for (uint32_t i = 0; i < executables.size(); ++i) {
    VkPipelineExecutableInfoKHR info{VK_STRUCTURE_TYPE_PIPELINE_EXECUTABLE_INFO_KHR};
    info.pipeline = pipeline;
    info.executableIndex = i;
    ZERO_ASSIGN(values,enumerate_diagnostics<VkPipelineExecutableStatisticKHR>(
        [&](uint32_t* count, VkPipelineExecutableStatisticKHR* data) {
          return statistics(device,&info,count,data);
        },VK_STRUCTURE_TYPE_PIPELINE_EXECUTABLE_STATISTIC_KHR,"vkGetPipelineExecutableStatisticsKHR"));
    bool has_registers = false, has_spills = false, has_fills = false, has_slm = false;
    for (const auto& statistic : values) {
      const auto value = statistic_value(statistic);
      if (log_statistics)
        std::cout << "pipeline_stat name=\"" << statistic.name << "\" value=" << value.value_or(0)
                  << " format=" << statistic.format << '\n';
      if (!value) continue;
      const auto name = lowercase_name(statistic.name);
      const auto narrow = static_cast<uint32_t>(std::min<uint64_t>(*value, std::numeric_limits<uint32_t>::max()));
      if (name == "max live registers") {
        result.registers = std::max(result.registers, narrow);
        has_registers = narrow > 0;
      // Mesa exposes both the older "... count" names and newer plural names.
      } else if (name == "spill count" || name == "spills") {
        result.spills = std::max(result.spills, narrow);
        has_spills = true;
      } else if (name == "fill count" || name == "fills") {
        result.fills = std::max(result.fills, narrow);
        has_fills = true;
      } else if (name.find("workgroup memory") != std::string::npos || name.find("slm") != std::string::npos) {
        result.slm_bytes = std::max(result.slm_bytes, narrow);
        has_slm = true;
      } else if (name == "send count" || name == "sends") {
        result.send_count = std::max(result.send_count, *value);
      } else if (name == "cycle count" || name == "cycles") {
        result.cycle_count = std::max(result.cycle_count, *value);
      } else if (name == "instruction count" || name == "instructions") {
        result.instruction_count = std::max(result.instruction_count, *value);
      }
    }
    result.register_spill_stats &= has_registers && has_spills && has_fills;
    result.live_register_stats &= has_registers;
    result.spill_stats &= has_spills;
    result.fill_stats &= has_fills;
    result.workgroup_memory_stats &= has_slm;
  }
  return result;
}

}  // namespace

Result<ComputePipeline> ComputePipeline::create(VkDeviceContext& ctx, const std::string& module,
                                               const PipelineSpec& spec) {
  StartupScope startup("Create pipeline "+module);
  if (!spec.batch_m || !spec.hidden || !spec.intermediate || !spec.experts || !spec.storage_bindings)
    return failure("pipeline specialization dimensions and binding count must be nonzero");
  ZERO_ASSIGN(code,read_spirv(module));
  StartupScope reflection("Reflect SPIR-V geometry, hash and layouts");
  const auto requested=kernel_subgroup_size(module,spec.weight_format);
  ZERO_CHECK(check_subgroup_size(ctx,spec.full_subgroups,requested));
  const auto& limits=ctx.properties().limits;
  if (spec.storage_bindings>limits.maxPerStageDescriptorStorageBuffers ||
      spec.storage_bindings>limits.maxDescriptorSetStorageBuffers)
    return failure("pipeline storage bindings exceed device limits",ErrorCode::unsupported);
  ComputePipeline owner;
  // specialization_ids.hpp is the common host/shader ABI, also used to resolve LocalSizeId.
  // SIMD8 prefill keeps eight output-row subgroups and reuses each Q8
  // panel across token accumulators in registers.
  const bool narrow_attention = module.ends_with("fused_attention_proj.spv") &&
      (spec.weight_format&INKLING_ATTENTION_SIMD8);
  const uint32_t m1_wg=(spec.weight_format>>INKLING_MOE_M1_WG_SHIFT)&INKLING_MOE_M1_WG_MASK;
  const bool m1_xmx=module.ends_with("q8_int8_batch.spv") || module.ends_with("q8_int8_head.spv") || module.ends_with("inkling_moe_m1_xmx.spv") ||
      module.ends_with("inkling_moe_m1_xmx_global.spv");
  // qwen35_attn with four tokens per workgroup (FLAGS) runs 256 invocations, one channel each.
  const bool wide_qwen_attention = module.ends_with("qwen35_attn.spv") && spec.weight_format==4;
  const uint32_t local_size_x = m1_xmx ? INKLING_MOE_M1_WG_SIZE(m1_wg)
      : wide_qwen_attention ? 256u
      : narrow_attention ? INKLING_ATTENTION_PREFILL_WORKGROUP : 128u;
  if (m1_xmx && (local_size_x>limits.maxComputeWorkGroupSize[0] ||
      local_size_x>limits.maxComputeWorkGroupInvocations || local_size_x%requested ||
      local_size_x/requested>ctx.subgroup_support().max_workgroup_subgroups))
    return failure("M1 XMX workgroup exceeds device limits",ErrorCode::unsupported);
  const std::array<std::pair<uint32_t,uint32_t>,6> geometry_spec{std::pair{SPEC_ID_BATCH_M,spec.batch_m},
      std::pair{SPEC_ID_HIDDEN_DIM,spec.hidden},std::pair{SPEC_ID_MOE_INTERMEDIATE_DIM,spec.intermediate},
      std::pair{SPEC_ID_NUM_EXPERTS,spec.experts},std::pair{SPEC_ID_WEIGHT_FORMAT,spec.weight_format},
      std::pair{SPEC_ID_LOCAL_SIZE_X,local_size_x}};
  ZERO_ASSIGN(workgroup,spirv_workgroup_size(code,geometry_spec));
  if (workgroup) owner.workgroup_size_ = *workgroup;
  owner.shader_hash_ = 14695981039346656037ull;
  for (auto word : code) for (unsigned i = 0; i < 4; ++i) {
    owner.shader_hash_ ^= (word >> (8*i)) & 255; owner.shader_hash_ *= 1099511628211ull;
  }
  owner.device_=ctx.device();
  std::copy_n(limits.maxComputeWorkGroupCount,3,owner.max_groups_.begin());
  ZERO_ASSIGN(set_layout,create_descriptor_layout(owner.device_,spec.storage_bindings));
  owner.descriptor_set_layout_=set_layout;
  ZERO_ASSIGN(layout,create_pipeline_layout(owner.device_,set_layout));
  owner.layout_=layout;
  reflection.finish();
  ZERO_ASSIGN(pipeline,create_compute_pipeline(owner.device_,layout,code,spec,{},requested,local_size_x));
  owner.pipeline_=pipeline;
  startup.add({.pipelines=1});
  owner.subgroup_size_=requested;
  // Validate reported executable widths before any caller can dispatch. An
  // unavailable query remains explicitly unavailable to the resource gates.
  ZERO_CHECK(owner.diagnostics(false));
  return owner;
}

Result<PipelineDiagnostics> ComputePipeline::diagnostics(bool log_statistics) const {
  StartupScope startup("Query pipeline executable diagnostics");
  if (!device_ || !pipeline_) return failure("diagnostics require an initialized pipeline");
  ZERO_ASSIGN(result,query_diagnostics(device_,pipeline_,log_statistics,subgroup_size_));
  if (!result.available) result.subgroup_size = subgroup_size_;
  result.register_spill_stats &= result.workgroup_memory_stats;
  return result;
}

ComputePipeline::~ComputePipeline() {
  if (device_) {
    if (pipeline_) vkDestroyPipeline(device_, pipeline_, nullptr);
    destroy_layouts(device_, layout_, descriptor_set_layout_);
  }
}

void ComputePipeline::swap(ComputePipeline& other) noexcept {
  using std::swap;
  swap(device_,other.device_); swap(pipeline_,other.pipeline_); swap(layout_,other.layout_);
  swap(descriptor_set_layout_,other.descriptor_set_layout_); swap(subgroup_size_,other.subgroup_size_);
  swap(max_groups_,other.max_groups_);
  swap(workgroup_size_,other.workgroup_size_); swap(shader_hash_,other.shader_hash_);
}
ComputePipeline::ComputePipeline(ComputePipeline&& other) noexcept { swap(other); }
ComputePipeline& ComputePipeline::operator=(ComputePipeline&& other) noexcept {
  if (this!=&other) { ComputePipeline previous(std::move(*this)); swap(other); }
  return *this;
}

Status ComputePipeline::dispatch(VkCommandBuffer command, uint32_t x, uint32_t y,
                               uint32_t z) const {
  if (!pipeline_ || !command || !x || !y || !z ||
      x>max_groups_[0] || y>max_groups_[1] || z>max_groups_[2])
    return failure("invalid compute pipeline dispatch or group count exceeds device limits");
  vkCmdBindPipeline(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline_);
  vkCmdDispatch(command, x, y, z);
  return {};
}

Status ComputePipeline::dispatch_indirect(VkCommandBuffer command, VkBuffer arguments,
                                        VkDeviceSize offset) const {
  if (!pipeline_ || !command || !arguments || offset % 4)
    return failure("invalid indirect compute pipeline dispatch");
  vkCmdBindPipeline(command, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline_);
  vkCmdDispatchIndirect(command, arguments, offset);
  return {};
}

Result<PhasePipelines> PhasePipelines::create(VkDeviceContext& ctx, PipelineSpec spec) {
  if (!spec.batch_m || (spec.batch_m > 4 && spec.batch_m != 6 && spec.batch_m != 8) ||
      !spec.hidden || spec.hidden % 64 ||
      !spec.intermediate || spec.intermediate % 64 || spec.experts < 8 || spec.experts > 128)
    return failure("unsupported phase-split NVFP4 shape");
  ZERO_CHECK(check_subgroup_size(ctx,true,8));
  if (!ctx.synchronization2_supported())
    return failure("phase-split NVFP4 requires Vulkan synchronization2",ErrorCode::unsupported);
  const auto& limits=ctx.properties().limits;
  if (MOE_PHASE_ROUTE_EXPERT_GROUPS>limits.maxComputeWorkGroupCount[0] ||
      spec.intermediate/MOE_PHASE_ROWS_PER_WORKGROUP>limits.maxComputeWorkGroupCount[0] ||
      spec.hidden/MOE_PHASE_ROWS_PER_WORKGROUP>limits.maxComputeWorkGroupCount[0] ||
      std::min(spec.experts,spec.batch_m*8u)>limits.maxComputeWorkGroupCount[1] ||
      MOE_PHASE_DOWN_K_SPLITS>limits.maxComputeWorkGroupCount[2])
    return failure("phase-split dispatch exceeds device limits",ErrorCode::unsupported);
  PhasePipelines owner;
  owner.device_=ctx.device();
  spec.full_subgroups = true;
  owner.spec_=spec;
  ZERO_ASSIGN(set_layout,create_descriptor_layout(owner.device_));
  owner.descriptor_set_layout_=set_layout;
  ZERO_ASSIGN(layout,create_pipeline_layout(owner.device_,set_layout));
  owner.layout_=layout;
  for (size_t i = 0; i < kPhases.size(); ++i) {
    ZERO_ASSIGN(code,read_spirv(kPhases[i].module));
    ZERO_ASSIGN(pipeline,create_compute_pipeline(owner.device_,layout,code,spec,kPhases[i].specialization,8));
    owner.pipelines_[i]=pipeline;
  }
  ZERO_ASSIGN(code,read_spirv("build/moe_route_finalize.spv"));
  ZERO_ASSIGN(finalize,create_compute_pipeline(owner.device_,layout,code,spec,MOE_PHASE_ROUTE,8));
  owner.route_finalize_=finalize;
  return owner;
}

PhasePipelines::~PhasePipelines() { destroy_resources(); }

void PhasePipelines::destroy_resources() {
  if (!device_) return;
  for (auto pipeline : pipelines_)
    if (pipeline) vkDestroyPipeline(device_, pipeline, nullptr);
  if (route_finalize_) vkDestroyPipeline(device_, route_finalize_, nullptr);
  destroy_layouts(device_, layout_, descriptor_set_layout_);
  pipelines_={}; route_finalize_={}; layout_={}; descriptor_set_layout_={};
}

void PhasePipelines::swap(PhasePipelines& other) noexcept {
  using std::swap;
  swap(device_,other.device_); swap(spec_,other.spec_); swap(descriptor_set_layout_,other.descriptor_set_layout_);
  swap(layout_,other.layout_); swap(pipelines_,other.pipelines_); swap(route_finalize_,other.route_finalize_);
}
PhasePipelines::PhasePipelines(PhasePipelines&& other) noexcept { swap(other); }
PhasePipelines& PhasePipelines::operator=(PhasePipelines&& other) noexcept {
  if (this!=&other) { PhasePipelines previous(std::move(*this)); swap(other); }
  return *this;
}

Status PhasePipelines::record(VkCommandBuffer command, VkDescriptorSet set, VkQueryPool queries) const {
  if (!device_ || !layout_ || !route_finalize_ || !command || !set ||
      std::any_of(pipelines_.begin(),pipelines_.end(),[](VkPipeline pipeline) { return !pipeline; }))
    return failure("invalid phase-split dispatch");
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
  return {};
}

Result<std::array<PipelineDiagnostics, 3>> PhasePipelines::diagnostics() const {
  if (!device_ || !route_finalize_ ||
      std::any_of(pipelines_.begin(),pipelines_.end(),[](VkPipeline pipeline) { return !pipeline; }))
    return failure("diagnostics require initialized phase pipelines");
  std::array<PipelineDiagnostics, 3> result{};
  for (size_t i = 0; i < result.size(); ++i) {
    ZERO_ASSIGN(phase,query_diagnostics(device_,pipelines_[i],false,8));
    result[i]=phase;
  }
  ZERO_ASSIGN(finish,query_diagnostics(device_,route_finalize_,false,8));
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

Status PhasePipelines::require_diagnostics(const std::array<PipelineDiagnostics, 3>& diagnostics) {
  for (size_t i = 0; i < diagnostics.size(); ++i) {
    const auto& actual = diagnostics[i];
    const auto& phase = kPhases[i];
    if (!actual.register_spill_stats || actual.subgroup_size != 8 || !actual.registers ||
        actual.registers > phase.register_limit || actual.spills || actual.fills) {
      return failure(std::string(phase.name) + " requires verified SIMD8, at most " +
          std::to_string(phase.register_limit) + " live registers and zero spills/fills. Compiler reported subgroup=" +
          std::to_string(actual.subgroup_size) + " registers=" + std::to_string(actual.registers) +
          " spills=" + std::to_string(actual.spills) + " fills=" + std::to_string(actual.fills) +
          " register_spill_stats=" + std::to_string(actual.register_spill_stats),ErrorCode::validation);
    }
  }
  return {};
}

}  // namespace zero
