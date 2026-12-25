#pragma once
#include "core/dispatch_trace.hpp"
#include "core/status.hpp"
#include "ze/metrics.hpp"
#include <level_zero/ze_api.h>
#include <cstdint>
#include <memory>
#include <mutex>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
// Level Zero failure with the call named; `what` is the expression text.
[[nodiscard]] Status ze_check(ze_result_t result, std::string_view what);

// The driver has reported a lost device to ze_check. That holds for the rest of the process.
[[nodiscard]] bool ze_lost() noexcept;
[[nodiscard]] Status ze_usable();  // the error to report once it is lost

// Destroy or free a driver object, for destructors. After a reset each such call waits about half a second in the
// driver, minutes for a model's buffers, so a lost device's objects are left to the end of the process.
template<class Call,class... Arguments> void ze_release(Call* call, Arguments... arguments) {
  if (!ze_lost()) (void)call(arguments...);
}

// The first Arc 140T of any driver: its context and its first compute queue group. Other
// objects borrow it and must not outlive it.
class ZeContext {
 public:
  // Disable event-based queries for contexts used by continuous metric streaming.
  [[nodiscard]] static Result<std::unique_ptr<ZeContext>> create(bool query_metrics=true);
  ~ZeContext();
  ZeContext(const ZeContext&) = delete;
  ZeContext& operator=(const ZeContext&) = delete;

  ze_driver_handle_t driver() const noexcept { return driver_; }
  ze_device_handle_t device() const noexcept { return device_; }
  ze_context_handle_t context() const noexcept { return context_; }
  uint32_t compute_ordinal() const noexcept { return compute_ordinal_; }
  const std::string& name() const noexcept { return name_; }
  uint32_t device_id() const noexcept { return device_id_; }
  // Lanes the execution unit runs per instruction. Larger subgroup sizes are
  // logical and execute as several passes of this width.
  uint32_t physical_simd_width() const noexcept { return simd_width_; }
  std::span<const uint32_t> subgroup_sizes() const noexcept { return subgroup_sizes_; }
  uint32_t max_workgroup_size() const noexcept { return max_workgroup_size_; }
  uint32_t shared_local_memory_bytes() const noexcept { return slm_bytes_; }
  DeviceThreads threads() const noexcept { return threads_; }
  // Hardware counters, when ZET_ENABLE_METRICS=1 asked for them and they work; else null, and the note says why.
  const ZeMetrics* metrics() const noexcept { return metrics_.get(); }
  const std::string& metrics_note() const noexcept { return metrics_note_; }
  double timer_resolution_ns() const noexcept { return timer_resolution_ns_; }
  // Device-resident memory cannot be mapped: fills and copies go through a synchronous command list.
  [[nodiscard]] Status fill_zero(void* destination, size_t bytes);
  [[nodiscard]] Status copy(void* destination, const void* source, size_t bytes);
  // As copy and fill_zero, on the copy engine: for loading beside compute batches, which the others wait behind.
  // Slower than them while the GPU is idle.
  [[nodiscard]] Status copy_beside(void* destination, const void* source, size_t bytes);
  [[nodiscard]] Status fill_zero_beside(void* destination, size_t bytes);
  // Copy a rectangle between non-overlapping allocations. Pitches are in bytes.
  [[nodiscard]] Status copy_rows(void* dst, size_t dst_pitch, const void* src, size_t src_pitch,
                                 size_t row_bytes, uint32_t rows);
  uint32_t timestamp_valid_bits() const noexcept { return timestamp_bits_; }

 private:
  ZeContext() = default;
  ze_driver_handle_t driver_{};
  // Server-side image preparation can copy concurrently with decoder slots.
  std::mutex immediate_mutex_;
  ze_command_list_handle_t immediate_{};
  std::mutex beside_mutex_;
  ze_command_list_handle_t beside_{};  // the copy engine's, made on first use
  [[nodiscard]] Result<ze_command_list_handle_t> beside();  // call with beside_mutex_ held
  ze_device_handle_t device_{};
  ze_context_handle_t context_{};
  uint32_t copy_ordinal_{}, compute_ordinal_{}, device_id_{}, simd_width_{}, max_workgroup_size_{}, slm_bytes_{}, timestamp_bits_{};
  double timer_resolution_ns_{};
  DeviceThreads threads_;
  std::unique_ptr<ZeMetrics> metrics_;
  std::string metrics_note_;
  std::string name_;
  std::vector<uint32_t> subgroup_sizes_;
};
}
