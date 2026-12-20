#pragma once
#include "core/status.hpp"
#include <array>
#include <span>

namespace zero::asr {
struct SparseMelFilters {
  std::array<uint32_t, 256> ranges{}; // [128][first_bin, count]
  std::array<float, 128 * 9> taps{};  // [128][9], ascending bins
};
[[nodiscard]] Result<SparseMelFilters> sparse_mel_filters(std::span<const float> dense);
}
