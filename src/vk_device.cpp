#include "vk_device.hpp"
#include <algorithm>
#include <exception>
#include <iostream>
#include <stdexcept>
#include <string>

namespace zero {
namespace {
void check(VkResult r, const char* what) {
  if (r != VK_SUCCESS) throw std::runtime_error(std::string(what) + " failed: " + std::to_string(r));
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

bool report_cooperative_matrix(VkInstance instance, VkPhysicalDevice physical,
                               bool extension_available, bool feature_supported,
                               bool& signed_int8_shape, bool report) {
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
    throw std::runtime_error("vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR failed: " +
                             std::to_string(result));
  std::vector<VkCooperativeMatrixPropertiesKHR> properties(count,
      VkCooperativeMatrixPropertiesKHR{VK_STRUCTURE_TYPE_COOPERATIVE_MATRIX_PROPERTIES_KHR});
  if (count != 0) {
    result = query(physical, &count, properties.data());
    if (result != VK_SUCCESS && result != VK_INCOMPLETE)
      throw std::runtime_error("vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR failed: " +
                               std::to_string(result));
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
    signed_int8_shape |= p.MSize == 8 && p.NSize == 8 && p.KSize == 32 &&
                         p.AType == VK_COMPONENT_TYPE_SINT8_KHR &&
                         p.BType == VK_COMPONENT_TYPE_SINT8_KHR &&
                         p.CType == VK_COMPONENT_TYPE_SINT32_KHR &&
                         p.ResultType == VK_COMPONENT_TYPE_SINT32_KHR &&
                         p.scope == VK_SCOPE_SUBGROUP_KHR && !p.saturatingAccumulation;
  }
  required_shape &= (supported_stages.cooperativeMatrixSupportedStages & VK_SHADER_STAGE_COMPUTE_BIT) != 0;
  signed_int8_shape &= (supported_stages.cooperativeMatrixSupportedStages & VK_SHADER_STAGE_COMPUTE_BIT) != 0;
  if (report) std::cout << "cooperative_matrix nvfp4_xmx_shape="
            << (required_shape ? "supported" : "unavailable") << '\n';
  return required_shape;
}
}

VkDeviceContext::VkDeviceContext(bool report_capabilities) {
  VkApplicationInfo app{VK_STRUCTURE_TYPE_APPLICATION_INFO};
  app.pApplicationName = "zero"; app.applicationVersion = VK_MAKE_VERSION(1, 0, 0);
  app.pEngineName = "zero"; app.engineVersion = VK_MAKE_VERSION(1, 0, 0);
  app.apiVersion = VK_API_VERSION_1_4;
  VkInstanceCreateInfo ci{VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO}; ci.pApplicationInfo = &app;
  check(vkCreateInstance(&ci, nullptr, &instance_), "vkCreateInstance");
  uint32_t count = 0; check(vkEnumeratePhysicalDevices(instance_, &count, nullptr), "enumerate devices");
  if (!count) throw std::runtime_error("no Vulkan physical device");
  std::vector<VkPhysicalDevice> devices(count); check(vkEnumeratePhysicalDevices(instance_, &count, devices.data()), "enumerate devices");
  for (auto d : devices) { VkPhysicalDeviceProperties p{}; vkGetPhysicalDeviceProperties(d, &p);
    if (p.vendorID == 0x8086 && p.deviceType == VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU &&
        std::string(p.deviceName).find("llvmpipe") == std::string::npos) { physical_ = d; properties_ = p; break; }
  }
  if (!physical_) { vkDestroyInstance(instance_, nullptr); instance_ = {}; throw std::runtime_error("Intel integrated Vulkan device (Arc 140T) not found"); }
  uint32_t qcount = 0; vkGetPhysicalDeviceQueueFamilyProperties(physical_, &qcount, nullptr);
  std::vector<VkQueueFamilyProperties> qs(qcount); vkGetPhysicalDeviceQueueFamilyProperties(physical_, &qcount, qs.data());
  bool found_queue = false;
  for (uint32_t i=0; i<qcount; ++i) if ((qs[i].queueFlags & VK_QUEUE_COMPUTE_BIT) && !(qs[i].queueFlags & VK_QUEUE_GRAPHICS_BIT)) { queue_family_=i; found_queue=true; break; }
  if (!found_queue) for (uint32_t i=0; i<qcount; ++i) if (qs[i].queueFlags & VK_QUEUE_COMPUTE_BIT) { queue_family_=i; found_queue=true; break; }
  if (!found_queue) throw std::runtime_error("no compute queue");
  timestamp_valid_bits_ = qs[queue_family_].timestampValidBits;
  float priority = 1.0f; VkDeviceQueueCreateInfo qi{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
  qi.queueFamilyIndex=queue_family_; qi.queueCount=1; qi.pQueuePriorities=&priority;
  bool executable_properties = false;
  bool external_memory_host = false;
  bool cooperative_matrix_extension = false;
  bool shader_atomic_float_extension = false;
  uint32_t extension_count = 0;
  vkEnumerateDeviceExtensionProperties(physical_, nullptr, &extension_count, nullptr);
  std::vector<VkExtensionProperties> extensions(extension_count);
  vkEnumerateDeviceExtensionProperties(physical_, nullptr, &extension_count, extensions.data());
  for (const auto& extension : extensions) {
    if (std::string(extension.extensionName) == VK_KHR_PIPELINE_EXECUTABLE_PROPERTIES_EXTENSION_NAME)
      executable_properties = true;
    if (std::string(extension.extensionName) == VK_EXT_EXTERNAL_MEMORY_HOST_EXTENSION_NAME)
      external_memory_host = true;
    if (std::string(extension.extensionName) == VK_KHR_COOPERATIVE_MATRIX_EXTENSION_NAME)
      cooperative_matrix_extension = true;
    if (std::string(extension.extensionName) == VK_EXT_SHADER_ATOMIC_FLOAT_EXTENSION_NAME)
      shader_atomic_float_extension = true;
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
  vulkan12_features.vulkanMemoryModel = memory_model_supported ? VK_TRUE : VK_FALSE;
  vulkan12_features.vulkanMemoryModelDeviceScope = memory_model_device_scope ? VK_TRUE : VK_FALSE;
  vulkan12_features.vulkanMemoryModelAvailabilityVisibilityChains =
      memory_model_availability_chains ? VK_TRUE : VK_FALSE;
  vulkan13_features.subgroupSizeControl = subgroup_size_control ? VK_TRUE : VK_FALSE;
  vulkan13_features.computeFullSubgroups = full_subgroups ? VK_TRUE : VK_FALSE;
  vulkan13_features.synchronization2 = supported_vulkan13.synchronization2;
  bool signed_int8_shape = false;
  const bool matching_matrix = report_cooperative_matrix(
      instance_, physical_, cooperative_matrix_extension, cooperative_matrix_feature, signed_int8_shape, report_capabilities);
  VkPhysicalDeviceSubgroupProperties subgroup{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SUBGROUP_PROPERTIES};
  VkPhysicalDeviceDriverProperties driver{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_DRIVER_PROPERTIES};
  subgroup.pNext = &driver;
  VkPhysicalDeviceProperties2 properties{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2};
  properties.pNext = &subgroup;
  vkGetPhysicalDeviceProperties2(physical_, &properties);
  constexpr auto required_shuffle = VK_SUBGROUP_FEATURE_SHUFFLE_BIT |
                                    VK_SUBGROUP_FEATURE_SHUFFLE_RELATIVE_BIT;
  const bool matrix_int8 = signed_int8_shape && supported_vulkan12.shaderInt8 &&
                           (subgroup.supportedStages & VK_SHADER_STAGE_COMPUTE_BIT) &&
                           (subgroup.supportedOperations & required_shuffle) == required_shuffle;
  vulkan12_features.shaderInt8 = matrix_int8;
  if (!storage_buffer_16 || !memory_model_supported || !memory_model_device_scope)
    throw std::runtime_error("required 16-bit storage or Vulkan device memory model unavailable");
  storage16.storageBuffer16BitAccess = VK_TRUE;
  VkPhysicalDeviceFeatures features{};
  VkDeviceCreateInfo di{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO}; di.pQueueCreateInfos=&qi; di.queueCreateInfoCount=1; di.pEnabledFeatures=&features;
  di.pNext = &cooperative_features;
  std::vector<const char*> enabled_extensions;
  if (executable_properties) enabled_extensions.push_back(VK_KHR_PIPELINE_EXECUTABLE_PROPERTIES_EXTENSION_NAME);
  if (external_memory_host) enabled_extensions.push_back(VK_EXT_EXTERNAL_MEMORY_HOST_EXTENSION_NAME);
  if (cooperative_matrix_feature) enabled_extensions.push_back(VK_KHR_COOPERATIVE_MATRIX_EXTENSION_NAME);
  if (atomic_float_feature) enabled_extensions.push_back(VK_EXT_SHADER_ATOMIC_FLOAT_EXTENSION_NAME);
  if (!enabled_extensions.empty()) { di.enabledExtensionCount = static_cast<uint32_t>(enabled_extensions.size()); di.ppEnabledExtensionNames = enabled_extensions.data(); }
  check(vkCreateDevice(physical_, &di, nullptr, &device_), "vkCreateDevice");
  external_memory_host_ = external_memory_host;
  synchronization2_supported_ = vulkan13_features.synchronization2;
  xmx_moe_supported_ = cooperative_matrix_feature && matching_matrix && atomic_float_feature &&
                        shader_float16 && subgroup_size_control && full_subgroups &&
                        storage_buffer_16 && memory_model_supported && memory_model_device_scope &&
                        memory_model_availability_chains;
  xmx_int8_supported_ = matrix_int8 && subgroup_size_control && full_subgroups && memory_model_supported;
  xmx_anv_accumulator_layout_ = driver.driverID == VK_DRIVER_ID_INTEL_OPEN_SOURCE_MESA &&
                                properties_.deviceID == 0x7d51u;
  vkGetDeviceQueue(device_, queue_family_, 0, &queue_); vkGetPhysicalDeviceMemoryProperties(physical_, &memory_props_);
}
VkDeviceContext::~VkDeviceContext() {
  if (device_) {
    vkDeviceWaitIdle(device_);
    if (submit_fence_) vkDestroyFence(device_, submit_fence_, nullptr);
    vkDestroyDevice(device_, nullptr);
  }
  if (instance_) vkDestroyInstance(instance_, nullptr);
}
uint32_t VkDeviceContext::memory_type(uint32_t bits, VkMemoryPropertyFlags required) const {
  for (uint32_t i=0;i<memory_props_.memoryTypeCount;++i) if ((bits & (1u<<i)) && (memory_props_.memoryTypes[i].propertyFlags & required)==required) return i;
  throw std::runtime_error("no compatible Vulkan memory type");
}
void VkDeviceContext::submit_and_wait(VkCommandBuffer cmd, const std::function<void()>& on_submitted) {
  // This synchronous queue completes each submission before its fence is reused.
  if (!submit_fence_) {
    VkFenceCreateInfo fi{VK_STRUCTURE_TYPE_FENCE_CREATE_INFO};
    check(vkCreateFence(device_, &fi, nullptr, &submit_fence_), "vkCreateFence");
  } else {
    check(vkResetFences(device_, 1, &submit_fence_), "vkResetFences");
  }
  VkSubmitInfo si{VK_STRUCTURE_TYPE_SUBMIT_INFO};
  si.commandBufferCount = 1;
  si.pCommandBuffers = &cmd;
  auto result = vkQueueSubmit(queue_, 1, &si, submit_fence_);
  std::exception_ptr callback_error;
  if (result == VK_SUCCESS) {
    try {
      if (on_submitted) on_submitted();
    } catch (...) {
      callback_error = std::current_exception();
    }
    // The caller owns the command buffer and may unwind after this call.
    result = vkWaitForFences(device_, 1, &submit_fence_, VK_TRUE, UINT64_MAX);
  }
  check(result, "queue submission");
  if (callback_error) std::rethrow_exception(callback_error);
}
}
