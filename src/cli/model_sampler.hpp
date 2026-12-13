#pragma once
#include "core/status.hpp"

#include <cstdint>
#include <type_traits>

namespace zero {
// Host-written before each submission; mirrors Params in shaders/common/sample.cl.
struct SampleParams {
  float inverse_fraction, top_p, draw;
  int32_t inverse_exponent;
};
// verify.cpp copies one into each 16-byte row slot.
static_assert(sizeof(SampleParams)==16 && std::is_trivially_copyable_v<SampleParams>);
// Temperature must be positive: zero is the greedy argmax, which needs no draw.
[[nodiscard]] Result<SampleParams> sample_params(double temperature, double top_p, double uniform);
// The sampler kernel scans the vocabulary in chunks of kSampleChunk ids and keeps kSampleBins histogram bins per chunk;
// these are CHUNK and BINS of shaders/common/sample.cl.
inline constexpr uint32_t kSampleChunk = 4096, kSampleBins = 64;
}
