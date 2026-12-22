#pragma once
#include <cstdint>
#include <vector>

namespace zero {
// How far float results are from the truth: a reference computed in double and rounded once.
struct StudioAccuracy {
  uint64_t max_ulp=0;  // largest distance in float steps
  uint64_t off=0;      // values that are not the truth
  uint64_t closer=0;   // values nearer the truth than the CPU float reference is
  uint64_t farther=0;  // values farther from it
};
[[nodiscard]] StudioAccuracy studio_accuracy(const std::vector<char>& got, const std::vector<char>& cpu,
                                             const std::vector<char>& truth);
}
