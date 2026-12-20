#include "qwen-asr/stem_layout.hpp"
#include <algorithm>

namespace zero::asr {
Result<StemLayout> stem_layout(uint32_t mel_frames, size_t max_chunks) {
  if (!mel_frames) return failure("ASR convolution requires live mel frames", ErrorCode::validation);
  const uint32_t chunks = mel_frames / 100 + (mel_frames % 100 != 0);
  if (chunks > max_chunks) return failure("ASR convolution exceeds chunk limit", ErrorCode::validation);
  const uint32_t physical = std::min(mel_frames, 100u);
  const uint32_t width1 = (physical + 1) / 2;
  const uint32_t width2 = (width1 + 1) / 2;
  const uint32_t width3 = (width2 + 1) / 2;
  StemLayout result{physical, width1, width2, width3, 0, {}};
  result.chunks.reserve(chunks);
  for (uint32_t i = 0; i < chunks; ++i) {
    const uint32_t offset = i * 100;
    const uint32_t live = std::min(mel_frames - offset, 100u);
    const uint32_t rows = (live + 7) / 8;
    const uint32_t required2 = std::min(width2, 2 * rows);
    const uint32_t required1 = std::min(width1, 2 * required2);
    result.chunks.push_back({offset, live, rows, required1, required2});
    result.output_rows += rows;
  }
  return result;
}
}
