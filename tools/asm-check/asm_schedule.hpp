#pragma once
#include <cstdint>
#include <vector>

namespace zero {
// One instruction of a straight stretch, times in tenths of a clock: `gap` until the thread can issue the next one, `latency`
// until its result can be read. The registers it reads and writes are sorted or not, as byte addresses.
struct AsmStep {
  uint32_t latency=0, gap=0;
  std::vector<uint32_t> reads, writes;
};
// Until the last result of the stretch is there: in the order written, and with the instructions reordered so that none
// passes one whose registers it shares, other than two that only read them. A thread alone on its EU.
struct AsmScheduled { uint32_t written=0, moved=0; };
// `order`, where given, gets the steps' indices in the reordered sequence.
[[nodiscard]] AsmScheduled asm_schedule(const std::vector<AsmStep>& steps, std::vector<uint32_t>* order=nullptr);
}
