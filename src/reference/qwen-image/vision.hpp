#pragma once
// FP32 CPU reference of the Qwen3-VL vision tower of an mmproj GGUF: 16-pixel patches, 27 blocks over them, and a merger
// that turns 2x2 patches into one row of the text encoder, for the last block and for the DeepStack blocks.
#include "core/status.hpp"
#include "format/gguf.hpp"
#include <cstdint>
#include <span>
#include <vector>

namespace zero::qwen_image {
struct VisionRows {
  std::vector<float> rows;               // [height / 32 * width / 32][text width]
  std::vector<std::vector<float>> deep;  // the same shape, one per DeepStack block
};
// `rgb` is interleaved, both sides multiples of 32. `file` holds the whole GGUF.
// `half_pixels` rounds the pixels to FP16, as the GPU and llama.cpp do. That alone moves the rows by about 2.7e-2.
[[nodiscard]] Result<VisionRows> encode_vision(std::span<const GgufTensor>, std::span<const uint8_t> file,
    std::span<const uint32_t> deep_blocks, std::span<const uint8_t> rgb, uint32_t height, uint32_t width,
    bool half_pixels=false);
}
