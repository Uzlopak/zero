#include "vk_device.hpp"
#include <algorithm>
#include <stdexcept>
#include <string>

namespace zero {
namespace {
void check(VkResult r, const char* what) {
  if (r != VK_SUCCESS) throw std::runtime_error(std::string(what) + " failed: " + std::to_string(r));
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
  uint32_t extension_count = 0;
  vkEnumerateDeviceExtensionProperties(physical_, nullptr, &extension_count, nullptr);
  std::vector<VkExtensionProperties> extensions(extension_count);
  vkEnumerateDeviceExtensionProperties(physical_, nullptr, &extension_count, extensions.data());
  for (const auto& extension : extensions) {
    if (std::string(extension.extensionName) == VK_KHR_PIPELINE_EXECUTABLE_PROPERTIES_EXTENSION_NAME)
      executable_properties = true;
    if (std::string(extension.extensionName) == VK_EXT_EXTERNAL_MEMORY_HOST_EXTENSION_NAME)
      external_memory_host = true;
  }

  VkPhysicalDevicePipelineExecutablePropertiesFeaturesKHR executable_features{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PIPELINE_EXECUTABLE_PROPERTIES_FEATURES_KHR};
  VkPhysicalDevice16BitStorageFeatures storage16{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_16BIT_STORAGE_FEATURES};
  VkPhysicalDeviceVulkanMemoryModelFeatures memory_model{
      VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_MEMORY_MODEL_FEATURES};
  executable_features.pNext = &storage16;
  storage16.pNext = &memory_model;
  VkPhysicalDeviceFeatures2 available{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2};
  available.pNext = &executable_features;
  vkGetPhysicalDeviceFeatures2(physical_, &available);
  executable_properties = executable_properties && executable_features.pipelineExecutableInfo;
  executable_features.pipelineExecutableInfo = executable_properties ? VK_TRUE : VK_FALSE;
  if (!storage16.storageBuffer16BitAccess || !memory_model.vulkanMemoryModelDeviceScope)
    throw std::runtime_error("required 16-bit storage or Vulkan device memory model unavailable");
  storage16.storageBuffer16BitAccess = VK_TRUE;
  memory_model.vulkanMemoryModel = VK_TRUE;
  memory_model.vulkanMemoryModelDeviceScope = VK_TRUE;
  VkPhysicalDeviceFeatures features{};
  VkDeviceCreateInfo di{VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO}; di.pQueueCreateInfos=&qi; di.queueCreateInfoCount=1; di.pEnabledFeatures=&features;
  di.pNext = &executable_features;
  std::vector<const char*> enabled_extensions;
  if (executable_properties) enabled_extensions.push_back(VK_KHR_PIPELINE_EXECUTABLE_PROPERTIES_EXTENSION_NAME);
  if (external_memory_host) enabled_extensions.push_back(VK_EXT_EXTERNAL_MEMORY_HOST_EXTENSION_NAME);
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
