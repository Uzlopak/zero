#pragma once
#include "core/status.hpp"
#include <level_zero/ze_api.h>
#include <cstdint>
#include <memory>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
// Level Zero failure with the call named; `what` is the expression text.
[[nodiscard]] Status ze_check(ze_result_t result, std::string_view what);

// One GPU: driver, device, context and the first compute queue group. Other
// objects borrow it and must not outlive it.
class ZeContext {
 public:
  [[nodiscard]] static Result<std::unique_ptr<ZeContext>> create();
  ~ZeContext();
  ZeContext(const ZeContext&) = delete;
  ZeContext& operator=(const ZeContext&) = delete;

  ze_driver_handle_t driver() const { return driver_; }
  ze_device_handle_t device() const { return device_; }
  ze_context_handle_t context() const { return context_; }
  uint32_t compute_ordinal() const { return compute_ordinal_; }
  const std::string& name() const { return name_; }
  uint32_t device_id() const { return device_id_; }
  // Lanes the execution unit runs per instruction. Larger subgroup sizes are
  // logical and execute as several passes of this width.
  uint32_t physical_simd_width() const { return simd_width_; }
  std::span<const uint32_t> subgroup_sizes() const { return subgroup_sizes_; }
  uint32_t max_workgroup_size() const { return max_workgroup_size_; }
  uint32_t shared_local_memory_bytes() const { return slm_bytes_; }
  double timer_resolution_ns() const { return timer_resolution_ns_; }
  // Device-resident memory cannot be mapped: fills and copies go through a synchronous command list.
  [[nodiscard]] Status fill_zero(void* destination, size_t bytes);
  [[nodiscard]] Status copy(void* destination, const void* source, size_t bytes);
  uint32_t timestamp_valid_bits() const { return timestamp_bits_; }

 private:
  ZeContext() = default;
  ze_driver_handle_t driver_{};
  ze_command_list_handle_t immediate_{};
  ze_device_handle_t device_{};
  ze_context_handle_t context_{};
  uint32_t compute_ordinal_{}, device_id_{}, simd_width_{}, max_workgroup_size_{}, slm_bytes_{}, timestamp_bits_{};
  double timer_resolution_ns_{};
  std::string name_;
  std::vector<uint32_t> subgroup_sizes_;
};
}
