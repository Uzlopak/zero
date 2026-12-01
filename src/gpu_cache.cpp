#include "gpu_cache.hpp"
#include <algorithm>
#include <array>

namespace zero {
Result<std::vector<CacheCounter>> select_cache_counters(std::span<const VkPerformanceCounterKHR> counters,
    std::span<const VkPerformanceCounterDescriptionKHR> descriptions) {
  if (counters.size()!=descriptions.size()) return failure("cache counter metadata length mismatch");
  constexpr std::array names{"Load Store Cache Byte Read","Load Store Cache Byte Write",
      "L2 Byte Read","L2 Byte Write","L3 Byte Read","L3 Byte Write",
      "GPU Memory Byte Read","GPU Memory Byte Write"};
  std::vector<CacheCounter> selected;
  for (uint32_t i=0;i<counters.size();++i) {
    const auto& c=counters[i];const auto& d=descriptions[i];
    if (c.scope!=VK_PERFORMANCE_COUNTER_SCOPE_COMMAND_KHR || c.unit!=VK_PERFORMANCE_COUNTER_UNIT_BYTES_KHR ||
        std::ranges::find(names,std::string_view(d.name))==names.end()) continue;
    if (std::ranges::any_of(selected,[&](const auto& s){return s.name==d.name;}))
      return failure("ambiguous duplicate cache counter name");
    selected.push_back({i,d.name,d.category,d.description,c.storage});
  }
  return selected;
}
Result<std::vector<std::vector<uint32_t>>> group_cache_counters(std::span<const CacheCounter> counters,
    const std::function<uint32_t(std::span<const uint32_t>)>& passes) {
  std::vector<std::vector<uint32_t>> groups;
  for (const auto& c:counters) {
    const std::array single{c.index};
    if (passes(single)!=1) return failure("cache counter requires unsupported multi-pass replay",ErrorCode::unsupported);
    bool placed=false;
    for (auto& group:groups) {
      auto candidate=group;candidate.push_back(c.index);
      if (passes(candidate)==1) { group=std::move(candidate);placed=true;break; }
    }
    if (!placed) groups.push_back({c.index});
  }
  return groups;
}
Result<CacheCounterCatalog> discover_cache_counters(VkInstance instance,VkPhysicalDevice physical) {
  auto enumerate=reinterpret_cast<PFN_vkEnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR>(
      vkGetInstanceProcAddr(instance,"vkEnumeratePhysicalDeviceQueueFamilyPerformanceQueryCountersKHR"));
  auto passes=reinterpret_cast<PFN_vkGetPhysicalDeviceQueueFamilyPerformanceQueryPassesKHR>(
      vkGetInstanceProcAddr(instance,"vkGetPhysicalDeviceQueueFamilyPerformanceQueryPassesKHR"));
  if (!enumerate || !passes) return failure("Vulkan performance counter entry points unavailable",ErrorCode::unsupported);
  VkPhysicalDevicePerformanceQueryFeaturesKHR perf{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PERFORMANCE_QUERY_FEATURES_KHR};
  VkPhysicalDeviceFeatures2 features{VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2};features.pNext=&perf;
  vkGetPhysicalDeviceFeatures2(physical,&features);
  if (!perf.performanceCounterQueryPools) return failure("Vulkan performance counter query pools unavailable",ErrorCode::unsupported);
  uint32_t n=0;vkGetPhysicalDeviceQueueFamilyProperties(physical,&n,nullptr);
  std::vector<VkQueueFamilyProperties> queues(n);vkGetPhysicalDeviceQueueFamilyProperties(physical,&n,queues.data());
  for (uint32_t q=0;q<queues.size();++q) {
    if (!(queues[q].queueFlags&VK_QUEUE_COMPUTE_BIT)) continue;
    uint32_t count=0;
    auto result=enumerate(physical,q,&count,nullptr,nullptr);
    if (result!=VK_SUCCESS) return failure("cannot enumerate Vulkan performance counters",ErrorCode::vulkan,int32_t(result));
    if (!count) continue;
    std::vector<VkPerformanceCounterKHR> counters(count,{VK_STRUCTURE_TYPE_PERFORMANCE_COUNTER_KHR});
    std::vector<VkPerformanceCounterDescriptionKHR> descriptions(count,{VK_STRUCTURE_TYPE_PERFORMANCE_COUNTER_DESCRIPTION_KHR});
    result=enumerate(physical,q,&count,counters.data(),descriptions.data());
    if (result!=VK_SUCCESS) return failure("cannot read Vulkan performance counters",ErrorCode::vulkan,int32_t(result));
    ZERO_ASSIGN(selected,select_cache_counters(counters,descriptions));
    if (selected.empty()) continue;
    ZERO_ASSIGN(groups,group_cache_counters(selected,[&](std::span<const uint32_t> indices) {
      VkQueryPoolPerformanceCreateInfoKHR info{VK_STRUCTURE_TYPE_QUERY_POOL_PERFORMANCE_CREATE_INFO_KHR};
      info.queueFamilyIndex=q;info.counterIndexCount=uint32_t(indices.size());info.pCounterIndices=indices.data();
      uint32_t pass_count=0;passes(physical,&info,&pass_count);return pass_count;
    }));
    return CacheCounterCatalog{q,std::move(selected),std::move(groups)};
  }
  return failure("no compute queue exposes supported dispatch cache byte counters",ErrorCode::unsupported);
}
}
