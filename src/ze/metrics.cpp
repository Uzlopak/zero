#include "ze/metrics.hpp"
#include "ze/context.hpp"
#include "ze/metric_device.hpp"
#include "ze/metric_group.hpp"

namespace zero {
Result<std::unique_ptr<ZeMetrics>> ZeMetrics::create(ze_context_handle_t context, ze_device_handle_t device) {
  std::unique_ptr<ZeMetrics> self(new ZeMetrics);
  ze_device_properties_t properties{ZE_STRUCTURE_TYPE_DEVICE_PROPERTIES};
  ZERO_CHECK(ze_check(zeDeviceGetProperties(device,&properties),"zeDeviceGetProperties"));
  self->gti_scale_=metric_gti_scale(properties.vendorId,properties.deviceId);
  ZERO_ASSIGN(found,ze_metric_group(device,ZET_METRIC_GROUP_SAMPLING_TYPE_FLAG_EVENT_BASED));
  uint32_t metrics=0;
  ZERO_CHECK(ze_check(zetMetricGet(found,&metrics,nullptr),"zetMetricGet"));
  if(!metrics)return failure("ComputeBasic has no metrics",ErrorCode::unsupported);
  std::vector<zet_metric_handle_t> handles(metrics);
  ZERO_CHECK(ze_check(zetMetricGet(found,&metrics,handles.data()),"zetMetricGet"));
  if(metrics>handles.size())return failure("metric count grew during enumeration",ErrorCode::validation);
  handles.resize(metrics);
  if(handles.empty())return failure("ComputeBasic has no metrics",ErrorCode::unsupported);
  for (const auto metric:handles) {
    zet_metric_properties_t p{ZET_STRUCTURE_TYPE_METRIC_PROPERTIES};
    ZERO_CHECK(ze_check(zetMetricGetProperties(metric,&p),"zetMetricGetProperties"));
    self->names_.emplace_back(p.name);
  }
  ZERO_CHECK(ze_check(zetContextActivateMetricGroups(context,device,1,&found),"zetContextActivateMetricGroups"));
  self->context_=context;
  self->device_=device;
  self->group_=found;
  // Discovery may work even when the Metrics Library cannot allocate a query pool.
  ZERO_ASSIGN(trial,self->pool(1));
  ZERO_CHECK(ze_check(zetMetricQueryPoolDestroy(trial),"zetMetricQueryPoolDestroy"));
  return self;
}

ZeMetrics::~ZeMetrics() {
  if (context_) zetContextActivateMetricGroups(context_,device_,0,nullptr);
}

Result<zet_metric_query_pool_handle_t> ZeMetrics::pool(uint32_t queries) const {
  if(!queries)return failure("metric query pool must contain queries");
  const zet_metric_query_pool_desc_t description{ZET_STRUCTURE_TYPE_METRIC_QUERY_POOL_DESC,nullptr,
                                                 ZET_METRIC_QUERY_POOL_TYPE_PERFORMANCE,queries};
  zet_metric_query_pool_handle_t made{};
  ZERO_CHECK(ze_check(zetMetricQueryPoolCreate(context_,device_,group_,&description,&made),"zetMetricQueryPoolCreate"));
  return made;
}
}
