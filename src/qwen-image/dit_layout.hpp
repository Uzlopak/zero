#pragma once
// The DiT's prefix: the text's rows with the reference pictures' latents in their places.
#include "core/status.hpp"
#include <array>
#include <cstdint>
#include <span>
#include <vector>

namespace zero::qwen_image {
// A reference picture: its latent size, and where its height * width / 4 rows of the text encoder begin. The latent's
// height * width tokens take their place.
struct DitImage { uint32_t start{}, height{}, width{}; };
struct DitLayout {
  std::vector<std::array<float,3>> positions;  // sequence, row, column of every prefix token
  std::vector<uint32_t> visible;               // a token sees the keys [0, visible): a picture sees itself whole
  std::vector<uint32_t> source;                // a text token's encoder row; a picture token's place among all picture tokens
  std::vector<uint8_t> picture;                // whether a token belongs to a picture
  uint32_t next{};                             // sequence coordinate of the picture to generate
  uint32_t tokens() const { return static_cast<uint32_t>(positions.size()); }
};
// Rows and columns are centred; everything after a picture starts past its longer side. Pictures in order, apart.
[[nodiscard]] Result<DitLayout> dit_layout(uint32_t text_rows, std::span<const DitImage>);
void append_picture(std::vector<std::array<float,3>>& positions, uint32_t sequence, uint32_t height, uint32_t width);
}
