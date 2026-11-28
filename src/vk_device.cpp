#include "vk_device.hpp"
#include <algorithm>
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

void report_cooperative_matrix(VkInstance instance, VkPhysicalDevice physical,
                              bool extension_available, bool feature_supported) {
  std::cout << "cooperative_matrix extension="
            << (extension_available ? "available" : "unavailable") << '\n';
  std::cout << "cooperative_matrix feature="
            << (feature_supported ? "supported" : "unavailable") << '\n';
  if (!extension_available || !feature_supported) return;
  auto query = reinterpret_cast<PFN_vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR>(
      vkGetInstanceProcAddr(instance, "vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR"));
  if (!query) {
    std::cout << "cooperative_matrix properties=unavailable (loader entry point missing)\n";
    return;
  }
  uint32_t count = 0;
  VkResult result = query(physical, &count, nullptr);
  if (result == VK_ERROR_EXTENSION_NOT_PRESENT) {
    std::cout << "cooperative_matrix properties=unavailable (extension query rejected)\n";
    return;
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
  std::cout << "cooperative_matrix properties=" << count << '\n';
  for (uint32_t i = 0; i < count; ++i) {
    const auto& p = properties[i];
    std::cout << "  M=" << p.MSize << " N=" << p.NSize << " K=" << p.KSize
              << " A=" << component_name(p.AType)
              << " B=" << component_name(p.BType)
              << " C=" << component_name(p.CType)
              << " result=" << component_name(p.ResultType)
              << " scope=" << scope_name(p.scope) << '\n';
  }
}
}

VkDeviceContext::VkDeviceContext() {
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
  float priority = 1.0f; VkDeviceQueueCreateInfo qi{VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
  qi.queueFamilyIndex=queue_family_; qi.queueCount=1; qi.pQueuePriorities=&priority;
  bool executable_properties = false;
  bool external_memory_host = false;
  bool cooperative_matrix = false;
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
      cooperative_matrix = true;
  }
  const bool cooperative_extension = cooperative_matrix;

  VkPhysicalDevicePipelineExecutablePropertiesFeaturesKHR executable_features{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PIPELINE_EXECUTABLE_PROPERTIES_FEATURES_KHR};
  VkPhysicalDeviceCooperativeMatrixFeaturesKHR cooperative_features{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_COOPERATIVE_MATRIX_FEATURES_KHR};
  VkPhysicalDevice16BitStorageFeatures storage16{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_16BIT_STORAGE_FEATURES};
  VkPhysicalDeviceVulkanMemoryModelFeatures memory_model{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_MEMORY_MODEL_FEATURES};
  cooperative_features.pNext = &executable_features;
  executable_features.pNext = &storage16;
  storage16.pNext = &memory_model;
  VkPhysicalDeviceFeatures2 available{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2};
  available.pNext = &cooperative_features;
  vkGetPhysicalDeviceFeatures2(physical_, &available);
  executable_properties = executable_properties && executable_features.pipelineExecutableInfo;
  cooperative_matrix = cooperative_matrix && cooperative_features.cooperativeMatrix;
  executable_features.pipelineExecutableInfo = executable_properties ? VK_TRUE : VK_FALSE;
  cooperative_features.cooperativeMatrix = cooperative_matrix ? VK_TRUE : VK_FALSE;
  report_cooperative_matrix(instance_, physical_, cooperative_extension, cooperative_matrix);
  if (!storage16.storageBuffer16BitAccess || !memory_model.vulkanMemoryModelDeviceScope)
    throw std::runtime_error("required 16-bit storage or Vulkan device memory model unavailable");
  storage16.storageBuffer16BitAccess = VK_TRUE;
  memory_model.vulkanMemoryModel = VK_TRUE;
  memory_model.vulkanMemoryModelDeviceScope = VK_TRUE;
  VkPhysicalDeviceFeatures features{};
  VkDeviceCreateInfo di{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO}; di.pQueueCreateInfos=&qi; di.queueCreateInfoCount=1; di.pEnabledFeatures=&features;
  di.pNext = &cooperative_features;
  std::vector<const char*> enabled_extensions;
  if (executable_properties) enabled_extensions.push_back(VK_KHR_PIPELINE_EXECUTABLE_PROPERTIES_EXTENSION_NAME);
  if (external_memory_host) enabled_extensions.push_back(VK_EXT_EXTERNAL_MEMORY_HOST_EXTENSION_NAME);
  if (cooperative_matrix) enabled_extensions.push_back(VK_KHR_COOPERATIVE_MATRIX_EXTENSION_NAME);
  if (!enabled_extensions.empty()) { di.enabledExtensionCount = static_cast<uint32_t>(enabled_extensions.size()); di.ppEnabledExtensionNames = enabled_extensions.data(); }
  check(vkCreateDevice(physical_, &di, nullptr, &device_), "vkCreateDevice");
  external_memory_host_ = external_memory_host;
  vkGetDeviceQueue(device_, queue_family_, 0, &queue_); vkGetPhysicalDeviceMemoryProperties(physical_, &memory_props_);
}
VkDeviceContext::~VkDeviceContext() { if (device_) { vkDeviceWaitIdle(device_); vkDestroyDevice(device_, nullptr); } if (instance_) vkDestroyInstance(instance_, nullptr); }
uint32_t VkDeviceContext::memory_type(uint32_t bits, VkMemoryPropertyFlags required) const {
  for (uint32_t i=0;i<memory_props_.memoryTypeCount;++i) if ((bits & (1u<<i)) && (memory_props_.memoryTypes[i].propertyFlags & required)==required) return i;
  throw std::runtime_error("no compatible Vulkan memory type");
}
void VkDeviceContext::submit_and_wait(VkCommandBuffer cmd) {
  VkFence fence{}; VkFenceCreateInfo fi{VK_STRUCTURE_TYPE_FENCE_CREATE_INFO}; check(vkCreateFence(device_, &fi, nullptr, &fence), "vkCreateFence");
  VkSubmitInfo si{VK_STRUCTURE_TYPE_SUBMIT_INFO}; si.commandBufferCount=1; si.pCommandBuffers=&cmd;
  VkResult r=vkQueueSubmit(queue_,1,&si,fence); if (r==VK_SUCCESS) r=vkWaitForFences(device_,1,&fence,VK_TRUE,UINT64_MAX); vkDestroyFence(device_,fence,nullptr); check(r,"queue submission");
}
}
