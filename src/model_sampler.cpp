#include "model_sampler.hpp"
#include "specialization_ids.hpp"

#include <algorithm>
#include <cmath>

namespace zero {
namespace {
// Matches MODE in inkling_sample.comp.
enum class Pass : uint32_t { initialize, histogram, narrow, mass, choose, pick };
// 31 bits of a non-negative FP32 distance, 6 bits per pass.
constexpr uint32_t kNarrowPasses = 6;
constexpr size_t kStateWords = 16;
uint32_t chunks(uint32_t vocab) { return (vocab + INKLING_SAMPLE_CHUNK - 1) / INKLING_SAMPLE_CHUNK; }
}

Result<SampleParams> sample_params(double temperature, double top_p, double uniform) {
  if (!std::isfinite(temperature) || !(temperature > 0))
    return failure("GPU sampling needs a positive finite temperature");
  if (!(top_p > 0 && top_p <= 1)) return failure("top-p must be in (0, 1]");
  if (!(uniform >= 0 && uniform < 1)) return failure("sampling draw must be in [0, 1)");
  // Keep the reciprocal normalized even when a finite double temperature is
  // outside the FP32 range of the shader.
  int exponent;
  const auto fraction = std::frexp(temperature, &exponent);
  return SampleParams{float(0.5 / fraction), float(top_p),
                      std::min(float(uniform), 0x1.fffffep-1f), 1-exponent};
}

Result<GpuSampler> GpuSampler::create(VkDeviceContext& ctx, uint32_t vocab) {
  if (!vocab || vocab > uint32_t(INT32_MAX) - INKLING_SAMPLE_CHUNK)
    return failure("invalid sampling vocabulary");
  ZERO_ASSIGN(state, kernel_buffer(ctx, kStateWords * sizeof(uint32_t)));
  ZERO_ASSIGN(partials, kernel_buffer(ctx, size_t(chunks(vocab)) * INKLING_SAMPLE_BINS * sizeof(float)));
  return GpuSampler(vocab, std::move(state), std::move(partials));
}

Status GpuSampler::record(KernelBatch& batch, const Buffer& logits, const Buffer& params,
                          const Buffer& output, GpuSampleRow where) const {
  const uint64_t row = where.row, stride = where.stride ? where.stride : vocab_;
  if (row >= INKLING_EXPERT_PREFILL_BATCH || (row && stride < vocab_) ||
      logits.size() < (row * stride + vocab_) * sizeof(float) ||
      params.size() < (row + 1) * sizeof(SampleParams) || output.size() < (row + 1) * sizeof(int32_t) ||
      (where.argmax && where.argmax->size() < (row + 1) * sizeof(int32_t)))
    return failure("invalid sampling buffers");
  const auto spec = [&](Pass pass) {
    return PipelineSpec{where.row + 1, vocab_, uint32_t(stride),
        (where.argmax ? 2u : 1u) | (where.full_distribution ? INKLING_SAMPLE_FULL_DISTRIBUTION : 0u),uint32_t(pass)};
  };
  const std::array<uint32_t, 3> each{chunks(vocab_), 1, 1}, once{1, 1, 1};
  if (where.argmax)
    ZERO_CHECK(batch.add("sample init", "inkling_sample", spec(Pass::initialize), once,
        {{0, logits}, {1, state_, true}, {3, params}, {5, *where.argmax}}));
  else
    ZERO_CHECK(batch.add("sample init", "inkling_sample", spec(Pass::initialize), once,
        {{0, logits}, {1, state_, true}, {3, params}}));
  for (uint32_t pass = 0; !where.full_distribution && pass < kNarrowPasses; ++pass) {
    ZERO_CHECK(batch.add("sample histogram", "inkling_sample", spec(Pass::histogram), each,
        {{0, logits}, {1, state_}, {2, partials_, true}, {3, params}}));
    ZERO_CHECK(batch.add("sample narrow", "inkling_sample", spec(Pass::narrow), once,
        {{1, state_, true}, {2, partials_}, {3, params}}));
  }
  ZERO_CHECK(batch.add("sample mass", "inkling_sample", spec(Pass::mass), each,
      {{0, logits}, {1, state_}, {2, partials_, true}, {3, params}}));
  ZERO_CHECK(batch.add("sample choose", "inkling_sample", spec(Pass::choose), once,
      {{1, state_, true}, {2, partials_}, {3, params}}));
  return batch.add("sample token", "inkling_sample", spec(Pass::pick), once,
      {{0, logits}, {1, state_}, {3, params}, {4, output, true}});
}
}
