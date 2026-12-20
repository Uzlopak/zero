#include "qwen-asr/feature_constants.hpp"
#include <bit>
#include <cstdint>

namespace zero::asr {
namespace {
constexpr uint32_t hann_bits[] = {
#include "qwen-asr/hann_bits.inc"
};
struct FilterBit { uint16_t index; uint32_t value; };
constexpr FilterBit mel_bits[] = {
#include "qwen-asr/mel_bits.inc"
};
static_assert(std::size(hann_bits) == 400);
}
std::array<float, 400> hann_window() {
  std::array<float, 400> result{};
  for (size_t i = 0; i < result.size(); ++i) result[i] = std::bit_cast<float>(hann_bits[i]);
  return result;
}
std::vector<float> mel_filters() {
  std::vector<float> result(201 * 128);
  for (const auto& entry : mel_bits) result[entry.index] = std::bit_cast<float>(entry.value);
  return result;
}
}
