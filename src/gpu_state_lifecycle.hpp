#pragma once
#include "kv_cache.hpp"
#include "non_moe_gpu.hpp"

namespace zero {
// Borrowed ranges must outlive the graphs. The stable owner also keeps scan
// output alive until its synchronous submission completes.
class GpuStateLifecycle {
 public:
  [[nodiscard]] static Result<std::unique_ptr<GpuStateLifecycle>> create(
      VkDeviceContext&, std::span<const GpuClearRange>);
  [[nodiscard]] Status record_clear(KernelBatch&) const;
  [[nodiscard]] Status record_zero_check(KernelBatch&, const Buffer& result) const;
  [[nodiscard]] static Result<bool> read_zero_result(const Buffer& result);
  [[nodiscard]] Status clear();
  [[nodiscard]] Result<bool> zero();
 private:
  explicit GpuStateLifecycle(uint32_t max_groups): max_groups_(max_groups) {}
  [[nodiscard]] Status initialize(VkDeviceContext&);
  std::array<uint32_t,3> grid(uint64_t bytes) const;
  uint32_t max_groups_;
  std::vector<GpuClearRange> ranges_;
  Buffer result_;
  std::optional<KernelBatch> clear_, scan_;
};
}
