#pragma once
#include "core/status.hpp"
#include <vector>

namespace zero::asr {
struct StemChunk {
  uint32_t input_offset, live_frames, live_rows, conv1_required, conv2_required;
};
struct StemLayout {
  uint32_t physical_frames, conv1_width, conv2_width, conv3_width, output_rows;
  std::vector<StemChunk> chunks;
};
// Physical time dimensions match padding to the longest chunk. Required
// intermediate widths include the halo needed by live third-layer outputs.
[[nodiscard]] Result<StemLayout> stem_layout(uint32_t mel_frames, size_t max_chunks);
}
