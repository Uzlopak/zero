#include "core/test_support.hpp"
#include "format/q8_codec.hpp"

#include <algorithm>
#include <array>
#include <cstring>
#include <vector>

namespace zero {
namespace {

constexpr std::array<uint8_t, 102> kRaw{
    // +1.5, then 32 signed bytes.
    0x00, 0x3e,
    0x80, 0x7f, 0xff, 0x00, 0x0f, 0x10, 0xf0, 0x08,
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0x11,
    // -0.5.
    0x00, 0xb8,
    0x01, 0x81, 0x7e, 0xf8, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0xe3,
    // Smallest negative FP16 subnormal.
    0x01, 0x80,
    0x7f, 0x80, 0x01, 0xff, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0,
};

template<class F>
void expect_invalid(F operation, const char* message) {
  const auto result = operation();
  test_require(!result && result.error().code == ErrorCode::invalid_argument, message);
}

// Sixteen rows of 512 values: every byte and scale against the documented position.
void check_tiles() {
  constexpr std::size_t rows = 16, width = 512, blocks = width / 32;
  std::vector<uint8_t> raw(rows * blocks * 34);
  uint32_t state = 1;
  for (auto& b : raw) b = uint8_t((state = state * 1664525u + 1013904223u) >> 24);
  const auto tiles = test_value(pack_q8_tiles(raw, width));
  const auto* words = reinterpret_cast<const uint8_t*>(tiles.payload.data());
  const auto* scales = reinterpret_cast<const uint8_t*>(tiles.scales.data());
  test_require(tiles.payload.size() * 4 == rows * width && tiles.scales.size() * 4 == rows * width / 16, "tiled sizes changed");
  for (std::size_t r = 0; r < rows; ++r)
    for (std::size_t c = 0; c < width; ++c) {
      const auto* block = raw.data() + (r * blocks + c / 32) * 34;
      test_require(words[r / 8 * 4096 + c / 128 * 1024 + r % 8 * 128 + c % 128] == block[2 + c % 32], "a tiled value moved");
      test_require(!std::memcmp(scales + r / 8 * 256 + c / 256 * 128 + r % 8 * 16 + c % 256 / 32 * 2, block, 2), "a tiled scale moved");
    }
  expect_invalid([&] { return pack_q8_tiles(std::span{raw}.first(8 * 4 * 34), 128); }, "a width below 256 was tiled");
  expect_invalid([&] { return pack_q8_tiles(std::span{raw}.first(12 * blocks * 34), width); }, "a partial tile was accepted");
  expect_invalid([&] { return pack_q8_tiles(raw, 0); }, "an empty width was tiled");
}

// The words of rows in groups of eight that take turns block by block: a full group and a short one, then an odd count
// of blocks.
void check_interleaved() {
  for (const auto& [rows, width] : {std::pair<std::size_t, std::size_t>{12, 96}, {9, 32}}) {
    const std::size_t blocks = width / 32;
    std::vector<uint8_t> raw(rows * blocks * 34);
    uint32_t state = 7;
    for (auto& b : raw) b = uint8_t((state = state * 1664525u + 1013904223u) >> 24);
    const auto packed = test_value(pack_q8_interleaved(raw, width));
    const auto* words = reinterpret_cast<const uint8_t*>(packed.payload.data());
    test_require(packed.payload.size() * 4 == rows * width, "interleaved size changed");
    for (std::size_t r = 0; r < rows; ++r)
      for (std::size_t b = 0; b < blocks; ++b) {
        const std::size_t first = r / 8 * 8, members = std::min<std::size_t>(8, rows - first);
        const std::size_t at = first * blocks + b * members + (r - first);
        test_require(!std::memcmp(words + at * 32, raw.data() + (r * blocks + b) * 34 + 2, 32), "an interleaved block moved");
      }
    // Only the words move: the scales lie as pack_q8_rows has them.
    test_require(packed.scales == test_value(pack_q8_rows(raw)).scales, "interleaving moved a scale");
    // A piece at a time, as the upload fills its staging, gives the same bytes.
    std::vector<uint8_t> piecewise(rows * width, 0xff);
    for (std::size_t at = 0; at < rows * blocks; at += 5)
      test_ok(pack_q8_interleaved_payload(raw, width, at,
          std::span{piecewise}.subspan(at * 32, std::min<std::size_t>(5, rows * blocks - at) * 32)));
    test_require(!std::memcmp(piecewise.data(), words, piecewise.size()), "packing in pieces differs");
    std::array<uint8_t, 64> out{};
    test_require(!pack_q8_interleaved_payload(raw, width, rows * blocks - 1, out), "packed past the last block");
  }
  const auto rows = std::span{kRaw}.first<102>();
  expect_invalid([&] { return pack_q8_interleaved(rows, 0); }, "interleaved an empty width");
  expect_invalid([&] { return pack_q8_interleaved(rows, 48); }, "interleaved a width of part blocks");
  expect_invalid([&] { return pack_q8_interleaved(rows, 64); }, "interleaved a partial row");
}

void check_decode_and_dot() {
  test_require(test_value(q8_row_bytes(32)) == 34 && test_value(q8_row_bytes(64)) == 68, "wrong row byte count");
  const auto raw = std::span{kRaw}.first<68>();
  std::array<float, 64> decoded{};
  std::array<float, 64> expected{-192.0f, 190.5f, -1.5f, 0.0f, 22.5f, 24.0f, -24.0f, 12.0f};
  expected[31] = 25.5f;
  expected[32] = -0.5f;
  expected[33] = 63.5f;
  expected[34] = -63.0f;
  expected[35] = 4.0f;
  expected[63] = 14.5f;
  test_ok(q8_decode_row(raw, decoded));
  test_require(decoded == expected, "signed values or per-block scales decoded incorrectly");

  std::array<float, 64> input{-0.5f, 2.0f, 0.0f, 0.0f, 1.25f};
  input[31] = 2.0f;
  input[33] = -2.0f;
  input[34] = 0.5f;
  input[63] = 2.0f;
  test_require(test_value(q8_dot_row(raw, input)) == 426.625f, "wrong two-block dot product");

  constexpr float unit = 0x1p-24f;
  const auto subnormal = std::span{kRaw}.last<34>();
  const std::array<float, 32> expected_small{-127.0f * unit, 128.0f * unit, -unit, unit};
  const std::array<float, 32> input_small{1.0f, 1.0f, 3.0f, -2.0f};
  std::array<float, 32> decoded_small{};
  test_ok(q8_decode_row(subnormal, decoded_small));
  test_require(decoded_small == expected_small, "negative subnormal scale decoded incorrectly");
  test_require(test_value(q8_dot_row(subnormal, input_small)) == -4.0f * unit, "wrong subnormal-scale dot product");
}

void check_packing() {
  // Treat the fixture as three 32-value rows. The first scale word spans rows 0 and 1.
  constexpr std::array<uint32_t, 24> expected_payload{
      0x00ff7f80u, 0x08f0100fu, 0, 0, 0, 0, 0, 0x11000000u,
      0xf87e8101u, 0, 0, 0, 0, 0, 0, 0xe3000000u,
      0xff01807fu, 0, 0, 0, 0, 0, 0, 0,
  };
  constexpr std::array<uint32_t, 2> expected_scales{0xb8003e00u, 0x00008001u};
  const auto packed = test_value(pack_q8_rows(kRaw));
  test_require(std::ranges::equal(packed.payload, expected_payload), "wrong packed payload byte order");
  test_require(std::ranges::equal(packed.scales, expected_scales), "wrong scale pairing or padding");
  std::vector<uint8_t> words(packed.payload.size() * 4, 0xff), scales(packed.scales.size() * 4, 0xff);
  test_ok(pack_q8_payload(kRaw, words));
  test_ok(pack_q8_scales(kRaw, scales));
  test_require(std::memcmp(words.data(), packed.payload.data(), words.size()) == 0 &&
               std::memcmp(scales.data(), packed.scales.data(), scales.size()) == 0, "span packers differ");
  words.pop_back();
  scales.pop_back();
  test_require(!pack_q8_payload(kRaw, words) && !pack_q8_scales(kRaw, scales), "short outputs were accepted");
}

void check_bad_shapes() {
  const auto full = std::span{kRaw}.first<34>();
  const auto partial = std::span{kRaw}.first<35>();
  std::array<float, 32> values{};
  std::array<float, 64> two_blocks{};
  expect_invalid([] { return q8_row_bytes(33); }, "accepted a width of 33");
  expect_invalid([] { return q8_row_bytes(0); }, "accepted a width of 0");
  expect_invalid([] { return pack_q8_rows({}); }, "packed no blocks");
  expect_invalid([] { return q8_decode_row({}, {}); }, "decoded an empty row");
  expect_invalid([] { return q8_dot_row({}, {}); }, "used an empty row in dot");
  expect_invalid([&] { return pack_q8_rows(partial); }, "packed a partial block");
  expect_invalid([&] { return q8_decode_row(partial, values); }, "decoded a partial block");
  expect_invalid([&] { return q8_dot_row(partial, values); }, "used a partial block in dot");
  expect_invalid([&] { return q8_decode_row(full, two_blocks); }, "decoded a mismatched row length");
  expect_invalid([&] { return q8_dot_row(full, two_blocks); }, "used a mismatched row length in dot");
  expect_invalid([&] { return q8_decode_row(full, std::span{values}.first<31>()); }, "accepted 31 decode values");
  expect_invalid([&] { return q8_dot_row(full, std::span{values}.first<31>()); }, "accepted 31 dot values");
  test_require(std::ranges::all_of(values, [](float v) { return v == 0.0f; }) &&
        std::ranges::all_of(two_blocks, [](float v) { return v == 0.0f; }),
        "invalid decode changed output");
}

} // namespace

bool run_q8_codec_tests();
bool run_q8_codec_tests() {
  check_tiles();
  check_interleaved();
  check_decode_and_dot();
  check_packing();
  check_bad_shapes();
  return true;
}

} // namespace zero
