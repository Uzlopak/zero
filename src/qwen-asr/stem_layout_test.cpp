#include "qwen-asr/stem_layout.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>
#include <limits>

int main() {
  using namespace zero;
  test_require(!asr::stem_layout(0, 100), "empty stem input rejected");
  test_require(!asr::stem_layout(101, 1), "chunk limit checked");
  test_require(!asr::stem_layout(std::numeric_limits<uint32_t>::max(), 1024), "large input checked before allocation");
  for (const auto& [frames, rows] : std::array{
      std::pair{1u,1u}, std::pair{8u,1u}, std::pair{9u,2u}, std::pair{99u,13u},
      std::pair{100u,13u}, std::pair{101u,14u}, std::pair{799u,104u},
      std::pair{800u,104u}, std::pair{801u,105u}}) {
    auto plan = test_value(asr::stem_layout(frames, 16));
    const uint32_t physical = std::min(frames,100u);
    test_require(plan.physical_frames == physical && plan.conv1_width == (physical + 1) / 2 &&
                 plan.conv2_width == (plan.conv1_width + 1) / 2 &&
                 plan.conv3_width == (plan.conv2_width + 1) / 2, "physical widths");
    test_require(plan.output_rows == rows && plan.chunks.size() == (frames + 99) / 100, "chunk and row counts");
    uint32_t seen = 0, row_sum = 0;
    for (const auto& chunk : plan.chunks) {
      test_require(chunk.input_offset == seen && chunk.live_frames >= 1 && chunk.live_frames <= 100, "ordered live chunks");
      test_require(chunk.live_rows == (chunk.live_frames + 7) / 8, "chunk live rows");
      test_require(chunk.conv2_required == std::min(plan.conv2_width, chunk.live_rows * 2) &&
                   chunk.conv1_required == std::min(plan.conv1_width, chunk.conv2_required * 2), "intermediate halo widths");
      seen += chunk.live_frames; row_sum += chunk.live_rows;
    }
    test_require(seen == frames && row_sum == rows, "all frames and rows covered once");
  }
  auto two = test_value(asr::stem_layout(101, 2));
  test_require(two.chunks[1].live_frames == 1 && two.chunks[1].live_rows == 1 &&
               two.chunks[1].conv1_required == 4 && two.chunks[1].conv2_required == 2,
               "padded one-frame tail retains convolution halo");
  auto lone = test_value(asr::stem_layout(1, 1));
  test_require(lone.chunks[0].conv1_required == 1 && lone.chunks[0].conv2_required == 1,
               "lone short chunk uses its physical edge");
}
