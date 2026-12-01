#include "vk_device.hpp"

namespace zero {
Status VkDeviceContext::set_cache_counter_group(std::optional<uint32_t> group) {
  if (!device_) return failure("cache profiling requires an initialized device");
  if (group && *group>=cache_catalog_.groups.size()) return failure("cache counter group outside catalog");
  if (group && !cache_lock_) {
    auto acquire=reinterpret_cast<PFN_vkAcquireProfilingLockKHR>(vkGetDeviceProcAddr(device_,"vkAcquireProfilingLockKHR"));
    if (!acquire) return failure("Vulkan profiling lock unavailable",ErrorCode::unsupported);
    VkAcquireProfilingLockInfoKHR info{VK_STRUCTURE_TYPE_ACQUIRE_PROFILING_LOCK_INFO_KHR};
    info.timeout=1000000000ull;
    const auto result=acquire(device_,&info);
    if (result!=VK_SUCCESS) return failure("cannot acquire Vulkan profiling lock: "+std::to_string(result),ErrorCode::vulkan,int32_t(result));
    // Recorded performance-query command buffers retain this lock until they
    // are destroyed, even when the caller resumes timestamp-only execution.
    cache_lock_=true;
  }
  cache_group_=group;
  return {};
}
}
