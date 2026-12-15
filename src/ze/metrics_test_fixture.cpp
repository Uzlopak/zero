#include "ze/metrics_test_fixture.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <cstring>
using namespace zero::metric_test;
namespace zero::metric_test { Driver driver; }
namespace {
template<class T> T handle(uintptr_t id){return reinterpret_cast<T>(id);}
uintptr_t id(const void* value){return reinterpret_cast<uintptr_t>(value);}
}
extern "C" {
ze_result_t ZE_APICALL __wrap_zeDeviceGetProperties(ze_device_handle_t,ze_device_properties_t* p){
  p->vendorId=driver.vendor;p->deviceId=driver.device;return ZE_RESULT_SUCCESS;
}
ze_result_t ZE_APICALL __wrap_zetMetricGroupGet(zet_device_handle_t,uint32_t* count,zet_metric_group_handle_t* groups){
  if(groups)for(uint32_t i=0;i<std::min(*count,uint32_t(driver.groups.size()));++i)groups[i]=handle<zet_metric_group_handle_t>(i+1);
  *count=uint32_t(driver.groups.size());return ZE_RESULT_SUCCESS;
}
ze_result_t ZE_APICALL __wrap_zetMetricGroupGetProperties(zet_metric_group_handle_t group,zet_metric_group_properties_t* p){
  const auto& g=driver.groups[id(group)-1];
  std::strcpy(p->name,g.name);p->domain=g.domain;p->samplingType=g.sampling;p->metricCount=uint32_t(driver.names.size());
  return ZE_RESULT_SUCCESS;
}
ze_result_t ZE_APICALL __wrap_zetMetricGet(zet_metric_group_handle_t,uint32_t* count,zet_metric_handle_t* metrics){
  if(metrics)for(uint32_t i=0;i<std::min(*count,uint32_t(driver.names.size()));++i)metrics[i]=handle<zet_metric_handle_t>(i+1);
  *count=uint32_t(driver.names.size());return ZE_RESULT_SUCCESS;
}
ze_result_t ZE_APICALL __wrap_zetMetricGetProperties(zet_metric_handle_t metric,zet_metric_properties_t* p){
  std::strcpy(p->name,driver.names[id(metric)-1]);return ZE_RESULT_SUCCESS;
}
ze_result_t ZE_APICALL __wrap_zetContextActivateMetricGroups(zet_context_handle_t,zet_device_handle_t,uint32_t count,zet_metric_group_handle_t* groups){
  if(count){++driver.activated;driver.active=*groups;}else{++driver.deactivated;driver.active=nullptr;}
  return ZE_RESULT_SUCCESS;
}
ze_result_t ZE_APICALL __wrap_zetMetricQueryPoolCreate(zet_context_handle_t,zet_device_handle_t,zet_metric_group_handle_t,
    const zet_metric_query_pool_desc_t*,zet_metric_query_pool_handle_t* pool){
  if(driver.fail_pool){driver.fail_pool=false;return ZE_RESULT_ERROR_UNKNOWN;}
  ++driver.pools;++driver.pools_created;*pool=handle<zet_metric_query_pool_handle_t>(driver.pools_created);return ZE_RESULT_SUCCESS;
}
ze_result_t ZE_APICALL __wrap_zetMetricQueryPoolDestroy(zet_metric_query_pool_handle_t){
  --driver.pools;++driver.pools_destroyed;return ZE_RESULT_SUCCESS;
}
ze_result_t ZE_APICALL __wrap_zetMetricQueryCreate(zet_metric_query_pool_handle_t pool,uint32_t index,zet_metric_query_handle_t* q){
  driver.last_index=index;driver.last_pool=uint32_t(id(pool));
  if(driver.fail_query){driver.fail_query=false;return ZE_RESULT_ERROR_UNKNOWN;}
  ++driver.queries;*q=handle<zet_metric_query_handle_t>(driver.queries);return ZE_RESULT_SUCCESS;
}
ze_result_t ZE_APICALL __wrap_zetMetricQueryDestroy(zet_metric_query_handle_t){--driver.queries;return ZE_RESULT_SUCCESS;}
ze_result_t ZE_APICALL __wrap_zetMetricQueryReset(zet_metric_query_handle_t){++driver.resets;return ZE_RESULT_SUCCESS;}
ze_result_t ZE_APICALL __wrap_zetMetricQueryGetData(zet_metric_query_handle_t,size_t* bytes,uint8_t* raw){
  if(driver.fail_read){driver.fail_read=false;return ZE_RESULT_ERROR_UNKNOWN;}
  if(raw){zero::test_require(*bytes>=driver.raw_bytes,"raw buffer capacity");std::memset(raw,0,driver.raw_bytes);}
  *bytes=driver.raw_bytes;return ZE_RESULT_SUCCESS;
}
ze_result_t ZE_APICALL __wrap_zetMetricGroupCalculateMetricValues(zet_metric_group_handle_t,zet_metric_group_calculation_type_t,
    size_t,const uint8_t*,uint32_t* count,zet_typed_value_t* values){
  if(driver.fail_calculate){driver.fail_calculate=false;return ZE_RESULT_ERROR_UNKNOWN;}
  if(values){
    zero::test_require(*count>=driver.value_count,"value buffer capacity");
    for(uint32_t i=0;i<driver.value_count;++i){values[i].type=ZET_VALUE_TYPE_FLOAT64;values[i].value.fp64=double(i+1)*10;}
  }
  *count=driver.value_count;return ZE_RESULT_SUCCESS;
}
}
