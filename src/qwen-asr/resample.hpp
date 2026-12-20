#pragma once
#include "audio/wav.hpp"
#include "core/status.hpp"
#include <vector>
#include <span>

namespace zero::asr {
// Writes into a caller-owned buffer; only the required ceil-length prefix is touched.
[[nodiscard]] Status resample_pcm16_into(const audio::Pcm16View& input, std::span<float> output,
                                         size_t block_frames = 4096);
// Converts a borrowed PCM16 view to normalized 16 kHz mono. The output cap is
// checked before allocating; block_frames bounds the temporary downmix buffer.
// This optional module requires externally supplied libsoxr; the 16 kHz GPU
// input path does not use it.
[[nodiscard]] Result<std::vector<float>> resample_pcm16(const audio::Pcm16View& input,
                                                        size_t max_output_samples,
                                                        size_t block_frames = 4096);
}
