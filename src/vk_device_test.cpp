#include "vk_device.hpp"
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>
namespace zero {
void run_vk_device_tests() {
  VkDeviceContext ctx;
  auto p=ctx.properties();
  if (p.vendorID!=0x8086 || p.deviceType!=VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU) throw std::runtime_error("wrong Vulkan device");
  if (!ctx.queue()) throw std::runtime_error("missing compute queue");
  (void)ctx.memory_type(~0u, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT|VK_MEMORY_PROPERTY_HOST_COHERENT_BIT|VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);

  uint32_t extension_count = 0;
  if (vkEnumerateDeviceExtensionProperties(ctx.physical_device(), nullptr, &extension_count, nullptr) != VK_SUCCESS)
    throw std::runtime_error("could not enumerate device extensions for cooperative matrix test");
  std::vector<VkExtensionProperties> extensions(extension_count);
  if (vkEnumerateDeviceExtensionProperties(ctx.physical_device(), nullptr, &extension_count, extensions.data()) != VK_SUCCESS)
    throw std::runtime_error("could not enumerate device extensions for cooperative matrix test");
  bool available = false;
  for (const auto& extension : extensions)
    available |= std::string(extension.extensionName) == VK_KHR_COOPERATIVE_MATRIX_EXTENSION_NAME;
  if (!available) {
    std::cout << "cooperative_matrix_test: unavailable (accepted)\n";
    return;
  }
  auto query = reinterpret_cast<PFN_vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR>(
      vkGetInstanceProcAddr(ctx.instance(), "vkGetPhysicalDeviceCooperativeMatrixPropertiesKHR"));
  if (!query) throw std::runtime_error("cooperative matrix extension has no query entry point");
  uint32_t property_count = 0;
  VkResult result = query(ctx.physical_device(), &property_count, nullptr);
  if (result == VK_ERROR_EXTENSION_NOT_PRESENT) {
    std::cout << "cooperative_matrix_test: query unavailable (accepted)\n";
    return;
  }
  if (result != VK_SUCCESS && result != VK_INCOMPLETE)
    throw std::runtime_error("cooperative matrix property count query failed");
  std::vector<VkCooperativeMatrixPropertiesKHR> properties(property_count,
      VkCooperativeMatrixPropertiesKHR{VK_STRUCTURE_TYPE_COOPERATIVE_MATRIX_PROPERTIES_KHR});
  if (property_count != 0) {
    result = query(ctx.physical_device(), &property_count, properties.data());
    if (result != VK_SUCCESS && result != VK_INCOMPLETE)
      throw std::runtime_error("cooperative matrix property query failed");
    for (uint32_t i = 0; i < property_count; ++i) {
      if (properties[i].MSize == 0 || properties[i].NSize == 0 || properties[i].KSize == 0)
        throw std::runtime_error("cooperative matrix property has an invalid shape");
    }
  }
  std::cout << "cooperative_matrix_test: properties=" << property_count << " PASS\n";
}
}
