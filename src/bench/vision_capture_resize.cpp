// Compare this capture with img_tool::resize from the pinned mtmd source.
#include "qwen-vl/resize.hpp"
#include <charconv>
#include <cstdio>
#include <iostream>
#include <vector>

namespace {
using namespace zero;
using namespace zero::vl;

[[nodiscard]] Result<uint32_t> dimension(const char* text) {
  return parse_number<uint32_t>(text, "dimension");
}

[[nodiscard]] Status run(int argc, char** argv) {
  if (argc != 5) return failure("usage: vision_capture_resize WIDTH HEIGHT OUT_WIDTH OUT_HEIGHT");
  ZERO_ASSIGN(w, dimension(argv[1]));
  ZERO_ASSIGN(h, dimension(argv[2]));
  ZERO_ASSIGN(ow, dimension(argv[3]));
  ZERO_ASSIGN(oh, dimension(argv[4]));
  if (!w || !h || uint64_t(w) * h > 32'000'000) return failure("invalid input size");
  std::vector<uint8_t> rgb(size_t(w) * h * 3);
  for (uint32_t y = 0; y < h; ++y) for (uint32_t x = 0; x < w; ++x) {
    const size_t i = (size_t(y)*w+x)*3;
    rgb[i] = uint8_t(x*71+y*53+19);
    rgb[i+1] = uint8_t(x*13+y*97+127);
    rgb[i+2] = uint8_t(x*199+y*31+3);
  }
  const PixelView input{{ImageFormat::png, w, h}, 3, size_t(w)*3, rgb};
  ResizeWorkspace horizontal, both;
  ZERO_ASSIGN(first, resize_cpu(input, ow, h, horizontal));
  ZERO_ASSIGN(final, resize_cpu(input, ow, oh, both));
  for (uint8_t v : first.pixels) std::printf("%02x", v);
  std::putchar('\n');
  for (uint8_t v : final.pixels) std::printf("%02x", v);
  std::putchar('\n');
  return {};
}
}

int main(int argc, char** argv) {
  auto status = run(argc, argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status ? 0 : 1;
}
