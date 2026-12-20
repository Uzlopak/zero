// Diagnostic: compare pinned Wuffs previews to the original JavaScript PNGs.
#include "qwen-vl/decode.hpp"
#include "core/test_support.hpp"
#include <array>
#include <cstdio>
#include <fstream>
#include <iterator>
#include <vector>

int main() {
  using namespace zero;
  using namespace zero::vl;
  constexpr std::array names{
      "1QcSHQRnh493V4dIh4eXh1h4kJUI", "2IqDBQQnxnj0JoLYdM3f8ahpuDeHiHdwZw",
      "2fcZFIB3iId_h3iJh4aIYJ2V8g", "3OcRJYB4d3h_iIeHeEh3eIhw-j3A",
      "3PcNNYSFeXh_d3eld0iHZoZgVwh2", "HBkSHYSIeHiPiHh8eJd4eTN0EEQG",
      "IQgSLYZ6iHePh4h1eFeHh4dwgwg3", "VggKDYAW6lZvdYd6d2iZh_p4GE_k",
      "YJqGPQw7sFlslqhFafSE-Q6oJ1h2iHB2Rw"};
  DecodeWorkspace actual_workspace, reference_workspace;
  size_t total = 0;
  for (const auto* name : names) {
    const auto base = std::string("tests/vision/extra-formats/thumbhash/") + name;
    std::ifstream compressed_file(base + ".th", std::ios::binary);
    std::ifstream reference_file(base + ".png", std::ios::binary);
    test_require(bool(compressed_file) && bool(reference_file), "open ThumbHash reference pair");
    const std::vector<uint8_t> compressed((std::istreambuf_iterator<char>(compressed_file)), {});
    const std::vector<uint8_t> reference((std::istreambuf_iterator<char>(reference_file)), {});
    const auto actual = test_value(decode_image(compressed, actual_workspace));
    const auto expected = test_value(decode_image(reference, reference_workspace));
    test_require(actual.header.width == expected.header.width && actual.header.height == expected.header.height,
                 "ThumbHash reference preview dimensions");
    size_t errors = 0;
    for (size_t i = 0; i < size_t(actual.header.width) * actual.header.height; ++i) {
      for (size_t c = 0; c < 4; ++c) {
        const auto a = c == 3 && actual.channels == 3 ? 255 : actual.pixels[i * actual.channels + c];
        const auto e = c == 3 && expected.channels == 3 ? 255 : expected.pixels[i * expected.channels + c];
        if (a == e) continue;
        if (errors < 3) std::fprintf(stderr, "%s pixel=%zu channel=%zu actual=%u expected=%u\n", name, i, c, a, e);
        ++errors;
      }
    }
    std::fprintf(stderr, "%s total differing components=%zu\n", name, errors);
    total += errors;
  }
  return total ? 1 : 0;
}
