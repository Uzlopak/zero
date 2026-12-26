#include "qwen-vl/decode.hpp"
#include "qwen-vl/interlace_fixture.hpp"
#include "qwen-vl/extended_webp_fixture.hpp"
#include "core/test_support.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include <algorithm>
#include <array>
#include <limits>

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

  std::ranges::fill(workspace.pixels, uint8_t{0xa5});
  std::ranges::fill(workspace.scratch, uint8_t{0x5a});
  const auto interlaced = test_value(decode_image(test_fixture::interlaced_png, workspace));
  check_layout(interlaced, {png, 16, 16}, 4);
  for (uint32_t y = 0; y < 16; ++y) for (uint32_t x = 0; x < 16; ++x) {
    const auto i = size_t(y) * interlaced.stride + size_t(x) * 4;
    test_require(interlaced.pixels[i] == uint8_t(x) && interlaced.pixels[i + 1] == uint8_t(y) &&
                 interlaced.pixels[i + 2] == uint8_t(x ^ y) && interlaced.pixels[i + 3] == 255,
                 "interlaced PNG pixels differ");
  }
  const auto red = fixture(directory, "red.png");
  const auto blue = fixture(directory, "blue.png");
  const auto red_view = test_value(decode_image(red, workspace));
  check_layout(red_view, {png, 128, 128}, 3);
  test_require(workspace.scratch.size() == 128 * (1 + 128 * 3), "small PNG should retain the fast full-frame scratch path");
  const auto* buffer = red_view.pixels.data();
  constexpr std::array<uint8_t, 3> red_rgb{255, 0, 0}, blue_rgb{0, 0, 255};
  for (size_t i = 0; i < red_view.pixels.size(); i += red_rgb.size())
    test_require(std::ranges::equal(red_view.pixels.subspan(i, 3), red_rgb), "red PNG RGB bytes");
  std::ranges::fill(workspace.pixels, uint8_t{0xa5});
  std::ranges::fill(workspace.scratch, uint8_t{0x5a});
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
    std::ranges::fill(workspace.pixels, uint8_t{0xa5});
    std::ranges::fill(workspace.scratch, uint8_t{0x5a});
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
  std::ranges::fill(workspace.pixels, uint8_t{0xa5});
  std::ranges::fill(workspace.scratch, uint8_t{0x5a});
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
  for (int i = 0; i < 64; ++i) {
    std::ranges::fill(workspace.pixels, uint8_t(i));
    std::ranges::fill(workspace.scratch, uint8_t(255 - i));
    if (i & 1)
      check_pixels(test_value(decode_image(offset, workspace)), {gif, 3, 3}, 4, offset_pixels,
                   "reused GIF decoder must clear uncovered canvas");
    else
      check_pixels(test_value(decode_image(still, workspace)), {gif, 2, 1}, 3, red_blue,
                   "reused GIF decoder must overwrite every pixel");
  }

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
  std::ranges::fill(workspace.pixels, uint8_t{0xa5});
  std::ranges::fill(workspace.scratch, uint8_t{0x5a});
  check_pixels(test_value(decode_image(lossless, workspace)), {webp, 2, 1}, 4, kRgbWithAlpha, "lossless WebP RGB and alpha bytes");
  check_pixels(test_value(decode_image(test_fixture::extended_lossless_webp, workspace)),
               {webp, 2, 1}, 4, kRgbWithAlpha, "extended lossless WebP RGB and alpha bytes");
  std::vector<uint8_t> wrong_canvas(std::begin(test_fixture::extended_lossless_webp),
                                    std::end(test_fixture::extended_lossless_webp));
  wrong_canvas[24] = 2;
  test_require(!decode_image(wrong_canvas, workspace), "extended WebP mismatched canvas accepted");
  test_require(!decode_image(std::span(test_fixture::extended_lossless_webp).first(54), workspace),
               "truncated extended WebP accepted");
  test_require(!decode_image(test_fixture::extended_lossless_webp, workspace, {.filename="wrong.png", .mime_type={}}),
               "extended WebP filename conflict accepted");
  const auto fix_riff = [](std::vector<uint8_t>& data) {
    const auto size = uint32_t(data.size() - 8);
    for (size_t i = 0; i < 4; ++i) data[4 + i] = uint8_t(size >> (8 * i));
  };
  const std::array<uint8_t, 10> junk{'J','U','N','K',1,0,0,0,0x5a,0};
  std::vector<uint8_t> metadata(std::begin(test_fixture::extended_lossless_webp),
                                std::end(test_fixture::extended_lossless_webp));
  metadata.insert(metadata.begin() + 30, junk.begin(), junk.end());
  metadata.insert(metadata.end(), junk.begin(), junk.end());
  fix_riff(metadata);
  check_pixels(test_value(decode_image(metadata, workspace)), {webp, 2, 1}, 4, kRgbWithAlpha,
               "extended WebP with ancillary chunks");
  auto bad_padding = metadata;
  bad_padding.back() = 1;
  test_require(!decode_image(bad_padding, workspace), "nonzero WebP padding accepted");
  auto misordered = std::vector<uint8_t>(std::begin(test_fixture::extended_lossless_webp),
                                         std::end(test_fixture::extended_lossless_webp));
  constexpr std::array<uint8_t, 10> profile{'I','C','C','P',1,0,0,0,0,0};
  misordered[20] |= 0x20;
  auto with_profile = misordered;
  with_profile.insert(with_profile.begin() + 30, profile.begin(), profile.end());
  fix_riff(with_profile);
  check_pixels(test_value(decode_image(with_profile, workspace)), {webp, 2, 1}, 4, kRgbWithAlpha,
               "VP8X with a color profile before VP8L");
  constexpr std::array<uint8_t, 8> animation_chunk{'A','N','I','M',0,0,0,0};
  with_profile.insert(with_profile.end(), animation_chunk.begin(), animation_chunk.end());
  fix_riff(with_profile);
  test_require(!decode_image(with_profile, workspace), "animation after VP8L bypassed the container check");
  misordered.insert(misordered.end(), profile.begin(), profile.end());
  fix_riff(misordered);
  test_require(!decode_image(misordered, workspace), "misordered WebP color profile accepted");
  auto duplicate = std::vector<uint8_t>(std::begin(test_fixture::extended_lossless_webp),
                                        std::end(test_fixture::extended_lossless_webp));
  duplicate.insert(duplicate.end(), std::begin(test_fixture::extended_lossless_webp) + 30,
                   std::end(test_fixture::extended_lossless_webp));
  fix_riff(duplicate);
  test_require(!decode_image(duplicate, workspace), "duplicate WebP image chunks accepted");
  const auto alpha = fixture(directory, "still-alpha.webp");
  check_pixels(test_value(decode_image(alpha, workspace)), {webp, 3, 1}, 4, kAlpha, "lossless WebP keeps straight RGB");
  test_require(alpha.size() > 12, "lossless alpha fixture has a RIFF payload");
  const auto alpha_chunk = std::span(alpha).subspan(12);
  std::vector<uint8_t> extended_alpha(30 + alpha_chunk.size());
  std::ranges::copy(std::span(test_fixture::extended_lossless_webp).first(30), extended_alpha.begin());
  extended_alpha[20] = 0x10;
  extended_alpha[24] = 2;
  std::ranges::copy(alpha_chunk, extended_alpha.begin() + 30);
  fix_riff(extended_alpha);
  check_pixels(test_value(decode_image(extended_alpha, workspace)), {webp, 3, 1}, 4, kAlpha,
               "extended lossless WebP keeps straight RGB under transparent pixels");
  const auto lossy = fixture(directory, "still-lossy.webp");
  constexpr std::array<uint8_t, 6> gray{64, 64, 64, 64, 64, 64};
  check_pixels(test_value(decode_image(lossy, workspace)), {webp, 2, 1}, 3, gray, "lossy WebP RGB");
  const auto lossy_alpha = fixture(directory, "still-lossy-alpha.webp");
  constexpr std::array<uint8_t, 12> gray_alpha{64, 64, 64, 0, 64, 64, 64, 128, 64, 64, 64, 255};
  check_pixels(test_value(decode_image(lossy_alpha, workspace)), {webp, 3, 1}, 4, gray_alpha, "lossy WebP straight alpha");
  for (int i = 0; i < 32; ++i) {
    std::ranges::fill(workspace.pixels, uint8_t(i));
    std::ranges::fill(workspace.scratch, uint8_t(255 - i));
    switch (i % 4) {
      case 0: check_pixels(test_value(decode_image(lossless, workspace)), {webp, 2, 1}, 4, kRgbWithAlpha, "reused lossless WebP"); break;
      case 1: check_pixels(test_value(decode_image(alpha, workspace)), {webp, 3, 1}, 4, kAlpha, "reused alpha WebP"); break;
      case 2: check_pixels(test_value(decode_image(lossy, workspace)), {webp, 2, 1}, 3, gray, "reused lossy WebP"); break;
      default: check_pixels(test_value(decode_image(lossy_alpha, workspace)), {webp, 3, 1}, 4, gray_alpha, "reused lossy alpha WebP"); break;
    }
  }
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

