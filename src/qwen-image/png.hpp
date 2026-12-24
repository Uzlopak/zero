#pragma once
// Minimal RGBA8 PNG encoder: unfiltered rows in stored (uncompressed) deflate blocks.
#include "core/status.hpp"
#include <cstdint>
#include <span>
#include <string>
#include <vector>

namespace zero::qwen_image {
// `rgba` is width*height*4 bytes, top row first.
[[nodiscard]] Result<std::vector<uint8_t>> encode_png(uint32_t width, uint32_t height, std::span<const uint8_t> rgba);
[[nodiscard]] Status write_png(const std::string& path, uint32_t width, uint32_t height, std::span<const uint8_t> rgba);
}
