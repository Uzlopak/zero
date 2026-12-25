#pragma once
// Pictures among the text encoder's tokens.
#include "core/status.hpp"
#include <array>
#include <cstdint>
#include <span>
#include <vector>

namespace zero::qwen_image {
// One picture as the vision tower gives it: height * width rows of the encoder's width.
struct TextImage {
  uint32_t start{}, height{}, width{};  // the first of its height * width placeholder tokens
  std::vector<float> rows;              // replaces the placeholders' embeddings
  std::vector<std::vector<float>> deep; // DeepStack: deep[i] is added to those tokens after layer i
};
// M-RoPE positions: time, height, width. Text counts on all three; a picture keeps its time, and the text after it goes
// on past its longer side. Pictures must be in order, apart, and inside the tokens.
[[nodiscard]] Result<std::vector<std::array<uint32_t,3>>> text_positions(uint32_t tokens, std::span<const TextImage>);
// The axis that turns pair `pair` of a head: height and width take turns with time in the first 60 pairs.
constexpr uint32_t mrope_axis(uint32_t pair) { return pair<60 ? pair%3 : 0; }
// Whether every picture has rows of this width, for its embedding and each addition, and no more additions than layers.
[[nodiscard]] Status check_images(std::span<const TextImage>, uint32_t hidden, uint32_t layers);
}
