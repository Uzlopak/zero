#include "ze/metric_group.hpp"
#include "ze/context.hpp"
#include <limits>

namespace zero {
Result<zet_metric_group_handle_t> ze_metric_group(
    ze_device_handle_t device, zet_metric_group_sampling_type_flags_t sampling) {
  uint32_t count=0;
  ZERO_CHECK(ze_check(zetMetricGroupGet(device,&count,nullptr),"zetMetricGroupGet"));
  std::vector<zet_metric_group_handle_t> groups(count);
  if(count){
    ZERO_CHECK(ze_check(zetMetricGroupGet(device,&count,groups.data()),"zetMetricGroupGet"));
    if(count>groups.size())return failure("metric group count grew during enumeration",ErrorCode::validation);
    groups.resize(count);
  }
  zet_metric_group_handle_t found{};
  uint32_t domain=std::numeric_limits<uint32_t>::max();
  for(const auto group:groups){
    zet_metric_group_properties_t properties{ZET_STRUCTURE_TYPE_METRIC_GROUP_PROPERTIES};
    ZERO_CHECK(ze_check(zetMetricGroupGetProperties(group,&properties),"zetMetricGroupGetProperties"));
    if(std::string_view(properties.name)=="ComputeBasic" && (properties.samplingType&sampling)==sampling &&
       (!found || properties.domain<domain)){
      found=group;domain=properties.domain;
    }
  }
  if(!found)return failure("no ComputeBasic group with requested sampling type",ErrorCode::unsupported);
  return found;
}
}
