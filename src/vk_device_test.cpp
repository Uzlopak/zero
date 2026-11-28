#include "vk_device.hpp"
#include <stdexcept>
namespace zero {
void run_vk_device_tests() {
  VkDeviceContext ctx;
  auto p=ctx.properties();
  if (p.vendorID!=0x8086 || p.deviceType!=VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU) throw std::runtime_error("wrong Vulkan device");
  if (!ctx.queue()) throw std::runtime_error("missing compute queue");
  (void)ctx.memory_type(~0u, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT|VK_MEMORY_PROPERTY_HOST_COHERENT_BIT|VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
}
}
