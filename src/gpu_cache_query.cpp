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
    ZERO_ASSIGN(value,decode_cache_counter(counters_[i%counters_.size()],raw[i]));
    output[i/counters_.size()].push_back(std::move(value));
  }
  return output;
}
}
