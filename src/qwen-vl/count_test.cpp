#include "qwen-vl/count.hpp"
#include "qwen-vl/extended_webp_fixture.hpp"
#include "core/test_support.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include <algorithm>

int main(int argc, char** argv) {
  using namespace zero;
  using namespace zero::vl;
  const std::string directory = std::string(argc > 1 ? argv[1] : "tests/vision") + "/";
  const auto path = directory + "rgb-pattern.png";
  auto bytes = test_value(vision_fixture(path.c_str()));
  DecodeWorkspace ws;
  const auto grid = test_value(count_image(bytes, 1024, ws));
  test_require(grid.width == 4 && grid.height == 2, "count uses the mtmd grid");
  test_require(!count_image(std::span(bytes).first(bytes.size() - 8), 1024, ws),
               "count validates complete compressed data");
  test_require(!count_image(bytes, 0, ws), "count validates context");
  test_require(!count_image(bytes, 7, ws), "count rejects grids exceeding context");
  auto corrupt = bytes;
  std::ranges::fill(corrupt, uint8_t{0});
  test_require(!count_image(corrupt, 1024, ws), "count rejects corrupt signatures");
  const auto animated_path = directory + "two-frame.gif";
  const auto animated = test_value(vision_fixture(animated_path.c_str()));
  test_require(!count_image(animated, 1024, ws), "count rejects animated GIFs on cache misses");
  for (const char* name : {"still-lossless.webp", "extra-formats/rgb-2x1.bmp",
                           "extra-formats/rgb-rle.tga", "extra-formats/endpoints-16.pgm",
                           "extra-formats/unhinted-alpha.qoi", "extra-formats/pattern-640x480.wbmp",
                           "extra-formats/alpha-cropped.pkm", "extra-formats/bricks-color.c3q2.handsum",
                           "extra-formats/pattern-640x480.nie", "extra-formats/upstream.thumbhash"}) {
    const auto file = directory + name;
    const auto fixture = test_value(vision_fixture(file.c_str()));
    const auto header = test_value(inspect_image(fixture, {name, {}}));
    const auto expected = test_value(image_grid(header.width, header.height, 1024));
    const auto actual = test_value(count_image(fixture, 1024, ws, {name, {}}));
    test_require(actual.width == expected.width && actual.height == expected.height, "count uses decoded preview dimensions");
    test_require(!count_image(fixture, 1024, ws, {name, "image/png"}), "count rechecks conflicting MIME on reuse");
  }
  const auto extended = test_value(count_image(test_fixture::extended_lossless_webp, 1024, ws));
  const auto expected = test_value(image_grid(2, 1, 1024));
  test_require(extended.width == expected.width && extended.height == expected.height, "count validates VP8X with VP8L");
  const auto webp_path = directory + "animated.webp";
  test_require(!count_image(test_value(vision_fixture(webp_path.c_str())), 1024, ws), "count rejects animated WebP");
}
