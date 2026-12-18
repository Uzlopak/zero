#include "qwen-vl/decode.hpp"
#include "core/test_support.hpp"
#include "model/vision_fixtures.hpp"
#include <algorithm>
#include <array>

namespace {
using namespace zero;
using namespace zero::vl;
using enum ImageFormat;

constexpr std::array<uint8_t, 6> kRgb{10, 20, 30, 40, 50, 60};
constexpr std::array<uint8_t, 8> kRgbWithAlpha{10, 20, 30, 255, 40, 50, 60, 255};
constexpr std::array<uint8_t, 12> kAlpha{200, 100, 50, 0, 200, 100, 50, 128, 200, 100, 50, 255};

ImageBytes fixture(std::string_view directory, std::string_view name) {
  const auto path = std::string(directory) + '/' + std::string(name);
  return test_value(vision_fixture(path.c_str()));
}

void check_layout(const PixelView& view, ImageHeader header, uint32_t channels) {
  test_require(view.header == header, "decoded image format and dimensions");
  if (view.channels != channels) {
    const auto it = std::ranges::find(image_formats(), header.format, &ImageFormatInfo::format);
    const auto name = it == image_formats().end() ? std::string_view{"unknown"} : it->name;
    test_require(false, std::string(name) + " " + std::to_string(header.width) + "x" +
                 std::to_string(header.height) + ": expected " + std::to_string(channels) +
                 " channels, decoded " + std::to_string(view.channels));
  }
  test_require(view.stride == size_t(header.width) * channels, "packed row stride");
  test_require(view.pixels.size() == view.stride * header.height, "decoded pixel span");
}

void check_pixels(const PixelView& view, ImageHeader header, uint32_t channels,
                  std::span<const uint8_t> expected, std::string_view name) {
  check_layout(view, header, channels);
  test_require(std::ranges::equal(view.pixels, expected), name);
}

void check_png(std::string_view directory, DecodeWorkspace& workspace) {
  const auto rgb = fixture(directory, "rgb-pattern.png");
  const auto transparent = fixture(directory, "alpha-pattern.png");
  test_require(!decode_image(rgb, workspace, {.filename = "x.jpg", .mime_type = "image/png"}), "cold PNG filename mismatch");
  check_pixels(test_value(decode_image(rgb, workspace, {.filename = "x.png", .mime_type = "image/png"})),
               {png, 2, 1}, 3, kRgb, "opaque PNG has the mtmd RGB order");
  test_require(!decode_image(rgb, workspace, {.filename = "x.png", .mime_type = "image/jpeg"}), "PNG MIME mismatch after decode");
  check_pixels(test_value(decode_image(transparent, workspace)), {png, 3, 1}, 4, kAlpha, "PNG retains straight RGB and alpha");

  const auto red = fixture(directory, "red.png");
  const auto blue = fixture(directory, "blue.png");
  const auto red_view = test_value(decode_image(red, workspace));
  check_layout(red_view, {png, 128, 128}, 3);
  const auto* buffer = red_view.pixels.data();
  constexpr std::array<uint8_t, 3> red_rgb{255, 0, 0}, blue_rgb{0, 0, 255};
  for (size_t i = 0; i < red_view.pixels.size(); i += red_rgb.size())
    test_require(std::ranges::equal(red_view.pixels.subspan(i, 3), red_rgb), "red PNG RGB bytes");
  const auto blue_view = test_value(decode_image(blue, workspace));
  check_layout(blue_view, {png, 128, 128}, 3);
  test_require(blue_view.pixels.data() == buffer, "same-size decode reuses the caller's pixel allocation");
  for (size_t i = 0; i < blue_view.pixels.size(); i += blue_rgb.size())
    test_require(std::ranges::equal(blue_view.pixels.subspan(i, 3), blue_rgb), "blue PNG RGB bytes");
  check_pixels(test_value(decode_image(rgb, workspace)), {png, 2, 1}, 3, kRgb, "small decode after large decode");

  const auto bytes = std::span(rgb);
  test_require(!decode_image(bytes.first(24), workspace), "truncated PNG header");
  test_require(inspect_image(bytes.first(47)).has_value(), "PNG truncation reaches the compressed body");
  test_require(!decode_image(bytes.first(47), workspace), "truncated PNG body");
  test_require(!decode_image(bytes.first(rgb.size() - 12), workspace), "missing PNG IEND");
  auto corrupt = rgb;
  corrupt.back() ^= 1;
  test_require(!decode_image(corrupt, workspace), "invalid PNG IEND checksum");
  const auto animated_png = decode_image(fixture(directory, "animated.png"), workspace);
  test_require(!animated_png && animated_png.error().code == ErrorCode::unsupported, "animated PNG is rejected");
}

void check_jpeg(std::string_view directory, DecodeWorkspace& workspace) {
  for (const auto* name : {"baseline-gray.jpeg", "progressive-exif-gray.jpeg"}) {
    const auto input = fixture(directory, name);
    const auto view = test_value(decode_image(input, workspace));
    check_layout(view, {jpeg, 16, 8}, 3);
    for (size_t i = 0; i < view.pixels.size(); ++i)
      test_require(view.pixels[i] == ((i / 3) % 16 < 8 ? 32 : 224), "JPEG grayscale RGB and raw EXIF orientation");
    test_require(!decode_image(std::span(input).first(input.size() - 7), workspace), "truncated JPEG scan or marker");
  }
}

void check_gif(std::string_view directory, DecodeWorkspace& workspace) {
  constexpr std::array<uint8_t, 6> red_blue{255, 0, 0, 0, 0, 255};
  const auto still = fixture(directory, "single-frame.gif");
  check_pixels(test_value(decode_image(still, workspace)), {gif, 2, 1}, 3, red_blue, "single-frame palette GIF");
  const auto interlaced = test_value(decode_image(fixture(directory, "interlaced-frame.gif"), workspace));
  check_layout(interlaced, {gif, 16, 16}, 3);
  for (size_t y = 0; y < 16; ++y) {
    const auto expected = std::span(red_blue).subspan(3 * (y % 2), 3);
    for (size_t x = 0; x < 16; ++x)
      test_require(std::ranges::equal(interlaced.pixels.subspan(y * interlaced.stride + x * 3, 3), expected),
                   "interlaced GIF row order");
  }
  const auto offset = fixture(directory, "offset-frame.gif");
  std::array<uint8_t, 36> offset_pixels{};
  offset_pixels[18] = 255;
  offset_pixels[19] = 255;
  std::ranges::fill(workspace.pixels, uint8_t{0xff});
  check_pixels(test_value(decode_image(offset, workspace)), {gif, 3, 3}, 4, offset_pixels, "offset GIF clears uncovered canvas");

  const auto animated = fixture(directory, "two-frame.gif");
  const auto multi = decode_image(animated, workspace);
  test_require(!multi && multi.error().code == ErrorCode::unsupported &&
               multi.error().message.find("animated GIF") != std::string::npos, "second GIF frame is rejected");
  test_require(!decode_image(std::span(still).first(still.size() - 4), workspace), "truncated GIF LZW data");
  test_require(!decode_image(std::span(still).first(still.size() - 1), workspace), "missing GIF trailer");
  check_pixels(test_value(decode_image(still, workspace)), {gif, 2, 1}, 3, red_blue, "retry after GIF failures");
}

void check_webp(std::string_view directory, DecodeWorkspace& workspace) {
  const auto lossless = fixture(directory, "still-lossless.webp");
  check_pixels(test_value(decode_image(lossless, workspace)), {webp, 2, 1}, 4, kRgbWithAlpha, "lossless WebP RGB and alpha bytes");
  const auto alpha = fixture(directory, "still-alpha.webp");
  check_pixels(test_value(decode_image(alpha, workspace)), {webp, 3, 1}, 4, kAlpha, "lossless WebP keeps straight RGB");
  const auto lossy = fixture(directory, "still-lossy.webp");
  constexpr std::array<uint8_t, 6> gray{64, 64, 64, 64, 64, 64};
  check_pixels(test_value(decode_image(lossy, workspace)), {webp, 2, 1}, 3, gray, "lossy WebP RGB");
  const auto lossy_alpha = fixture(directory, "still-lossy-alpha.webp");
  constexpr std::array<uint8_t, 12> gray_alpha{64, 64, 64, 0, 64, 64, 64, 128, 64, 64, 64, 255};
  check_pixels(test_value(decode_image(lossy_alpha, workspace)), {webp, 3, 1}, 4, gray_alpha, "lossy WebP straight alpha");
  const auto animation = fixture(directory, "animated.webp");
  const auto animated = decode_image(animation, workspace);
  test_require(!animated && animated.error().code == ErrorCode::unsupported &&
               animated.error().message.find("animated WebP") != std::string::npos, "WebP animation is rejected");
  auto missing_animation_flag = animation;
  missing_animation_flag[20] &= uint8_t{0xfd};
  test_require(!decode_image(missing_animation_flag, workspace), "WebP animation chunks without a flag are rejected");
  test_require(!decode_image(std::span(lossless).first(lossless.size() - 4), workspace), "truncated WebP body");
  auto corrupt = lossy;
  corrupt[4] = 0xff;
  test_require(!decode_image(corrupt, workspace), "invalid RIFF envelope size");
}

void check_unenabled_format(DecodeWorkspace& workspace) {
  constexpr std::array<uint8_t, 23> qoi_file{'q','o','i','f',0,0,0,1,0,0,0,1,3,0,0xc0,0,0,0,0,0,0,0,1};
  test_require(test_value(inspect_image(qoi_file)).format == qoi, "QOI header is recognized");
  const auto result = decode_image(qoi_file, workspace);
  test_require(!result && result.error().code == ErrorCode::unsupported, "QOI pixel decode stays disabled");
}
}

int main(int argc, char** argv) {
  const std::string_view directory = argc >= 2 ? argv[1] : "tests/vision";
  DecodeWorkspace workspace;
  check_png(directory, workspace);
  check_jpeg(directory, workspace);
  check_gif(directory, workspace);
  check_webp(directory, workspace);
  check_unenabled_format(workspace);
  workspace.pixels = fixture(directory, "rgb-pattern.png");
  test_require(!decode_image(workspace.pixels, workspace), "compressed input cannot alias the workspace");
  if (argc == 3) {
    const auto newspaper = test_value(vision_fixture(argv[2]));
    const auto view = test_value(decode_image(newspaper, workspace));
    check_layout(view, {jpeg, 640, 488}, 4);
    uint64_t rgb_hash = 14695981039346656037ull;
    for (size_t i = 0; i < view.pixels.size(); i += view.channels) {
      test_require(view.pixels[i + 3] == 255, "opaque JPEG alpha");
      for (const auto byte : view.pixels.subspan(i, 3)) {
        rgb_hash ^= byte;
        rgb_hash *= 1099511628211ull;
      }
    }
    test_require(rgb_hash == 0xdb06614c871c8079ull, "newspaper RGB fingerprint from mtmd Wuffs alpha.12");
  }
}
