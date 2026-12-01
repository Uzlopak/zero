#include "gpu_cache.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <cstring>

int main() {
  using namespace zero;
  std::array<VkPerformanceCounterKHR,4> counters;
  std::array<VkPerformanceCounterDescriptionKHR,4> descriptions;
  for (uint32_t i=0;i<4;++i) {
    counters[i]={VK_STRUCTURE_TYPE_PERFORMANCE_COUNTER_KHR};
    counters[i].scope=VK_PERFORMANCE_COUNTER_SCOPE_COMMAND_KHR;
    counters[i].unit=VK_PERFORMANCE_COUNTER_UNIT_BYTES_KHR;
    counters[i].storage=VK_PERFORMANCE_COUNTER_STORAGE_UINT64_KHR;
    descriptions[i]={VK_STRUCTURE_TYPE_PERFORMANCE_COUNTER_DESCRIPTION_KHR};
    std::strcpy(descriptions[i].name,i<2 ? "Load Store Cache Byte Read" : "L3 Byte Read");
    std::strcpy(descriptions[i].category,i<2 ? "L1Cache" : "L3Cache");
  }
  counters[1].scope=VK_PERFORMANCE_COUNTER_SCOPE_COMMAND_BUFFER_KHR;
  counters[3].unit=VK_PERFORMANCE_COUNTER_UNIT_PERCENTAGE_KHR;
  auto selected=test_value(select_cache_counters(counters,descriptions));
  test_require(selected.size()==2 && selected[0].index==0 && selected[1].index==2,
      "cache selection accepted a whole-buffer or percentage counter as dispatch bytes");
  test_require(!select_cache_counters(counters,std::span(descriptions).first(3)),"counter metadata length mismatch accepted");
  auto groups=test_value(group_cache_counters(selected,[](auto indices){return uint32_t(indices.size());}));
  test_require(groups==std::vector<std::vector<uint32_t>>{{0},{2}},"multi-pass metrics were not split");
  groups=test_value(group_cache_counters(selected,[](auto){return 1u;}));
  test_require(groups==std::vector<std::vector<uint32_t>>{{0,2}},"compatible counters were split unnecessarily");
  test_require(!group_cache_counters(selected,[](auto){return 2u;}),"multi-pass individual counter accepted");
  test_require(!group_cache_counters(selected,[](auto){return 0u;}),"zero-pass counter accepted");
  std::cout << "PASS cache counter selection and single-pass groups\n";
}
