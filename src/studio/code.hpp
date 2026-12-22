#pragma once
#include <cstdint>
#include <string_view>

namespace zero {
// Static counts of one kernel's assembly. In a kernel with loops or branches they are not the executed counts.
struct StudioCode {
  uint32_t instructions=0;       // without nop, illegal and the trailer's markers
  uint32_t loads=0, stores=0;    // global and local memory messages: with a destination register, and without
  uint32_t other_sends=0;        // thread payload, barrier signal, end of thread
  uint32_t syncs=0, barriers=0;  // waits on sends, and sync.bar
  uint32_t moves=0, dpas=0;      // mov of any form (register shuffling, message setup), and matrix instructions
};
[[nodiscard]] StudioCode count_studio_code(std::string_view assembly);
}
