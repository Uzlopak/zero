#include "non_moe_gpu.hpp"

namespace zero {
Status KernelBatch::prepare_cache_profile(uint32_t index,size_t count) {
  if (index!=1 && index!=3) return failure("invalid cache profile command index");
  const auto group=ctx_.cache_counter_group();
  const auto reset=[&](uint32_t command)->Status {
    if (!recorded_[command]) return {};
    const auto result=vkResetCommandBuffer(commands_[command],0);
    if (result!=VK_SUCCESS) return failure("cannot reset cache profile commands",ErrorCode::vulkan,int32_t(result));
    recorded_[command]=false;recorded_cache_groups_[command].reset();last_command_.reset();
    return {};
  };
  if (group && (!cache_queries_ || cache_queries_->group()!=*group)) {
    // Both full and prefix commands may reference the old pool. Reset their
    // recordings before replacing it; the synchronous submit already completed.
    ZERO_CHECK(reset(1));ZERO_CHECK(reset(3));cache_queries_.reset();
    ZERO_ASSIGN(query,GpuCacheQuery::create(ctx_,*group,capacity_));cache_queries_=std::move(query);
  }
  if (recorded_[index] && recorded_cache_groups_[index]!=group) ZERO_CHECK(reset(index));
  if (group) ZERO_CHECK(cache_queries_->reset(uint32_t(count)));
  if (!recorded_[index]) {
    ZERO_CHECK(record(index,count));recorded_cache_groups_[index]=group;
  }
  return {};
}
}
