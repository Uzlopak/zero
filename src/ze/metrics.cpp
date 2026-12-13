#include "ze/metrics.hpp"
#include "ze/context.hpp"

#include <string_view>

namespace zero {
namespace {
// Arc 140T: GtiReadThroughput and GtiWriteThroughput count a quarter of the traffic (a kernel reading 512 MB
// shows 128 MB, here and under unitrace).
constexpr double kGtiScale=4;

double number(const zet_typed_value_t& value) {
  switch (value.type) {
    case ZET_VALUE_TYPE_UINT32: return double(value.value.ui32);
    case ZET_VALUE_TYPE_UINT64: return double(value.value.ui64);
    case ZET_VALUE_TYPE_FLOAT32: return double(value.value.fp32);
    case ZET_VALUE_TYPE_FLOAT64: return value.value.fp64;
    case ZET_VALUE_TYPE_BOOL8: return value.value.b8 ? 1 : 0;
    default: return 0;
  }
}
}

Result<std::unique_ptr<ZeMetrics>> ZeMetrics::create(ze_context_handle_t context, ze_device_handle_t device) {
  std::unique_ptr<ZeMetrics> self(new ZeMetrics);
  uint32_t count=0;
  ZERO_CHECK(ze_check(zetMetricGroupGet(device,&count,nullptr),"zetMetricGroupGet"));
  std::vector<zet_metric_group_handle_t> groups(count);
  ZERO_CHECK(ze_check(zetMetricGroupGet(device,&count,groups.data()),"zetMetricGroupGet"));
  zet_metric_group_handle_t found{};
  for (const auto group:groups) {
    zet_metric_group_properties_t properties{};
    properties.stype=ZET_STRUCTURE_TYPE_METRIC_GROUP_PROPERTIES;
    ZERO_CHECK(ze_check(zetMetricGroupGetProperties(group,&properties),"zetMetricGroupGetProperties"));
    if (std::string_view(properties.name)=="ComputeBasic" &&
        properties.samplingType==ZET_METRIC_GROUP_SAMPLING_TYPE_FLAG_EVENT_BASED) found=group;
  }
  if (!found) return failure("no ComputeBasic query group",ErrorCode::unsupported);
  uint32_t metrics=0;
  ZERO_CHECK(ze_check(zetMetricGet(found,&metrics,nullptr),"zetMetricGet"));
  std::vector<zet_metric_handle_t> handles(metrics);
  ZERO_CHECK(ze_check(zetMetricGet(found,&metrics,handles.data()),"zetMetricGet"));
  for (const auto metric:handles) {
    zet_metric_properties_t properties{};
    properties.stype=ZET_STRUCTURE_TYPE_METRIC_PROPERTIES;
    ZERO_CHECK(ze_check(zetMetricGetProperties(metric,&properties),"zetMetricGetProperties"));
    self->names_.emplace_back(properties.name);
  }
  ZERO_CHECK(ze_check(zetContextActivateMetricGroups(context,device,1,&found),"zetContextActivateMetricGroups"));
  self->context_=context;
  self->device_=device;
  self->group_=found;
  // Discovery works with a library that then cannot make queries, so make one now.
  ZERO_ASSIGN(trial,self->pool(1));
  ZERO_CHECK(ze_check(zetMetricQueryPoolDestroy(trial),"zetMetricQueryPoolDestroy"));
  return self;
}

ZeMetrics::~ZeMetrics() {
  if (context_) zetContextActivateMetricGroups(context_,device_,0,nullptr);
}

Result<zet_metric_query_pool_handle_t> ZeMetrics::pool(uint32_t queries) const {
  const zet_metric_query_pool_desc_t description{ZET_STRUCTURE_TYPE_METRIC_QUERY_POOL_DESC,nullptr,
                                                 ZET_METRIC_QUERY_POOL_TYPE_PERFORMANCE,queries};
  zet_metric_query_pool_handle_t made{};
  ZERO_CHECK(ze_check(zetMetricQueryPoolCreate(context_,device_,group_,&description,&made),"zetMetricQueryPoolCreate"));
  return made;
}

Result<DispatchCounters> ZeMetrics::read(zet_metric_query_handle_t query) const {
  size_t bytes=0;
  ZERO_CHECK(ze_check(zetMetricQueryGetData(query,&bytes,nullptr),"zetMetricQueryGetData"));
  std::vector<uint8_t> raw(bytes);
  ZERO_CHECK(ze_check(zetMetricQueryGetData(query,&bytes,raw.data()),"zetMetricQueryGetData"));
  constexpr auto kind=ZET_METRIC_GROUP_CALCULATION_TYPE_METRIC_VALUES;
  uint32_t count=0;
  ZERO_CHECK(ze_check(zetMetricGroupCalculateMetricValues(group_,kind,bytes,raw.data(),&count,nullptr),
                      "zetMetricGroupCalculateMetricValues"));
  std::vector<zet_typed_value_t> values(count);
  ZERO_CHECK(ze_check(zetMetricGroupCalculateMetricValues(group_,kind,bytes,raw.data(),&count,values.data()),
                      "zetMetricGroupCalculateMetricValues"));
  DispatchCounters counters;
  for (size_t i=0;i<names_.size() && i<count;++i) {
    const std::string_view name=names_[i];
    const double value=number(values[i]);
    if (name=="GpuTime") counters.ns=value;
    else if (name=="XveActive") counters.active=value;
    else if (name=="XveStall") counters.stall=value;
    else if (name=="XveThreadOccupancy") counters.occupancy=value;
    else if (name=="FpuActive") counters.fpu=value;
    else if (name=="XmxActive") counters.xmx=value;
    else if (name=="SendActive") counters.send=value;
    else if (name=="XveAvgIpcRate") counters.ipc=value;
    else if (name=="AvgGpuCoreFrequencyMHz") counters.mhz=value;
    else if (name=="GtiReadThroughput") counters.read_bytes=kGtiScale*value;
    else if (name=="GtiWriteThroughput") counters.write_bytes=kGtiScale*value;
  }
  return counters;
}

ZeQueries::~ZeQueries() {
  for (const auto query:queries_) zetMetricQueryDestroy(query);
  for (const auto pool:pools_) zetMetricQueryPoolDestroy(pool);
}

Result<zet_metric_query_handle_t> ZeQueries::make(const ZeMetrics& metrics) {
  const uint32_t made=uint32_t(queries_.size());
  if (made==pools_.size()*kBlock) {
    ZERO_ASSIGN(added,metrics.pool(kBlock));
    pools_.push_back(added);
  }
  zet_metric_query_handle_t query{};
  ZERO_CHECK(ze_check(zetMetricQueryCreate(pools_.back(),made%kBlock,&query),"zetMetricQueryCreate"));
  queries_.push_back(query);
  return query;
}

Status ZeQueries::reset() const {
  for (const auto query:queries_) ZERO_CHECK(ze_check(zetMetricQueryReset(query),"zetMetricQueryReset"));
  return {};
}
}
