#include "ze/metrics.hpp"
#include "ze/context.hpp"

namespace zero {
namespace {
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
Result<DispatchCounters> ZeMetrics::read(zet_metric_query_handle_t query, ZeMetricScratch& scratch) const {
  size_t bytes=0;
  ZERO_CHECK(ze_check(zetMetricQueryGetData(query,&bytes,nullptr),"zetMetricQueryGetData"));
  if(!bytes)return failure("empty metric query report",ErrorCode::validation);
  scratch.raw.resize(bytes);
  ZERO_CHECK(ze_check(zetMetricQueryGetData(query,&bytes,scratch.raw.data()),"zetMetricQueryGetData"));
  if(!bytes || bytes>scratch.raw.size())return failure("invalid metric query report size",ErrorCode::validation);
  constexpr auto kind=ZET_METRIC_GROUP_CALCULATION_TYPE_METRIC_VALUES;
  uint32_t count=0;
  ZERO_CHECK(ze_check(zetMetricGroupCalculateMetricValues(group_,kind,bytes,scratch.raw.data(),&count,nullptr),
                      "zetMetricGroupCalculateMetricValues"));
  if(count!=names_.size())return failure("metric query did not return one complete row",ErrorCode::validation);
  scratch.values.resize(count);
  ZERO_CHECK(ze_check(zetMetricGroupCalculateMetricValues(group_,kind,bytes,scratch.raw.data(),&count,scratch.values.data()),
                      "zetMetricGroupCalculateMetricValues"));
  if(count!=names_.size())return failure("metric query row size changed during decoding",ErrorCode::validation);
  DispatchCounters counters;
  for (size_t i=0;i<names_.size();++i) {
    const std::string_view name=names_[i];
    const double value=number(scratch.values[i]);
    if (name=="GpuTime") counters.ns=value;
    else if (name=="XveActive") counters.active=value;
    else if (name=="XveStall") counters.stall=value;
    else if (name=="XveThreadOccupancy") counters.occupancy=value;
    else if (name=="FpuActive") counters.fpu=value;
    else if (name=="XmxActive") counters.xmx=value;
    else if (name=="SendActive") counters.send=value;
    else if (name=="XveAvgIpcRate") counters.ipc=value;
    else if (name=="AvgGpuCoreFrequencyMHz") counters.mhz=value;
    else if (name=="GtiReadThroughput") counters.read_bytes=gti_scale_*value;
    else if (name=="GtiWriteThroughput") counters.write_bytes=gti_scale_*value;
  }
  return counters;
}
}
