#include "qwen-asr/mel_sparse.hpp"
#include <bit>

namespace zero::asr {
Result<SparseMelFilters> sparse_mel_filters(std::span<const float> dense) {
  if (dense.size() != 201 * 128) return failure("invalid mel filter shape");
  SparseMelFilters result;
  for (size_t channel = 0; channel < 128; ++channel) {
    size_t first = 201, last = 0;
    for (size_t bin = 0; bin < 201; ++bin) {
      const auto bits = std::bit_cast<uint32_t>(dense[bin * 128 + channel]);
      if ((bits & 0x7f800000u) == 0x7f800000u || ((bits & 0x80000000u) && (bits & 0x7fffffffu)))
        return failure("mel filters must be finite and nonnegative");
      if ((bits & 0x7fffffffu) != 0) {
        if (first == 201) first = bin;
        last = bin;
      }
    }
    if (first == 201 || last - first + 1 > 9) return failure("unexpected mel filter support");
    const size_t count = last - first + 1;
    result.ranges[channel * 2] = static_cast<uint32_t>(first);
    result.ranges[channel * 2 + 1] = static_cast<uint32_t>(count);
    for (size_t i = 0; i < count; ++i) result.taps[channel * 9 + i] = dense[(first + i) * 128 + channel];
  }
  return result;
}
}
