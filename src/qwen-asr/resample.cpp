#include "qwen-asr/resample.hpp"

#include <soxr.h>

#include <algorithm>
#include <bit>
#include <cmath>
#include <limits>
#include <string>

namespace zero::asr {
namespace {
struct SoxrOwner {
  SoxrOwner() = default;
  SoxrOwner(const SoxrOwner&) = delete;
  SoxrOwner& operator=(const SoxrOwner&) = delete;
  soxr_t value = nullptr;
  ~SoxrOwner() { if (value) soxr_delete(value); }
};
[[nodiscard]] Status soxr_status(soxr_error_t error) {
  if (error) return failure(std::string("ASR resampler: ") + error, ErrorCode::validation);
  return {};
}
int16_t sample_at(std::span<const uint8_t> bytes, size_t index) {
  const size_t offset = index * 2;
  const uint16_t bits = uint16_t(bytes[offset]) | uint16_t(uint16_t(bytes[offset + 1]) << 8);
  return std::bit_cast<int16_t>(bits);
}
}
Status resample_pcm16_into(const audio::Pcm16View& input, std::span<float> output, size_t block_frames) {
  if (input.sample_rate < 8000 || input.sample_rate > 192000 ||
      (input.channels != 1 && input.channels != 2) || input.stride != input.channels * 2 ||
      !input.frames || !block_frames || size_t(input.frames) > input.bytes.size() / input.stride ||
      size_t(input.frames) * input.stride != input.bytes.size())
    return failure("invalid PCM16 resampling input", ErrorCode::validation);
  const uint64_t count64 = (uint64_t(input.frames) * 16000 + input.sample_rate - 1) / input.sample_rate;
  if (count64 > output.size() || count64 > std::numeric_limits<size_t>::max() / sizeof(float))
    return failure("resampled PCM exceeds output limit", ErrorCode::validation);
  const size_t count = static_cast<size_t>(count64);
  output=output.first(count);
  const uintptr_t src=reinterpret_cast<uintptr_t>(input.bytes.data());
  const uintptr_t dst=reinterpret_cast<uintptr_t>(output.data());
  if(src<=dst ? dst-src<input.bytes.size() : src-dst<output.size_bytes())
    return failure("PCM input and output overlap",ErrorCode::validation);
  std::fill(output.begin(),output.end(),0.f);
  std::vector<float> mono(std::min<size_t>(block_frames, input.frames));
  SoxrOwner state;
  if (input.sample_rate != 16000) {
    soxr_error_t error = nullptr;
    state.value = soxr_create(input.sample_rate, 16000, 1, &error, nullptr, nullptr, nullptr);
    ZERO_CHECK(soxr_status(error));
    if (!state.value) return failure("ASR resampler initialization failed", ErrorCode::validation);
  }
  size_t produced = 0;
  for (size_t start = 0; start < input.frames;) {
    const size_t take = std::min(mono.size(), size_t(input.frames) - start);
    for (size_t i = 0; i < take; ++i) {
      const size_t index = (start + i) * input.channels;
      int32_t sum = sample_at(input.bytes, index);
      if (input.channels == 2) sum += sample_at(input.bytes, index + 1);
      mono[i] = float(sum) * (input.channels == 2 ? (1.f / 65536.f) : (1.f / 32768.f));
    }
    if (!state.value) {
      std::copy_n(mono.data(), take, output.data() + produced);
      produced += take;
    } else {
      size_t consumed = 0;
      while (consumed < take) {
        size_t used = 0, written = 0;
        ZERO_CHECK(soxr_status(soxr_process(state.value, mono.data() + consumed, take - consumed, &used,
                                             output.data() + produced, count - produced, &written)));
        if (!used && !written) return failure("ASR resampler made no progress", ErrorCode::validation);
        consumed += used; produced += written;
      }
    }
    start += take;
  }
  if (state.value) while (produced < count) {
    size_t written = 0;
    ZERO_CHECK(soxr_status(soxr_process(state.value, nullptr, 0, nullptr, output.data() + produced,
                                         count - produced, &written)));
    produced += written;
    if (!written) break;
  }
  float peak = 0.f;
  for (float value : output) {
    if (!std::isfinite(value)) return failure("ASR resampler produced nonfinite PCM", ErrorCode::validation);
    peak = std::max(peak, std::abs(value));
  }
  for (float& value : output) {
    if (peak > 1.f) value /= peak;
    value = std::clamp(value, -1.f, 1.f);
  }
  return {};
}
Result<std::vector<float>> resample_pcm16(const audio::Pcm16View& input, size_t max_output_samples,
                                          size_t block_frames) {
  if(input.sample_rate<8000 || input.sample_rate>192000 || !input.frames || !block_frames ||
     (input.channels!=1 && input.channels!=2) || input.stride!=input.channels*2 ||
     size_t(input.frames)>input.bytes.size()/input.stride || size_t(input.frames)*input.stride!=input.bytes.size())
    return failure("invalid PCM16 resampling input",ErrorCode::validation);
  const uint64_t count=(uint64_t(input.frames)*16000+input.sample_rate-1)/input.sample_rate;
  if(count>max_output_samples || count>std::numeric_limits<size_t>::max()/sizeof(float))
    return failure("resampled PCM exceeds output limit",ErrorCode::validation);
  std::vector<float> output(static_cast<size_t>(count));
  ZERO_CHECK(resample_pcm16_into(input,output,block_frames));
  return output;
}
}
