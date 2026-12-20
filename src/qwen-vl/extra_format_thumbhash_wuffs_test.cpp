#include "qwen-vl/decode.hpp"
#include "core/test_support.hpp"
#include <wuffs-v0.4.c>
#include <algorithm>
#include <array>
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
  DecodeWorkspace workspace;
  for (const auto* name : names) {
    const auto path = std::string("tests/vision/extra-formats/thumbhash/") + name + ".th";
    std::ifstream in(path, std::ios::binary);
    test_require(bool(in), "open ThumbHash fixture");
    const std::vector<uint8_t> bytes((std::istreambuf_iterator<char>(in)), {});
    std::ranges::fill(workspace.pixels, uint8_t{0xa5});
    std::ranges::fill(workspace.scratch, uint8_t{0x5a});
    const auto actual = test_value(decode_image(bytes, workspace));
    auto codec = wuffs_thumbhash__decoder::alloc_as__wuffs_base__image_decoder();
    test_require(bool(codec), "allocate standalone ThumbHash decoder");
    auto input = wuffs_base__ptr_u8__reader(const_cast<uint8_t*>(bytes.data()), bytes.size(), true);
    wuffs_base__image_config config{};
    test_require(codec->decode_image_config(&config, &input).is_ok(), "standalone ThumbHash header");
    test_require(config.pixcfg.width() == actual.header.width && config.pixcfg.height() == actual.header.height,
                 "standalone ThumbHash dimensions");
    auto frame = wuffs_base__null_frame_config();
    test_require(codec->decode_frame_config(&frame, &input).is_ok(), "standalone ThumbHash frame");
    std::vector<uint8_t> expected(actual.pixels.size(), 0xa5);
    const auto required = codec->workbuf_len();
    test_require(!required.is_empty() && required.max_incl <= (256u << 20), "standalone ThumbHash scratch bound");
    std::vector<uint8_t> scratch(size_t(required.max_incl), 0x5a);
    auto pixel_config = wuffs_base__null_pixel_config();
    pixel_config.set(actual.channels == 3 ? WUFFS_BASE__PIXEL_FORMAT__RGB : WUFFS_BASE__PIXEL_FORMAT__RGBA_NONPREMUL,
                     WUFFS_BASE__PIXEL_SUBSAMPLING__NONE, actual.header.width, actual.header.height);
    auto pixels = wuffs_base__null_pixel_buffer();
    test_require(pixels.set_from_slice(&pixel_config, wuffs_base__make_slice_u8(expected.data(), expected.size())).is_ok(),
                 "standalone ThumbHash output buffer");
    test_require(codec->decode_frame(&pixels, &input, WUFFS_BASE__PIXEL_BLEND__SRC,
                                    wuffs_base__make_slice_u8(scratch.data(), scratch.size()), nullptr).is_ok(),
                 "standalone ThumbHash pixels");
    test_require(std::ranges::equal(actual.pixels, expected), "standalone ThumbHash exact pixels and alpha");
    test_require(codec->decode_frame_config(nullptr, &input).repr == wuffs_base__note__end_of_data,
                 "standalone ThumbHash frame completion");
    test_require(!decode_image(std::span(bytes).first(bytes.size() - 1), workspace), "truncated ThumbHash fixture");
  }
}
