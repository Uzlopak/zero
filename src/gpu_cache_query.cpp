#include "gpu_cache_query.hpp"
#include <algorithm>
#include <cmath>

namespace zero {
Result<std::unique_ptr<GpuCacheQuery>> GpuCacheQuery::create(VkDeviceContext& ctx,uint32_t group,uint32_t capacity) {
  const auto& catalog=ctx.cache_counter_catalog();
  if (!capacity || group>=catalog.groups.size() || ctx.cache_counter_group()!=group)
    return failure("invalid or inactive cache query group");
  auto query=std::unique_ptr<GpuCacheQuery>(new GpuCacheQuery(ctx,group,capacity));
  const auto& indices=catalog.groups[group];
  for (auto index:indices) {
    auto it=std::ranges::find(catalog.counters,index,&CacheCounter::index);
    if (it==catalog.counters.end()) return failure("cache query counter outside catalog");
    query->counters_.push_back(*it);
  }
  VkQueryPoolPerformanceCreateInfoKHR perf{VK_STRUCTURE_TYPE_QUERY_POOL_PERFORMANCE_CREATE_INFO_KHR};
  perf.queueFamilyIndex=ctx.queue_family();perf.counterIndexCount=uint32_t(indices.size());perf.pCounterIndices=indices.data();
  VkQueryPoolCreateInfo info{VK_STRUCTURE_TYPE_QUERY_POOL_CREATE_INFO};
  info.pNext=&perf;info.queryType=VK_QUERY_TYPE_PERFORMANCE_QUERY_KHR;info.queryCount=capacity;
  const auto result=vkCreateQueryPool(ctx.device(),&info,nullptr,&query->pool_);
  if (result!=VK_SUCCESS) return failure("cannot create cache query pool: "+std::to_string(result),ErrorCode::vulkan,int32_t(result));
  return query;
}
GpuCacheQuery::~GpuCacheQuery() { if (pool_) vkDestroyQueryPool(ctx_.device(),pool_,nullptr); }
Status GpuCacheQuery::reset(uint32_t count) const {
  if (!count || count>capacity_) return failure("invalid cache query reset range");
  // Synchronous submissions have retired all uses. Performance queries must
  // reset outside the command buffer that begins them, including on replay.
  vkResetQueryPool(ctx_.device(),pool_,0,count);
  return {};
}
Result<std::vector<std::vector<CacheCounterValue>>> GpuCacheQuery::read(uint32_t count) const {
  if (!count || count>capacity_ || counters_.empty()) return failure("invalid cache query read range");
  std::vector<VkPerformanceCounterResultKHR> raw(size_t(count)*counters_.size());
  const auto result=vkGetQueryPoolResults(ctx_.device(),pool_,0,count,raw.size()*sizeof(raw[0]),raw.data(),
      counters_.size()*sizeof(raw[0]),0);
  if (result!=VK_SUCCESS) return failure("cannot read cache query results: "+std::to_string(result),ErrorCode::vulkan,int32_t(result));
  std::vector<std::vector<CacheCounterValue>> output(count);
  for (size_t i=0;i<raw.size();++i) {
    const auto& counter=counters_[i%counters_.size()];const auto& value=raw[i];
    double number=0;
    switch (counter.storage) {
      case VK_PERFORMANCE_COUNTER_STORAGE_INT32_KHR: number=value.int32;break;
      case VK_PERFORMANCE_COUNTER_STORAGE_INT64_KHR: number=double(value.int64);break;
      case VK_PERFORMANCE_COUNTER_STORAGE_UINT32_KHR: number=value.uint32;break;
      case VK_PERFORMANCE_COUNTER_STORAGE_UINT64_KHR: number=double(value.uint64);break;
      case VK_PERFORMANCE_COUNTER_STORAGE_FLOAT32_KHR: number=value.float32;break;
      case VK_PERFORMANCE_COUNTER_STORAGE_FLOAT64_KHR: number=value.float64;break;
      default: return failure("unsupported cache counter storage");
    }
    if (!std::isfinite(number) || number<0) return failure("invalid hardware cache counter value",ErrorCode::validation);
    output[i/counters_.size()].push_back({counter,number});
  }
  return output;
}
}
