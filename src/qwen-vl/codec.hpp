#pragma once
#include "qwen-vl/image_format.hpp"
#include <wuffs-v0.4.c>

namespace zero::vl {
// Carries the parsed header and decoder state into the pixel pass.
struct ImageSource {
  ImageHeader header;
  std::string_view name;
  wuffs_base__image_decoder::unique_ptr decoder;
  wuffs_base__io_buffer input;
  wuffs_base__image_config config;
};

[[nodiscard]] wuffs_base__image_decoder::unique_ptr webp_decoder();
[[nodiscard]] Result<ImageSource> read_image_source(std::span<const uint8_t> bytes, ImageLabels labels);
}
