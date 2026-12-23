#include "ze/metrics.hpp"
#include "ze/context.hpp"

namespace zero {
namespace {
struct PendingPool {
  zet_metric_query_pool_handle_t handle{};
  ~PendingPool(){if(handle)zetMetricQueryPoolDestroy(handle);}
};
}
ZeQueries::~ZeQueries() {
  for (const auto query:queries_) ze_release(zetMetricQueryDestroy,query);
  for (const auto pool:pools_) ze_release(zetMetricQueryPoolDestroy,pool);
}

Result<zet_metric_query_handle_t> ZeQueries::make(const ZeMetrics& metrics) {
  const size_t made=queries_.size();
  PendingPool pending;
  if(made%kBlock==0){
    ZERO_ASSIGN(added,metrics.pool(kBlock));
    pending.handle=added;
  }
  const auto pool=pending.handle ? pending.handle : pools_.back();
  zet_metric_query_handle_t query{};
  ZERO_CHECK(ze_check(zetMetricQueryCreate(pool,uint32_t(made%kBlock),&query),"zetMetricQueryCreate"));
  if(pending.handle){pools_.push_back(pending.handle);pending.handle=nullptr;}
  queries_.push_back(query);
  return query;
}

Status ZeQueries::reset() const {
  for (const auto query:queries_) ZERO_CHECK(ze_check(zetMetricQueryReset(query),"zetMetricQueryReset"));
  return {};
}
}
