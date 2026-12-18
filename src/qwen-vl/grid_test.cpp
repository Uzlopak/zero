#include "qwen-vl/grid.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>

namespace {
using namespace zero;
using zero::vl::image_grid;

struct GridCase {
  uint32_t width, height, context;
  VisionGrid expected;
};

void check_grids() {
  // Match mtmd's still-image grid, including the float rounding during growth.
  constexpr GridCase cases[]{
      {80, 128, 1024, {2, 4}},
      {112, 128, 1024, {4, 4}},
      {128, 80, 1024, {4, 2}},
      {128, 112, 1024, {4, 4}},
      {64, 111, 1024, {3, 4}},
      {64, 112, 1024, {2, 4}},
      {64, 145, 1024, {2, 5}},
      {80, 90, 1024, {3, 4}},
      {1, 1, 1024, {3, 3}},
      {32, 6400, 1024, {1, 200}},
      {6400, 32, 1024, {200, 1}},
      {400, 80000, 1024, {2, 452}},
      {80000, 400, 1024, {452, 2}},
      {992, 1024, 4096, {31, 32}},
      {1024, 1024, 4096, {32, 32}},
      {1056, 1024, 4096, {32, 31}},
      {96, 144, 12, {3, 4}},
      {96, 145, 12, {2, 4}},
  };
  for (const auto& test : cases) {
    const auto grid = test_value(image_grid(test.width, test.height, test.context));
    test_require(grid.width == test.expected.width && grid.height == test.expected.height,
                 "grid matches mtmd for " + std::to_string(test.width) + "x" + std::to_string(test.height)
                 + " at context " + std::to_string(test.context));
  }
}

void check_grid_limits() {
  test_require(!image_grid(0, 128, 1024), "zero width");
  test_require(!image_grid(128, 0, 1024), "zero height");
  test_require(!image_grid(128, 128, 0), "zero context");
  test_require(!image_grid(32, 6401, 1024), "portrait aspect exceeds 200:1");
  test_require(!image_grid(6401, 32, 1024), "landscape aspect exceeds 200:1");
  test_require(!image_grid(401, 80000, 1024), "decoded area exceeds 32 million pixels");
  test_require(!image_grid(UINT32_MAX, UINT32_MAX, 1024), "dimension products stay checked");
  test_require(!image_grid(80, 90, 11), "grid after growth exceeds context");
  test_require(!image_grid(32, 6400, 64), "one-cell minimum after shrink exceeds context");
  test_require(!image_grid(6400, 32, 64), "one-cell minimum after shrink exceeds context in landscape");
}

void check_prompt_pad_count() {
  const VisionTokens markers{90, 91, 92};
  constexpr std::array<int32_t, 9> input{1, 90, 91, 92, 2, 90, 91, 92, 3};
  const std::array grids{test_value(image_grid(80, 128, 27)), test_value(image_grid(80, 90, 27))};
  const auto prompt = test_value(vision_prompt(input, markers, grids, 27));
  test_require(prompt.tokens.size() == 27 && std::ranges::count(prompt.tokens, markers.pad) == 20,
               "one image pad per merged cell across the prompt");
  test_require(prompt.identity.spans == std::vector<VisionSpan>{{2, 2, 4}, {13, 3, 4}},
               "pad spans preserve logical grid dimensions");
  test_require(prompt.positions[9] == VisionPosition{2, 5, 3, 8}
               && prompt.positions[24] == VisionPosition{9, 12, 11, 20},
               "pad positions follow row-major cell order");
  test_require(!vision_prompt(input, markers, grids, 26), "text and image pads share the context limit");
}
}

int main() {
  check_grids();
  check_grid_limits();
  check_prompt_pad_count();
}
