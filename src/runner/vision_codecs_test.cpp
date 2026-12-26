#include "cli/qwen4_prompt.hpp"
#include "core/test_support.hpp"
#include "model/config.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include "qwen-vl/codec_fixtures.hpp"
#include "qwen-vl/decode.hpp"
#include "runner/vision_fixture_rows.hpp"
#include <cstring>
#include <iostream>

namespace {
using namespace zero;

// Materialize an independent opaque RGB control outside the production path.
// A different compressed key forces a second projection even for P6 sources.
ImageBytes control(const vl::PixelView& view) {
  const auto header = "P6\n" + std::to_string(view.header.width) + "\n" +
                      std::to_string(view.header.height) + "\n255\n";
  ImageBytes ppm(header.begin(), header.end());
  ppm.reserve(header.size() + size_t(view.header.width) * view.header.height * 3);
  for (size_t y = 0; y < view.header.height; ++y) {
    for (size_t x = 0; x < view.header.width; ++x) {
      const auto offset = y * view.stride + x * view.channels;
      for (size_t c = 0; c < 3; ++c) ppm.push_back(view.pixels[offset + c]);
    }
  }
  return ppm;
}

void check(const VisionPrompt& a, const VisionPrompt& b) {
  test_require(a.tokens == b.tokens && a.positions == b.positions && a.identity.spans == b.identity.spans,
               "different tokens, positions or grids for identical RGB");
  test_require(!a.embeddings.empty() && a.embeddings.size() == b.embeddings.size() &&
               !std::memcmp(a.embeddings.data(), b.embeddings.data(), a.embeddings.size() * sizeof(float)),
               "projection rows differ");
}
}

int main(int argc, char** argv) {
  test_require(argc == 3, "usage: vision_codecs_test MODEL MMPROJ");
  auto file = test_value(GgufFile::open(argv[1]));
  auto cfg = test_value(Qwen4Config::create(file));
  auto tok = test_value(Tokenizer::create(file));
  auto projector = test_value(Projector::open(argv[2], file, cfg, tok, 2048));
  auto ids = test_value(qwen4_prompt(tok, "Describe the image.", true, 1));
  const std::vector<int32_t> input(ids.begin(), ids.end());
  vl::DecodeWorkspace workspace;
  for (const auto& fixture : vl::fixtures::images) {
    std::cout << fixture.path << std::endl;
    const auto bytes = test_value(vision_fixture(fixture.path));
    const auto rgb = control(test_value(vl::decode_image(bytes, workspace, {fixture.path, fixture.mime})));
    test_require(rgb != bytes, "test requires distinct image keys");
    const auto count = test_value(projector->prepare(input, {&bytes, 1}, false));
    const auto first = readback_vision(test_value(projector->prepare(input, {&bytes, 1}, true)));
    test_require(count.embeddings.empty() && first.positions == count.positions && count.tokens == first.tokens,
                 "count-only image plan differs");
    check(first, readback_vision(test_value(projector->prepare(input, {&rgb, 1}, true))));
    check(first, readback_vision(test_value(projector->prepare(input, {&bytes, 1}, true))));
  }
  for (const char* path : {"tests/vision/animated.webp", "tests/vision/two-frame.gif"}) {
    const auto bytes = test_value(vision_fixture(path));
    for (bool encode : {false, true})
      test_require(!projector->prepare(input, {&bytes, 1}, encode), "accepted an animation");
  }
}
