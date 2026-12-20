#include "qwen-asr/features.hpp"

#include <cmath>
#include <limits>
#include <numbers>

namespace zero::asr {
std::vector<float> feature_twiddles() {
  std::vector<float> result(201 * 400 * 2);
  for (size_t bin = 0; bin < 201; ++bin)
    for (size_t i = 0; i < 400; ++i) {
      const double phase = -2.0 * std::numbers::pi_v<double> * double(bin * i) / 400.0;
      result[(i * 201 + bin) * 2] = float(std::cos(phase));
      result[(i * 201 + bin) * 2 + 1] = float(std::sin(phase));
    }
  return result;
}
Status record_features(ZeBatch& batch, const FeatureKernels& k, const FeatureBuffers& b, uint32_t samples) {
  if (samples < 201) return failure("ASR feature reflection requires at least 201 samples");
  const uint32_t frames = samples / 160;
  const uint64_t power_count = uint64_t(frames) * 201, mel_count = uint64_t(frames) * 128;
  if (power_count > std::numeric_limits<uint32_t>::max() || mel_count > std::numeric_limits<uint32_t>::max() ||
      b.wave.size() / 4 < samples || b.hann.size() < 400 * 4 || b.filters.size() < 201 * 128 * 4 ||
      b.twiddles.size() < 201 * 400 * 2 * 4 || b.power.size() / 4 < power_count ||
      b.mel.size() / 4 < mel_count || b.maximum.size() < 4 || b.ranges.size() < 128 * 2 * 4 ||
      b.taps.size() < 128 * 9 * 4 || b.flags.size() / 4 < frames)
    return failure("ASR feature buffers or dimensions are invalid");
  constexpr uint32_t group = 64;
  const auto groups = [](uint32_t count) { return 1 + (count - 1) / group; };
  batch.set_section("asr.stft");
  ZERO_CHECK(batch.add("asr_stft_power", k.power, {1, frames, 1}, {256, 1, 1},
      {b.wave, b.hann, b.twiddles, b.power, ZeArg::u32(samples), ZeArg::u32(frames)}));
  batch.set_section("asr.mel");
  ZERO_CHECK(batch.add("asr_mel_validate", k.validate, {groups(frames), 1, 1}, {group, 1, 1},
      {b.power, b.flags, ZeArg::u32(frames)}));
  ZERO_CHECK(batch.add("asr_mel_log_sparse", k.mel, {1 + (frames - 1) / 8, 128, 1}, {8, 1, 1},
      {b.power, b.filters, b.ranges, b.taps, b.flags, b.mel, ZeArg::u32(frames)}));
  ZERO_CHECK(batch.add("asr_mel_max_vec4", k.maximum, {1, 1, 1}, {256, 1, 1},
      {b.mel, b.maximum, ZeArg::u32(uint32_t(mel_count))}));
  return batch.add("asr_mel_scale", k.scale, {groups(uint32_t(mel_count)), 1, 1}, {group, 1, 1},
      {b.mel, b.maximum, ZeArg::u32(uint32_t(mel_count))});
}
}
