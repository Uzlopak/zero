#pragma once
#include "core/status.hpp"

#include <cstdint>

namespace zero {
// Host-written before each submission; mirrors Params in shaders/common/sample.cl.
struct SampleParams {
  float inverse_fraction, top_p, draw;
  int32_t inverse_exponent;
};
// Temperature must be positive: zero is the greedy argmax, which needs no draw.
[[nodiscard]] Result<SampleParams> sample_params(double temperature, double top_p, double uniform);
// The sampler kernel scans the vocabulary in chunks of kSampleChunk ids and keeps kSampleBins histogram bins per chunk;
// these are CHUNK and BINS of shaders/common/sample.cl.
inline constexpr uint32_t kSampleChunk = 4096, kSampleBins = 64;
// With temperature 1, this top-p keeps only the best score: greedy selection.
inline constexpr double kGreedyTopP = 1e-30;
}
