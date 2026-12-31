#pragma once
#include "core/status.hpp"
#include <array>
#include <cstdint>
#include <optional>
#include <string_view>

namespace zero {
// What the rules need to know from a kernel's .ze_info.
struct AsmInfo {
  uint32_t simd=8;                                 // simd_size
  std::optional<std::array<uint32_t,3>> group;     // reqd_work_group_size; none when the host picks it
  bool eufusion_off=false;                         // require_disable_eufusion
  bool local_ids=false;                            // per_thread_payload_arguments
  std::optional<uint32_t> second_entry;            // offset_to_skip_per_thread_data_load, in bytes
  uint32_t barriers=0;                             // barrier_count
  uint32_t grf=128;                                // grf_count
  uint32_t slm=0;                                  // slm_size
  bool slm_argument=false;                         // local memory sized by the host at launch
  uint32_t spill=0, private_size=0;                // spill_size, private_size
  bool printf=false;                               // a printf_buffer argument
  uint32_t inline_pointers=0;                      // a bit for each byte of the inline data (r1) in a 64-bit pointer
};
// The entry of `kernel` under `kernels:`.
[[nodiscard]] Result<AsmInfo> parse_ze_info(std::string_view yaml, std::string_view kernel);
}
