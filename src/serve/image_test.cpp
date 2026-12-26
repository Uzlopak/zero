#include "serve/request.hpp"
#include "core/test_support.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include "qwen-vl/codec_fixtures.hpp"
#include "qwen-vl/count.hpp"

namespace {
std::string url(std::string_view mime, const zero::ImageBytes& bytes) {
  constexpr std::string_view alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  std::string data;
  uint32_t bits = 0, n = 0;
  for (auto byte : bytes) {
    bits = (bits << 8) | byte;
    n += 8;
    while (n >= 6) {
      n -= 6;
      data += alphabet[(bits >> n) & 63];
    }
  }
  if (n) data += alphabet[(bits << (6 - n)) & 63];
  while (data.size() % 4) data += '=';
  return "data:" + std::string(mime) + ";base64," + data;
}
}

int main() {
  using namespace zero;
  using namespace zero::serve;
  vl::DecodeWorkspace workspace;
  for (const auto& [path, mime] : vl::fixtures::images) {
    const auto bytes = test_value(vision_fixture(path));
    const auto good = url(mime, bytes);
    const auto wrong = url(mime == "image/png" ? "image/webp" : "image/png", bytes);
    test_require(!image_data_url(wrong), "wrong MIME before a valid request");
    auto parsed = test_value(image_data_url(good));
    test_require(parsed == bytes, "data URL preserves the compressed bytes");
    test_require(bool(vl::count_image(parsed, 1024, workspace, {path, mime})), "count accepts the original file");
    test_require(!image_data_url(wrong), "wrong MIME after a valid request");
    test_require(!image_data_url(url("image/unknown", bytes)), "unsupported MIME type");
    test_require(!vl::inspect_image(parsed, {"bad.jpg", mime}), "wrong CLI extension");
  }
  for (const auto& [path, mime] : {vl::fixtures::StillImage{"tests/vision/two-frame.gif","image/gif"},
                                   vl::fixtures::StillImage{"tests/vision/animated.webp","image/webp"}}) {
    const auto bytes = test_value(vision_fixture(path));
    const auto parsed = image_data_url(url(mime, bytes));
    test_require(!parsed || !vl::count_image(*parsed, 1024, workspace), "animated input reached count");
  }
  for (auto invalid : {"data:;base64,AAAA", "data:image/webp;,AAAA", "data:image/webp;base64,",
                       "data:image/webp;base64,AAAA", "data:image/png;base64,AB==", "http://host/example.webp"})
    test_require(!image_data_url(invalid), "malformed image URL");
}
