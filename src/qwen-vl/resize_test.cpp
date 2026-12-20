#include "qwen-vl/resize.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>

namespace {
using namespace zero;
using namespace zero::vl;

void check_resize() {
  ResizeWorkspace workspace;
  constexpr std::array<uint8_t, 8> rgba{0, 40, 255, 7, 255, 60, 0, 99};
  const PixelView input{{ImageFormat::png, 2, 1}, 4, 8, rgba};
  const auto result = test_value(resize_cpu(input, 1, 1, workspace));
  constexpr std::array<uint8_t, 3> expected{128, 50, 128};
  test_require(result.header.width == 1 && result.header.height == 1 && result.channels == 3,
               "resize publishes packed RGB dimensions");
  test_require(std::ranges::equal(result.pixels, expected), "horizontal fixed-point rounding and alpha removal");

  constexpr std::array<uint8_t, 6> rgb{0, 40, 255, 255, 60, 0};
  const PixelView vertical{{ImageFormat::png, 1, 2}, 3, 3, rgb};
  const auto result_vertical = test_value(resize_cpu(vertical, 1, 1, workspace));
  test_require(std::ranges::equal(result_vertical.pixels, expected), "vertical fixed-point rounding");
  std::array<uint8_t,3> borrowed{};
  ResizeWorkspace pinned_output;
  test_ok(pinned_output.output.borrow(borrowed));
  const auto pinned_result = test_value(resize_cpu(vertical,1,1,pinned_output));
  test_require(pinned_result.pixels.data() == borrowed.data() && borrowed == expected,
               "CPU resize can write directly into borrowed upload storage");
  test_require(!resize_cpu(input, 0, 1, workspace), "reject zero target width");
  test_require(!resize_cpu(PixelView{{ImageFormat::png, 2, 1}, 4, 7, rgba}, 1, 1, workspace),
               "reject insufficient input stride");
  test_require(!resize_cpu(PixelView{{ImageFormat::png, 2, 1}, 4, 8, std::span(rgba).first(7)}, 1, 1, workspace),
               "reject truncated input");
  const auto unchanged = test_value(resize_cpu(input, 2, 1, workspace));
  constexpr std::array<uint8_t, 6> without_alpha{0, 40, 255, 255, 60, 0};
  test_require(std::ranges::equal(unchanged.pixels, without_alpha), "unchanged RGBA becomes packed RGB");
  test_require(!resize_cpu(unchanged, 4, 2, workspace), "reject input aliasing resize workspace");
  test_require(!resize_cpu(input, 65537, 1, workspace), "reject target axis beyond mtmd limit");
  test_require(!resize_cpu(PixelView{{ImageFormat::png, 2, 1}, 2, 8, rgba}, 1, 1, workspace),
               "reject unsupported channel count");
  ResizeWorkspace horizontal_only, vertical_only, identity_only;
  test_value(resize_cpu(input,1,1,horizontal_only));
  test_require(horizontal_only.horizontal.capacity() == 0, "horizontal-only resize needs no intermediate");
  test_value(resize_cpu(vertical,1,1,vertical_only));
  test_require(vertical_only.horizontal.capacity() == 0, "vertical-only resize needs no intermediate");
  test_value(resize_cpu(input,2,1,identity_only));
  test_require(identity_only.horizontal.capacity() == 0, "RGBA identity needs no intermediate");
  constexpr std::array<uint8_t, 9> padded{1, 2, 3, 0xee, 0xee, 0xee, 4, 5, 6};
  const PixelView padded_view{{ImageFormat::png, 1, 2}, 3, 6, padded};
  const auto padded_result = test_value(resize_cpu(padded_view, 1, 2, workspace));
  constexpr std::array<uint8_t, 6> packed{1, 2, 3, 4, 5, 6};
  test_require(std::ranges::equal(padded_result.pixels, packed), "input row padding is skipped");
}

void check_mtmd_two_pass() {
  std::array<uint8_t, 5 * 4 * 3> input{};
  for (int y = 0; y < 4; ++y) for (int x = 0; x < 5; ++x) {
    const size_t i = size_t(y * 5 + x) * 3;
    input[i] = uint8_t(x * 71 + y * 53 + 19);
    input[i + 1] = uint8_t(x * 13 + y * 97 + 127);
    input[i + 2] = uint8_t(x * 199 + y * 31 + 3);
  }
  // Captured from mtmd img_tool::resize, with the passes invoked separately.
  constexpr std::array<uint8_t, 36> horizontal{
      0x2c,0x84,0x59,0xab,0x99,0x9b,0x80,0xae,0x33,0x69,0xec,0x78,
      0xa0,0xc4,0xba,0x43,0x08,0x52,0x9e,0x46,0x25,0x41,0x5b,0x99,
      0x78,0x70,0x79,0xd3,0xa7,0x44,0x76,0xbc,0xb8,0xad,0xd1,0x98};
  constexpr std::array<uint8_t, 18> final{
      0x4f,0xab,0x62,0x9b,0xa4,0xa8,0x61,0x59,0x46,
      0xb4,0x84,0x3b,0x61,0x92,0xab,0x8a,0x8e,0x85};
  const PixelView view{{ImageFormat::png, 5, 4}, 3, 15, input};
  ResizeWorkspace one_pass, two_pass;
  const auto middle = test_value(resize_cpu(view, 3, 4, one_pass));
  test_require(std::ranges::equal(middle.pixels, horizontal), "horizontal bytes match mtmd");
  const auto output = test_value(resize_cpu(view, 3, 2, two_pass));
  test_require(std::ranges::equal(output.pixels, final), "two-pass bytes match mtmd");
}

void check_coefficients() {
  ResizeWorkspace workspace;
  const auto plan = test_value(resize_coefficients(2, 1, workspace));
  test_require(plan.stride == 9, "downsampling support widens the coefficient stride");
  test_require(plan.bounds.size() == 2 && plan.bounds[0] == 0 && plan.bounds[1] == 2,
               "tap range is in input pixels");
  test_require(plan.weights[0] == (1 << 21) && plan.weights[1] == (1 << 21),
               "coefficient units are signed 22-bit fixed point");
  test_require(!resize_coefficients(0, 1, workspace), "reject zero coefficient source");
  test_require(!resize_coefficients(1, 0, workspace), "reject zero coefficient target");
  test_require(test_value(resize_plan_bytes(2,1)) == 11*sizeof(int32_t), "one allocation holds bounds and taps");
  test_require(!resize_plan_bytes(0,1) && !resize_plan_bytes(1,65537), "validate before sizing");
  alignas(int32_t) std::array<uint8_t, 44> memory{};
  ResizeWorkspace direct;
  test_ok(direct.bounds.borrow(std::span(memory).first(8)));
  test_ok(direct.weights.borrow(std::span(memory).subspan(8)));
  const auto pinned = test_value(resize_coefficients(2,1,direct));
  test_require(std::ranges::equal(pinned.bounds,plan.bounds) && std::ranges::equal(pinned.weights,plan.weights),
               "generate coefficients directly into adjacent borrowed spans");
  test_ok(direct.weights.borrow(std::span(memory).subspan(7)));
  test_require(!resize_coefficients(2,1,direct), "reject unaligned borrowed coefficient storage");
}
}

int main() { check_resize(); check_mtmd_two_pass(); check_coefficients(); }