void check_qoi(DecodeWorkspace& workspace) {
  constexpr std::array<uint8_t, 23> qoi_file{'q','o','i','f',0,0,0,1,0,0,0,1,3,0,0xc0,0,0,0,0,0,0,0,1};
  test_require(test_value(inspect_image(qoi_file)).format == qoi, "QOI header is recognized");
  constexpr std::array<uint8_t, 4> black{0,0,0,255};
  check_pixels(test_value(decode_image(qoi_file, workspace)), {qoi, 1, 1}, 4, black, "QOI initial run");
}

void check_external_pixels(std::string_view directory) {
  std::array<uint8_t, 16> external{};
  external.fill(0xa5);
  DecodeWorkspace ws;
  test_ok(ws.pixels.borrow(external));
  const auto rgb = fixture(directory, "rgb-pattern.png");
  const auto decoded = test_value(decode_image(rgb, ws));
  check_pixels(decoded, {png, 2, 1}, 3, kRgb, "externally backed decode bytes");
  test_require(decoded.pixels.data() == external.data() && external[6] == 0xa5,
               "decoder writes only within the borrowed pixel extent");
  auto moved = std::move(ws.pixels);
  test_require(!ws.pixels.data() && moved.data() == external.data(), "move transfers borrowed backing");
  test_require(!moved.resize_uninitialized(external.size()+1), "borrowed backing cannot grow");
  test_require(moved.data() == external.data(), "failed growth keeps borrowed backing");
  ws.pixels = std::move(moved);
  test_require(!decode_image(std::span(external), ws), "compressed input cannot alias borrowed pixels");
  auto alias = rgb;
  DecodeWorkspace alias_ws;
  test_ok(alias_ws.pixels.borrow(alias));
  const auto rejected = decode_image(alias, alias_ws);
  test_require(!rejected && rejected.error().message.find("aliases") != std::string::npos,
               "compressed input cannot overlap unused borrowed capacity");
}

}

