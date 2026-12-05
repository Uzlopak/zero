#include "vk_device.hpp"
#include "startup_trace.hpp"
#include "gpu_submission_diagnostics.hpp"
#include "vk_validation.hpp"
#include <algorithm>
#include <chrono>
#include <cstdlib>
#include <iostream>
#include <string>

namespace zero {
namespace {
Status check(VkResult r, const char* what) {
  if (r != VK_SUCCESS) return failure(std::string(what) + " failed: " + std::to_string(r),ErrorCode::vulkan,int32_t(r));
  return {};
}

const char* component_name(VkComponentTypeKHR type) {
  switch (type) {
    case VK_COMPONENT_TYPE_FLOAT16_KHR: return "f16";
    case VK_COMPONENT_TYPE_FLOAT32_KHR: return "f32";
    case VK_COMPONENT_TYPE_FLOAT64_KHR: return "f64";
    case VK_COMPONENT_TYPE_SINT8_KHR: return "i8";
    case VK_COMPONENT_TYPE_SINT16_KHR: return "i16";
    case VK_COMPONENT_TYPE_SINT32_KHR: return "i32";
    case VK_COMPONENT_TYPE_SINT64_KHR: return "i64";
    case VK_COMPONENT_TYPE_UINT8_KHR: return "u8";
    case VK_COMPONENT_TYPE_UINT16_KHR: return "u16";
    case VK_COMPONENT_TYPE_UINT32_KHR: return "u32";
    case VK_COMPONENT_TYPE_UINT64_KHR: return "u64";
    case VK_COMPONENT_TYPE_BFLOAT16_KHR: return "bf16";
    case VK_COMPONENT_TYPE_FLOAT8_E4M3_EXT: return "f8e4m3";
    case VK_COMPONENT_TYPE_FLOAT8_E5M2_EXT: return "f8e5m2";
    default: return "unknown";
  }
}

const char* scope_name(VkScopeKHR scope) {
  switch (scope) {
    case VK_SCOPE_DEVICE_KHR: return "device";
    case VK_SCOPE_WORKGROUP_KHR: return "workgroup";
    case VK_SCOPE_SUBGROUP_KHR: return "subgroup";
    case VK_SCOPE_QUEUE_FAMILY_KHR: return "queue_family";
    default: return "unknown";
  }
}

Result<bool> report_cooperative_matrix(VkInstance instance, VkPhysicalDevice physical,
                               bool extension_available, bool feature_supported,
                               bool& signed_int8_shape, bool& bfloat16_shape, bool report) {
  if (report) std::cout << "cooperative_matrix extension="
            << (extension_available ? "available" : "unavailable") << '\n';
  if (report) std::cout << "cooperative_matrix feature="
            << (feature_supported ? "supported" : "unavailable") << '\n';
  if (!extension_available || !feature_supported) return false;
  VkPhysicalDeviceCooperativeMatrixPropertiesKHR supported_stages{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_COOPERATIVE_MATRIX_PROPERTIES_KHR};
  VkPhysicalDeviceProperties2 device_properties{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2};
  device_properties.pNext = &supported_stages;
  vkGetPhysicalDeviceProperties2(physical, &device_properties);
  auto query = reinterpret_cast<PFN_vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR>(
      vkGetInstanceProcAddr(instance, "vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR"));
  if (!query) {
    if (report) std::cout << "cooperative_matrix properties=unavailable (loader entry point missing)\n";
    return false;
  }
  uint32_t count = 0;
  VkResult result = query(physical, &count, nullptr);
  if (result == VK_ERROR_EXTENSION_NOT_PRESENT) {
    if (report) std::cout << "cooperative_matrix properties=unavailable (extension query rejected)\n";
    return false;
  }
  if (result != VK_SUCCESS && result != VK_INCOMPLETE)
    return failure("vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR failed: " +
                   std::to_string(result),ErrorCode::vulkan);
  std::vector<VkCooperativeMatrixPropertiesKHR> properties(count,
      VkCooperativeMatrixPropertiesKHR{VK_STRUCTURE_TYPE_COOPERATIVE_MATRIX_PROPERTIES_KHR});
  if (count != 0) {
    result = query(physical, &count, properties.data());
    if (result != VK_SUCCESS && result != VK_INCOMPLETE)
      return failure("vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR failed: " +
                     std::to_string(result),ErrorCode::vulkan);
  }
  if (report) std::cout << "cooperative_matrix properties=" << count << '\n';
  bool required_shape = false;
  for (uint32_t i = 0; i < count; ++i) {
    const auto& p = properties[i];
    if (report) std::cout << "  M=" << p.MSize << " N=" << p.NSize << " K=" << p.KSize
              << " A=" << component_name(p.AType)
              << " B=" << component_name(p.BType)
              << " C=" << component_name(p.CType)
              << " result=" << component_name(p.ResultType)
              << " scope=" << scope_name(p.scope) << '\n';
    required_shape |= p.MSize == 8 && p.NSize == 8 && p.KSize == 16 &&
                      p.AType == VK_COMPONENT_TYPE_FLOAT16_KHR &&
                      p.BType == VK_COMPONENT_TYPE_FLOAT16_KHR &&
                      p.CType == VK_COMPONENT_TYPE_FLOAT32_KHR &&
                      p.ResultType == VK_COMPONENT_TYPE_FLOAT32_KHR &&
                      p.scope == VK_SCOPE_SUBGROUP_KHR;
    bfloat16_shape |= p.MSize == 8 && p.NSize == 8 && p.KSize == 16 &&
                      p.AType == VK_COMPONENT_TYPE_BFLOAT16_KHR &&
                      p.BType == VK_COMPONENT_TYPE_BFLOAT16_KHR &&
                      p.CType == VK_COMPONENT_TYPE_FLOAT32_KHR &&
                      p.ResultType == VK_COMPONENT_TYPE_FLOAT32_KHR &&
                      p.scope == VK_SCOPE_SUBGROUP_KHR;
    signed_int8_shape |= p.MSize == 8 && p.NSize == 8 && p.KSize == 32 &&
                         p.AType == VK_COMPONENT_TYPE_SINT8_KHR &&
                         p.BType == VK_COMPONENT_TYPE_SINT8_KHR &&
                         p.CType == VK_COMPONENT_TYPE_SINT32_KHR &&
                         p.ResultType == VK_COMPONENT_TYPE_SINT32_KHR &&
                         p.scope == VK_SCOPE_SUBGROUP_KHR && !p.saturatingAccumulation;
  }
  required_shape &= (supported_stages.cooperativeMatrixSupportedStages & VK_SHADER_STAGE_COMPUTE_BIT) != 0;
  signed_int8_shape &= (supported_stages.cooperativeMatrixSupportedStages & VK_SHADER_STAGE_COMPUTE_BIT) != 0;
  bfloat16_shape &= (supported_stages.cooperativeMatrixSupportedStages & VK_SHADER_STAGE_COMPUTE_BIT) != 0;
  if (report) std::cout << "cooperative_matrix nvfp4_xmx_shape="
            << (required_shape ? "supported" : "unavailable") << '\n';
  return required_shape;
}
}

Result<VkDeviceContext> VkDeviceContext::create(bool report_capabilities, bool cache_counters) {
  StartupScope startup("Initialize Vulkan instance, device and queue");
  VkDeviceContext context;
  ZERO_CHECK(context.initialize(report_capabilities,cache_counters));
  ZERO_CHECK(context.validation_status());
  return context;
}

Status VkDeviceContext::initialize(bool report_capabilities,bool cache_counters) {
  VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
  app.pApplicationName = "zero"; app.applicationVersion = VK_MAKE_VERSION(1, 0, 0);
  app.pEngineName = "zero"; app.engineVersion = VK_MAKE_VERSION(1, 0, 0);
  app.apiVersion = VK_API_VERSION_1_4;
  VkInstanceCreateInfo ci{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO}; ci.pApplicationInfo = &app;
  ZERO_ASSIGN(validation,VulkanValidation::create(std::getenv("ZERO_VK_VALIDATION")));
  validation_=std::move(validation);
  if (validation_) validation_->configure(ci);
  ZERO_CHECK(check(vkCreateInstance(&ci, nullptr, &instance_), "vkCreateInstance"));
  if (validation_) ZERO_CHECK(validation_->attach(instance_));
  uint32_t count = 0; ZERO_CHECK(check(vkEnumeratePhysicalDevices(instance_, &count, nullptr), "enumerate devices"));
  if (!count) return failure("no Vulkan physical device",ErrorCode::unsupported);
  std::vector<VkPhysicalDevice> devices(count);
  ZERO_CHECK(check(vkEnumeratePhysicalDevices(instance_, &count, devices.data()), "enumerate devices"));
  for (auto d : devices) { VkPhysicalDeviceProperties p{}; vkGetPhysicalDeviceProperties(d, &p);
    if (p.vendorID == 0x8086 && p.deviceType == VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU &&
        std::string(p.deviceName).find("llvmpipe") == std::string::npos) { physical_ = d; properties_ = p; break; }
  }
  if (!physical_) return failure("Intel integrated Vulkan device (Arc 140T) not found",ErrorCode::unsupported);
  uint32_t qcount = 0; vkGetPhysicalDeviceQueueFamilyProperties(physical_, &qcount, nullptr);
  std::vector<VkQueueFamilyProperties> qs(qcount); vkGetPhysicalDeviceQueueFamilyProperties(physical_, &qcount, qs.data());
  bool found_queue = false;
  for (uint32_t i=0; i<qcount; ++i) if ((qs[i].queueFlags & VK_QUEUE_COMPUTE_BIT) && !(qs[i].queueFlags & VK_QUEUE_GRAPHICS_BIT)) { queue_family_=i; found_queue=true; break; }
  if (!found_queue) for (uint32_t i=0; i<qcount; ++i) if (qs[i].queueFlags & VK_QUEUE_COMPUTE_BIT) { queue_family_=i; found_queue=true; break; }
  if (!found_queue) return failure("no compute queue",ErrorCode::unsupported);
  timestamp_valid_bits_ = qs[queue_family_].timestampValidBits;
  float priority = 1.0f; VkDeviceQueueCreateInfo qi{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
  qi.queueFamilyIndex=queue_family_; qi.queueCount=1; qi.pQueuePriorities=&priority;
  bool executable_properties = false;
  bool external_memory_host = false;
  bool cooperative_matrix_extension = false;
  bool shader_atomic_float_extension = false;
  bool shader_bfloat16_extension = false;
  uint32_t extension_count = 0;
  ZERO_CHECK(check(vkEnumerateDeviceExtensionProperties(physical_, nullptr, &extension_count, nullptr),"enumerate device extensions"));
  std::vector<VkExtensionProperties> extensions(extension_count);
  ZERO_CHECK(check(vkEnumerateDeviceExtensionProperties(physical_, nullptr, &extension_count, extensions.data()),"enumerate device extensions"));
  for (const auto& extension : extensions) {
    if (std::string(extension.extensionName) == VK_KHR_PIPELINE_EXECUTABLE_PROPERTIES_EXTENSION_NAME)
      executable_properties = true;
    if (std::string(extension.extensionName) == VK_EXT_EXTERNAL_MEMORY_HOST_EXTENSION_NAME)
      external_memory_host = true;
    if (std::string(extension.extensionName) == VK_KHR_COOPERATIVE_MATRIX_EXTENSION_NAME)
      cooperative_matrix_extension = true;
    if (std::string(extension.extensionName) == VK_EXT_SHADER_ATOMIC_FLOAT_EXTENSION_NAME)
      shader_atomic_float_extension = true;
    if (std::string(extension.extensionName) == VK_KHR_SHADER_BFLOAT16_EXTENSION_NAME)
      shader_bfloat16_extension = true;
  }
  if (cache_counters) {
    if (std::ranges::none_of(extensions,[](const auto& e) {
          return std::string_view(e.extensionName)==VK_KHR_PERFORMANCE_QUERY_EXTENSION_NAME;
        })) return failure("VK_KHR_performance_query unavailable",ErrorCode::unsupported);
    ZERO_ASSIGN(catalog,discover_cache_counters(instance_,physical_));cache_catalog_=std::move(catalog);
    queue_family_=cache_catalog_.queue_family;
    if (queue_family_>=qs.size()) return failure("cache counter queue outside device families",ErrorCode::internal);
    qi.queueFamilyIndex=queue_family_;timestamp_valid_bits_=qs[queue_family_].timestampValidBits;
  }

  VkPhysicalDevicePipelineExecutablePropertiesFeaturesKHR supported_executable{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PIPELINE_EXECUTABLE_PROPERTIES_FEATURES_KHR};
  VkPhysicalDeviceCooperativeMatrixFeaturesKHR supported_cooperative{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_COOPERATIVE_MATRIX_FEATURES_KHR};
  VkPhysicalDeviceShaderAtomicFloatFeaturesEXT supported_atomic_float{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_ATOMIC_FLOAT_FEATURES_EXT};
  VkPhysicalDeviceVulkan12Features supported_vulkan12{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES};
  VkPhysicalDeviceVulkan13Features supported_vulkan13{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_3_FEATURES};
  VkPhysicalDevice16BitStorageFeatures supported_storage16{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_16BIT_STORAGE_FEATURES};
  supported_cooperative.pNext = &supported_atomic_float;
  supported_atomic_float.pNext = &supported_vulkan12;
  supported_vulkan12.pNext = &supported_vulkan13;
  supported_vulkan13.pNext = &supported_executable;
  supported_executable.pNext = &supported_storage16;
  VkPhysicalDeviceShaderBfloat16FeaturesKHR supported_bfloat16{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_BFLOAT16_FEATURES_KHR};
  if (shader_bfloat16_extension) supported_storage16.pNext = &supported_bfloat16;
  VkPhysicalDeviceFeatures2 available{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2};
  available.pNext = &supported_cooperative;
  vkGetPhysicalDeviceFeatures2(physical_, &available);
  executable_properties = executable_properties && supported_executable.pipelineExecutableInfo;
  const bool cooperative_matrix_feature = cooperative_matrix_extension &&
                                          supported_cooperative.cooperativeMatrix;
  const bool atomic_float_feature = shader_atomic_float_extension &&
                                    supported_atomic_float.shaderBufferFloat32AtomicAdd;
  const bool subgroup_size_control = supported_vulkan13.subgroupSizeControl;
  const bool full_subgroups = supported_vulkan13.computeFullSubgroups;
  const bool shader_float16 = supported_vulkan12.shaderFloat16;
  const bool storage_buffer_16 = supported_storage16.storageBuffer16BitAccess;
  const bool memory_model_supported = supported_vulkan12.vulkanMemoryModel;
  const bool memory_model_device_scope = supported_vulkan12.vulkanMemoryModelDeviceScope;
  const bool memory_model_availability_chains =
      supported_vulkan12.vulkanMemoryModelAvailabilityVisibilityChains;
  VkPhysicalDeviceCooperativeMatrixFeaturesKHR cooperative_features{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_COOPERATIVE_MATRIX_FEATURES_KHR};
  VkPhysicalDeviceShaderAtomicFloatFeaturesEXT atomic_float_features{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_ATOMIC_FLOAT_FEATURES_EXT};
  VkPhysicalDeviceVulkan12Features vulkan12_features{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES};
  VkPhysicalDeviceVulkan13Features vulkan13_features{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_3_FEATURES};
  VkPhysicalDevicePipelineExecutablePropertiesFeaturesKHR executable_features{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PIPELINE_EXECUTABLE_PROPERTIES_FEATURES_KHR};
  VkPhysicalDevice16BitStorageFeatures storage16{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_16BIT_STORAGE_FEATURES};
  cooperative_features.pNext = &atomic_float_features;
  atomic_float_features.pNext = &vulkan12_features;
  vulkan12_features.pNext = &vulkan13_features;
  vulkan13_features.pNext = &executable_features;
  executable_features.pNext = &storage16;
  executable_features.pipelineExecutableInfo = executable_properties ? VK_TRUE : VK_FALSE;
  cooperative_features.cooperativeMatrix = cooperative_matrix_feature ? VK_TRUE : VK_FALSE;
  atomic_float_features.shaderBufferFloat32AtomicAdd = atomic_float_feature ? VK_TRUE : VK_FALSE;
  vulkan12_features.shaderFloat16 = shader_float16 ? VK_TRUE : VK_FALSE;
  if (cache_counters && !supported_vulkan12.hostQueryReset)
    return failure("cache counters require host query reset",ErrorCode::unsupported);
  vulkan12_features.hostQueryReset = cache_counters ? VK_TRUE : VK_FALSE;
  vulkan12_features.timelineSemaphore = supported_vulkan12.timelineSemaphore;
  vulkan12_features.vulkanMemoryModel = memory_model_supported ? VK_TRUE : VK_FALSE;
  vulkan12_features.vulkanMemoryModelDeviceScope = memory_model_device_scope ? VK_TRUE : VK_FALSE;
  vulkan12_features.vulkanMemoryModelAvailabilityVisibilityChains =
      memory_model_availability_chains ? VK_TRUE : VK_FALSE;
  vulkan13_features.subgroupSizeControl = subgroup_size_control ? VK_TRUE : VK_FALSE;
  vulkan13_features.computeFullSubgroups = full_subgroups ? VK_TRUE : VK_FALSE;
  vulkan13_features.synchronization2 = supported_vulkan13.synchronization2;
  vulkan13_features.shaderIntegerDotProduct = supported_vulkan13.shaderIntegerDotProduct;
  if (!available.features.shaderInt16 || !supported_vulkan13.maintenance4)
    return failure("shaders require Int16 and maintenance4",ErrorCode::unsupported);
  vulkan13_features.maintenance4 = VK_TRUE;
  bool signed_int8_shape = false, bfloat16_shape = false;
  ZERO_ASSIGN(matching_matrix, report_cooperative_matrix(
      instance_, physical_, cooperative_matrix_extension, cooperative_matrix_feature, signed_int8_shape,
      bfloat16_shape, report_capabilities));
  const bool matrix_bfloat16 = bfloat16_shape && shader_bfloat16_extension &&
      supported_bfloat16.shaderBFloat16Type && supported_bfloat16.shaderBFloat16CooperativeMatrix;
  VkPhysicalDeviceShaderBfloat16FeaturesKHR bfloat16_features{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_BFLOAT16_FEATURES_KHR};
  if (matrix_bfloat16) {
    bfloat16_features.shaderBFloat16Type = VK_TRUE;
    bfloat16_features.shaderBFloat16CooperativeMatrix = VK_TRUE;
    storage16.pNext = &bfloat16_features;
  }
  VkPhysicalDeviceSubgroupProperties subgroup{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SUBGROUP_PROPERTIES};
  VkPhysicalDeviceSubgroupSizeControlProperties subgroup_control{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SUBGROUP_SIZE_CONTROL_PROPERTIES};
  VkPhysicalDeviceDriverProperties driver{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_DRIVER_PROPERTIES};
  subgroup.pNext = &subgroup_control;
  subgroup_control.pNext = &driver;
  VkPhysicalDeviceProperties2 properties{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2};
  properties.pNext = &subgroup;
  vkGetPhysicalDeviceProperties2(physical_, &properties);
  // These feature bits are exactly those enabled in vulkan13_features above.
  // The default subgroup size does not determine which explicit sizes work.
  subgroup_support_={subgroup.subgroupSize,subgroup_control.minSubgroupSize,
      subgroup_control.maxSubgroupSize,subgroup_control.maxComputeWorkgroupSubgroups,
      subgroup.supportedStages,subgroup_control.requiredSubgroupSizeStages,
      subgroup_size_control,full_subgroups,subgroup.supportedOperations};
  ZERO_CHECK(require_kernel_subgroup(subgroup_support_,kLegacySubgroupSize,false));
  constexpr auto required_shuffle = VK_SUBGROUP_FEATURE_SHUFFLE_BIT |
                                    VK_SUBGROUP_FEATURE_SHUFFLE_RELATIVE_BIT;
  const bool matrix_int8 = signed_int8_shape && supported_vulkan12.shaderInt8 &&
                           (subgroup.supportedStages & VK_SHADER_STAGE_COMPUTE_BIT) &&
                           (subgroup.supportedOperations & required_shuffle) == required_shuffle;
  vulkan12_features.shaderInt8 = matrix_int8;
  if (!storage_buffer_16 || !memory_model_supported || !memory_model_device_scope)
    return failure("required 16-bit storage or Vulkan device memory model unavailable",ErrorCode::unsupported);
  storage16.storageBuffer16BitAccess = VK_TRUE;
  VkPhysicalDeviceFeatures features{};
  features.shaderInt16 = VK_TRUE;
  VkDeviceCreateInfo di{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO}; di.pQueueCreateInfos=&qi; di.queueCreateInfoCount=1; di.pEnabledFeatures=&features;
  di.pNext = &cooperative_features;
  VkPhysicalDevicePerformanceQueryFeaturesKHR performance_features{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PERFORMANCE_QUERY_FEATURES_KHR};
  if (cache_counters) {
    performance_features.performanceCounterQueryPools=VK_TRUE;
    performance_features.pNext=&cooperative_features;di.pNext=&performance_features;
  }
  std::vector<const char*> enabled_extensions;
  if (cache_counters) enabled_extensions.push_back(VK_KHR_PERFORMANCE_QUERY_EXTENSION_NAME);
  if (executable_properties) enabled_extensions.push_back(VK_KHR_PIPELINE_EXECUTABLE_PROPERTIES_EXTENSION_NAME);
  if (external_memory_host) enabled_extensions.push_back(VK_EXT_EXTERNAL_MEMORY_HOST_EXTENSION_NAME);
  if (cooperative_matrix_feature) enabled_extensions.push_back(VK_KHR_COOPERATIVE_MATRIX_EXTENSION_NAME);
  if (atomic_float_feature) enabled_extensions.push_back(VK_EXT_SHADER_ATOMIC_FLOAT_EXTENSION_NAME);
  if (matrix_bfloat16) enabled_extensions.push_back(VK_KHR_SHADER_BFLOAT16_EXTENSION_NAME);
  if (!enabled_extensions.empty()) { di.enabledExtensionCount = static_cast<uint32_t>(enabled_extensions.size()); di.ppEnabledExtensionNames = enabled_extensions.data(); }
  ZERO_CHECK(check(vkCreateDevice(physical_, &di, nullptr, &device_), "vkCreateDevice"));
  external_memory_host_ = external_memory_host;
  synchronization2_supported_ = vulkan13_features.synchronization2;
  integer_dot_supported_ = vulkan13_features.shaderIntegerDotProduct;
  timeline_semaphore_supported_ = vulkan12_features.timelineSemaphore;
  const bool full_kernel_subgroups=bool(require_kernel_subgroup(subgroup_support_,kLegacySubgroupSize,true));
  xmx_moe_supported_ = cooperative_matrix_feature && matching_matrix && atomic_float_feature &&
                        shader_float16 && full_kernel_subgroups &&
                        storage_buffer_16 && memory_model_supported && memory_model_device_scope &&
                        memory_model_availability_chains;
  xmx_int8_supported_ = matrix_int8 && full_kernel_subgroups && memory_model_supported;
  xmx_bfloat16_supported_ = matrix_bfloat16 && full_kernel_subgroups &&
                            memory_model_supported;
  xmx_anv_accumulator_layout_ = driver.driverID == VK_DRIVER_ID_INTEL_OPEN_SOURCE_MESA &&
                                properties_.deviceID == 0x7d51u && full_kernel_subgroups;
  vkGetDeviceQueue(device_, queue_family_, 0, &queue_); vkGetPhysicalDeviceMemoryProperties(physical_, &memory_props_);
  if (!queue_) return failure("vkGetDeviceQueue returned no queue",ErrorCode::vulkan);
  return {};
}
VkDeviceContext::~VkDeviceContext() {
  if (device_) {
    // Submission errors are returned by submit_and_wait; final RAII cleanup
    // remains best effort, including after VK_ERROR_DEVICE_LOST.
    (void)vkDeviceWaitIdle(device_);
    if (submit_fence_) vkDestroyFence(device_, submit_fence_, nullptr);
    if (cache_lock_) {
      auto release=reinterpret_cast<PFN_vkReleaseProfilingLockKHR>(vkGetDeviceProcAddr(device_,"vkReleaseProfilingLockKHR"));
      if (release) release(device_);
    }
    vkDestroyDevice(device_, nullptr);
  }
  if (validation_) validation_->detach();
  if (instance_) vkDestroyInstance(instance_, nullptr);
}
Status VkDeviceContext::validation_status() const {
  return validation_ ? validation_->status() : Status{};
}
Result<uint32_t> VkDeviceContext::memory_type(uint32_t bits, VkMemoryPropertyFlags required) const {
  if (!device_ || !bits) return failure("memory selection requires an initialized device and nonempty mask");
  for (uint32_t i=0;i<memory_props_.memoryTypeCount;++i) if ((bits & (1u<<i)) && (memory_props_.memoryTypes[i].propertyFlags & required)==required) return i;
  return failure("no compatible Vulkan memory type",ErrorCode::unsupported);
}
Status VkDeviceContext::submit_and_wait(VkCommandBuffer cmd, const std::function<Status()>& on_submitted) {
  if (!device_ || !queue_ || !cmd) return failure("invalid Vulkan command submission");
  ZERO_CHECK(validation_status());
  // This synchronous queue completes each submission before its fence is reused.
  if (!submit_fence_) {
    VkFenceCreateInfo fi{VK_STRUCTURE_TYPE_FENCE_CREATE_INFO};
    ZERO_CHECK(check(vkCreateFence(device_, &fi, nullptr, &submit_fence_), "vkCreateFence"));
  } else {
    ZERO_CHECK(check(vkResetFences(device_, 1, &submit_fence_), "vkResetFences"));
  }
  VkSubmitInfo si{VK_STRUCTURE_TYPE_SUBMIT_INFO};
  si.commandBufferCount = 1;
  si.pCommandBuffers = &cmd;
  const auto started=std::chrono::steady_clock::now();
  const auto elapsed_ms=[&] {
    return uint64_t(std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::steady_clock::now()-started).count());
  };
  const auto submitted=vkQueueSubmit(queue_,1,&si,submit_fence_);
  ZERO_CHECK(submission_status("vkQueueSubmit",submitted,elapsed_ms()));
  Status callback_status{};
  if (on_submitted) callback_status = on_submitted();
  // Complete the submission even if its callback returns an error: callers
  // retain ordinary ownership and may release the command buffer on return.
  auto waited = vkWaitForFences(device_, 1, &submit_fence_, VK_TRUE, UINT64_MAX);
  if (waited != VK_SUCCESS) {
    auto status=submission_status("vkWaitForFences",waited,elapsed_ms());
    // A lost device cannot be drained. Other failures retain the original
    // result while still completing ownership-sensitive queue cleanup.
    if (waited!=VK_ERROR_DEVICE_LOST) {
      const auto drained=vkQueueWaitIdle(queue_);
      if (drained!=VK_SUCCESS)
        status.error().message+="; cleanup vkQueueWaitIdle returned "+std::to_string(drained);
    }
    return status;
  }
  ZERO_CHECK(validation_status());
  return callback_status;
}

void VkDeviceContext::swap(VkDeviceContext& other) noexcept {
  using std::swap;
  swap(instance_,other.instance_); swap(physical_,other.physical_); swap(device_,other.device_);
  swap(queue_,other.queue_); swap(queue_family_,other.queue_family_); swap(memory_props_,other.memory_props_);
  swap(timestamp_valid_bits_,other.timestamp_valid_bits_); swap(properties_,other.properties_);
  swap(subgroup_support_,other.subgroup_support_);
  swap(external_memory_host_,other.external_memory_host_); swap(xmx_moe_supported_,other.xmx_moe_supported_);
  swap(xmx_int8_supported_,other.xmx_int8_supported_); swap(xmx_anv_accumulator_layout_,other.xmx_anv_accumulator_layout_);
  swap(synchronization2_supported_,other.synchronization2_supported_);
  swap(timeline_semaphore_supported_,other.timeline_semaphore_supported_); swap(submit_fence_,other.submit_fence_);
  swap(xmx_bfloat16_supported_,other.xmx_bfloat16_supported_);
  swap(integer_dot_supported_,other.integer_dot_supported_);
  swap(cache_catalog_,other.cache_catalog_);swap(cache_group_,other.cache_group_);swap(cache_lock_,other.cache_lock_);
  swap(validation_,other.validation_);
}
VkDeviceContext::VkDeviceContext()=default;
VkDeviceContext::VkDeviceContext(VkDeviceContext&& other) noexcept { swap(other); }
VkDeviceContext& VkDeviceContext::operator=(VkDeviceContext&& other) noexcept {
  if (this != &other) { VkDeviceContext previous(std::move(*this)); swap(other); }
  return *this;
}
}
