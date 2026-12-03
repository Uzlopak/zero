#pragma once
#include "status.hpp"
#include <vulkan/vulkan.h>
#include <functional>
#include <span>
#include <vector>

namespace zero {
struct CacheCounter {
  uint32_t index = 0;
  std::string name, category, description;
  VkPerformanceCounterStorageKHR storage = VK_PERFORMANCE_COUNTER_STORAGE_UINT64_KHR;
  bool operator==(const CacheCounter&) const = default;
};
struct CacheCounterValue {
  CacheCounter counter;
  double value = 0;
  std::optional<VkPerformanceCounterResultKHR> raw{};
};
[[nodiscard]] Result<CacheCounterValue> decode_cache_counter(const CacheCounter&,const VkPerformanceCounterResultKHR&);
[[nodiscard]] std::string cache_counter_rejection(const CacheCounterValue&);
[[nodiscard]] std::string cache_counter_sample_label(const CacheCounterValue&);
struct CacheCounterCatalog {
  uint32_t queue_family = 0;
  std::vector<CacheCounter> counters;
  // Every group requires one pass, so recurrent state is never replayed to
  // complete a query. The caller resets and repeats the workload per group.
  std::vector<std::vector<uint32_t>> groups;
};
[[nodiscard]] Result<std::vector<CacheCounter>> select_cache_counters(
    std::span<const VkPerformanceCounterKHR>, std::span<const VkPerformanceCounterDescriptionKHR>);
[[nodiscard]] Result<std::vector<std::vector<uint32_t>>> group_cache_counters(
    std::span<const CacheCounter>, const std::function<uint32_t(std::span<const uint32_t>)>& passes);
[[nodiscard]] Result<CacheCounterCatalog> discover_cache_counters(VkInstance, VkPhysicalDevice);
}
