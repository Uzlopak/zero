#include "gpu_cache.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <iomanip>
#include <limits>
#include <sstream>

namespace zero {
Result<CacheCounterValue> decode_cache_counter(const CacheCounter& counter,const VkPerformanceCounterResultKHR& raw) {
  double number=0;
  switch(counter.storage) {
    case VK_PERFORMANCE_COUNTER_STORAGE_INT32_KHR: number=raw.int32;break;
    case VK_PERFORMANCE_COUNTER_STORAGE_INT64_KHR: number=double(raw.int64);break;
    case VK_PERFORMANCE_COUNTER_STORAGE_UINT32_KHR: number=raw.uint32;break;
    case VK_PERFORMANCE_COUNTER_STORAGE_UINT64_KHR: number=double(raw.uint64);break;
    case VK_PERFORMANCE_COUNTER_STORAGE_FLOAT32_KHR: number=raw.float32;break;
    case VK_PERFORMANCE_COUNTER_STORAGE_FLOAT64_KHR: number=raw.float64;break;
    default: return failure("unsupported cache counter storage");
  }
  // Keep the API's native union and its declared storage. Invalid measurement
  // values are data, not a failed query: other counters and the trace survive.
  return CacheCounterValue{counter,number,raw};
}
std::string cache_counter_rejection(const CacheCounterValue& sample) {
  if (!std::isfinite(sample.value)) return "non-finite byte result";
  if (sample.value<0) return "negative byte result";
  // Conservative quarantine policy, not a Vulkan type limit or signed cast.
  // Upper-half UINT64 byte deltas include the observed near-2^64 underflows.
  // Never repair them, infer rollover width, or scale apparently valid values.
  // Check native bits before double rounding; legacy samples lack those bits.
  if (sample.counter.storage==VK_PERFORMANCE_COUNTER_STORAGE_UINT64_KHR &&
      (sample.raw ? sample.raw->uint64>uint64_t(INT64_MAX) : sample.value>=0x1p63))
    return "suspected unsigned-wrap range (UINT64 >= 2^63); quarantined, not corrected";
  return {};
}
std::string cache_counter_sample_label(const CacheCounterValue& sample) {
  std::ostringstream out;out<<std::setprecision(std::numeric_limits<double>::max_digits10);
  const auto raw=sample.raw;
  switch(sample.counter.storage) {
    case VK_PERFORMANCE_COUNTER_STORAGE_INT32_KHR: out<<"storage=INT32 raw=";if(raw)out<<raw->int32;break;
    case VK_PERFORMANCE_COUNTER_STORAGE_INT64_KHR: out<<"storage=INT64 raw=";if(raw)out<<raw->int64;break;
    case VK_PERFORMANCE_COUNTER_STORAGE_UINT32_KHR: out<<"storage=UINT32 raw=";if(raw)out<<raw->uint32;break;
    case VK_PERFORMANCE_COUNTER_STORAGE_UINT64_KHR: out<<"storage=UINT64 raw=";if(raw)out<<raw->uint64;break;
    case VK_PERFORMANCE_COUNTER_STORAGE_FLOAT32_KHR: out<<"storage=FLOAT32 raw=";if(raw)out<<raw->float32;break;
    case VK_PERFORMANCE_COUNTER_STORAGE_FLOAT64_KHR: out<<"storage=FLOAT64 raw=";if(raw)out<<raw->float64;break;
    default: out<<"storage=unsupported raw=";break;
  }
  if (!raw) out<<"unavailable (legacy converted value="<<sample.value<<')';
  return out.str();
}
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
