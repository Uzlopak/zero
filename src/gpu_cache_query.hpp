#pragma once
#include "vk_device.hpp"

namespace zero {
class GpuCacheQuery {
 public:
  [[nodiscard]] static Result<std::unique_ptr<GpuCacheQuery>> create(VkDeviceContext&, uint32_t group, uint32_t capacity);
  ~GpuCacheQuery();
  GpuCacheQuery(const GpuCacheQuery&)=delete;
  GpuCacheQuery& operator=(const GpuCacheQuery&)=delete;
  uint32_t group() const { return group_; }
  [[nodiscard]] Status reset(uint32_t count) const;
  void begin(VkCommandBuffer command,uint32_t slot) const { vkCmdBeginQuery(command,pool_,slot,0); }
  void end(VkCommandBuffer command,uint32_t slot) const { vkCmdEndQuery(command,pool_,slot); }
  [[nodiscard]] Result<std::vector<std::vector<CacheCounterValue>>> read(uint32_t count) const;
 private:
  GpuCacheQuery(VkDeviceContext& ctx,uint32_t group,uint32_t capacity):ctx_(ctx),group_(group),capacity_(capacity) {}
  VkDeviceContext& ctx_;
  uint32_t group_,capacity_;
  VkQueryPool pool_{};
  std::vector<CacheCounter> counters_;
};
}
