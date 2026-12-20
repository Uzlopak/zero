#pragma once
#include "core/status.hpp"
#include "audio/wav.hpp"
#include <stop_token>
#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>
namespace zero::asr {
struct AudioChunk {
  size_t offset, frames, padding;
};
struct RecordingChunk {
  AudioChunk audio;
  size_t end; // Exclusive source position before skipping silent edge windows.
};
[[nodiscard]] Result<RecordingChunk> recording_chunk(const audio::Pcm16View& pcm, size_t offset,
                                                      uint32_t seconds, std::stop_token stop = {});
// Sample-count limits allow boundary behavior to be exercised on short fixtures.
struct ChunkLimits {
  size_t maximum, search, window, minimum;
};
[[nodiscard]] Result<std::vector<AudioChunk>> audio_chunks(std::span<const float> mono, uint32_t sample_rate);
[[nodiscard]] Result<std::vector<AudioChunk>> audio_chunks(std::span<const float> mono, uint32_t sample_rate,
                                                           ChunkLimits limits);
// PCM input remains borrowed; only a bounded boundary search region is converted.
[[nodiscard]] Result<std::vector<AudioChunk>> audio_chunks(const audio::Pcm16View& pcm, std::stop_token stop = {});
[[nodiscard]] Result<std::vector<AudioChunk>> audio_chunks(const audio::Pcm16View& pcm, ChunkLimits limits,
                                                           std::stop_token stop = {});

// Apply long-recording edge silence handling after the reference split.
[[nodiscard]] Result<std::vector<AudioChunk>> inference_chunks(const audio::Pcm16View& pcm,
                                                               std::stop_token stop = {});
[[nodiscard]] Result<std::vector<AudioChunk>> inference_chunks(std::span<const float> mono,
                                                               std::stop_token stop = {});
} // namespace zero::asr
