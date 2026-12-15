#pragma once
#include "ze/metrics.hpp"
#include <array>

namespace zero::metric_test {
struct Group { uint32_t domain, sampling; const char* name="ComputeBasic"; };
struct Driver {
  std::array<Group,4> groups{{{7,1},{2,3},{9,2},{0,1,"Other"}}};
  std::array<const char*,4> names{"GpuTime","GtiReadThroughput","GtiWriteThroughput","XveActive"};
  uint32_t vendor=0x8086,device=0x7d51;
  zet_metric_group_handle_t active{};
  uint32_t activated=0,deactivated=0,pools=0,pools_created=0,pools_destroyed=0,queries=0;
  uint32_t last_index=0,last_pool=0,resets=0;
  bool fail_pool=false,fail_query=false,fail_read=false,fail_calculate=false;
  size_t raw_bytes=16;
  uint32_t value_count=4;
};
extern Driver driver;
inline ze_context_handle_t context(){return reinterpret_cast<ze_context_handle_t>(uintptr_t(1));}
inline ze_device_handle_t device(){return reinterpret_cast<ze_device_handle_t>(uintptr_t(2));}
inline zet_metric_query_handle_t query(){return reinterpret_cast<zet_metric_query_handle_t>(uintptr_t(3));}
}