int main(int argc, char** argv) {
  const std::string_view directory = argc >= 2 ? argv[1] : "tests/vision";
  DecodeWorkspace workspace;
  test_ok(workspace.pixels.resize_uninitialized(64));
  std::ranges::fill(workspace.pixels, uint8_t{0x4d});
  test_ok(workspace.pixels.resize_uninitialized(16));
  test_ok(workspace.pixels.resize_uninitialized(64));
  test_require(std::ranges::all_of(workspace.pixels, [](auto byte) { return byte == 0x4d; }),
               "shrinking and regrowing within the workspace must preserve existing bytes");
  test_require(!workspace.pixels.resize_uninitialized(std::numeric_limits<size_t>::max()),
               "unaddressable workspace size accepted");
  auto moved = std::move(workspace.pixels);
  test_require(!workspace.pixels.data() && !workspace.pixels.size() && !workspace.pixels.capacity() && moved.size() == 64,
               "moving a workspace buffer lost its storage or left stale metadata");
  auto& self = moved;
  moved = std::move(self);
  test_require(moved.size() == 64 && moved.data()[0] == 0x4d, "self-move lost workspace contents");
  workspace.pixels = std::move(moved);
  check_png(directory, workspace);
  check_jpeg(directory, workspace);
  check_gif(directory, workspace);
  check_webp(directory, workspace);
  check_qoi(workspace);
  check_external_pixels(directory);
  const auto alias_bytes = fixture(directory, "rgb-pattern.png");
  test_ok(workspace.pixels.resize_uninitialized(alias_bytes.size()));
  std::ranges::copy(alias_bytes, workspace.pixels.begin());
  test_require(!decode_image(workspace.pixels, workspace), "compressed input cannot alias the workspace");
  if (argc >= 3) {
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
  if (argc >= 4) {
    const auto pattern = test_value(vision_fixture(argv[3]));
    const auto view = test_value(decode_image(pattern, workspace));
    check_layout(view, {png, 1024, 1024}, 3);
    test_require(workspace.scratch.size() <= 2 * (1 + 1024 * 3), "large PNG scratch is not bounded to two rows");
    for (uint32_t y = 0; y < 1024; ++y) for (uint32_t x = 0; x < 1024; ++x) {
      const auto i = size_t(y) * view.stride + size_t(x) * 3;
      test_require(view.pixels[i] == uint8_t(x) && view.pixels[i + 1] == uint8_t(y) &&
                   view.pixels[i + 2] == uint8_t(x ^ y), "large PNG pattern differs");
    }
    test_ok(decode_image(pattern, workspace).transform([](const auto&) {}));
    test_require(workspace.scratch.size() <= 2 * (1 + 1024 * 3), "reused large PNG grew to full-frame scratch");
  }
  if (argc >= 5) {
    const auto pattern = test_value(vision_fixture(argv[4]));
    DecodeWorkspace medium;
    const auto first = test_value(decode_image(pattern, medium));
    check_layout(first, {png, 296, 296}, 3);
    test_require(medium.scratch.size() == 2 * (1 + 296 * 3), "fresh medium PNG scratch should use two rows");
    const std::vector<uint8_t> expected(first.pixels.begin(), first.pixels.end());
    std::ranges::fill(medium.scratch, uint8_t{0xa5});
    const auto second = test_value(decode_image(pattern, medium));
    test_require(medium.scratch.size() == 296 * (1 + 296 * 3), "repeated medium PNG did not promote scratch");
    test_require(std::ranges::equal(second.pixels, expected), "scratch promotion changed PNG pixels");
  }
  if (argc >= 6) {
    const auto pattern = test_value(vision_fixture(argv[5]));
    DecodeWorkspace boundary;
    test_ok(decode_image(pattern, boundary).transform([](const auto&) {}));
    const auto first_size = boundary.scratch.size();
    test_ok(decode_image(pattern, boundary).transform([](const auto&) {}));
    test_require(first_size == 2 * (1 + 592 * 3) && boundary.scratch.size() == 592 * (1 + 592 * 3),
                 "reused PNG just above 1 MiB should use full-frame scratch");
  }
  if (argc >= 7) {
    const auto pattern = test_value(vision_fixture(argv[6]));
    DecodeWorkspace boundary;
    test_ok(decode_image(pattern, boundary).transform([](const auto&) {}));
    const auto first_size = boundary.scratch.size();
    test_ok(decode_image(pattern, boundary).transform([](const auto&) {}));
    test_require(first_size == 2 * (1 + 836 * 3) && boundary.scratch.size() == first_size,
                 "reused PNG above 2 MiB must retain bounded scratch");
  }
  if (argc >= 8) {
    const auto pattern = test_value(vision_fixture(argv[7]));
    DecodeWorkspace interlaced;
    const auto view = test_value(decode_image(pattern, interlaced));
    check_layout(view, {png, 296, 296}, 4);
    test_require(interlaced.scratch.size() == 296 * (1 + 296 * 3), "medium interlaced PNG needs full scratch");
    for (uint32_t y = 0; y < 296; ++y) for (uint32_t x = 0; x < 296; ++x) {
      const auto i = size_t(y) * view.stride + size_t(x) * 4;
      test_require(view.pixels[i] == uint8_t(x) && view.pixels[i + 1] == uint8_t(y) &&
                   view.pixels[i + 2] == uint8_t(x ^ y) && view.pixels[i + 3] == 255, "interlaced PNG pixels differ");
    }
    auto corrupt = pattern;
    test_require(corrupt.size() > 16, "interlaced PNG fixture is too short");
    corrupt[corrupt.size() - 13] ^= 1;
    test_require(!decode_image(corrupt, interlaced), "interlaced PNG IDAT checksum was ignored");
    test_require(!decode_image(std::span(pattern).first(pattern.size() - 16), interlaced), "truncated interlaced PNG was accepted");
    test_ok(decode_image(pattern, interlaced).transform([](const auto&) {}));
  }
}
