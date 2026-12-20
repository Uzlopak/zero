// Build twice: direct Wuffs frame API and the native wrapper, with identical frame checks.
#include "core/status.hpp"
#ifndef ZERO_VL_WEBP_REFERENCE
#include "qwen-vl/decode.hpp"
extern "C" size_t sizeof__wuffs_webp__decoder(void);
#else
#include <wuffs-v0.4.c>
#include <cstring>
#include <memory>
#include <new>
#endif
#include <algorithm>
#include <chrono>
#include <cstring>
#include <fstream>
#include <iostream>
#include <span>
#include <vector>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
struct Frame { uint32_t width, height, channels; size_t stride; const uint8_t* pixels; };
#ifdef ZERO_VL_WEBP_REFERENCE
struct Buffer {
  std::unique_ptr<uint8_t[]> memory;
  size_t capacity = 0;
  [[nodiscard]] Status reserve(size_t bytes) {
    if (bytes <= capacity) return {};
    memory.reset(); capacity = 0;
    auto* p = new (std::nothrow) uint8_t[bytes];
    if (!p) return failure("cannot allocate WebP workspace");
    memory.reset(p); capacity = bytes; return {};
  }
};
#endif
struct Decoder {
#ifdef ZERO_VL_WEBP_REFERENCE
  Buffer pixels, scratch;
  size_t live_bytes() const { return pixels.capacity + scratch.capacity; }
  size_t reserved_bytes() const { return live_bytes(); }
  [[nodiscard]] Result<Frame> decode(std::span<const uint8_t> data) {
    if (data.size() < 12 || data.size() > (16u << 20) || std::memcmp(data.data(), "RIFF", 4) ||
        std::memcmp(data.data() + 8, "WEBP", 4)) return failure("invalid WebP signature");
    if (data.size() >= 21 && !std::memcmp(data.data() + 12, "VP8X", 4) && (data[20] & 2))
      return failure("animated WebP");
    auto codec = wuffs_webp__decoder::alloc_as__wuffs_base__image_decoder();
    if (!codec) return failure("cannot allocate WebP decoder");
    auto input = wuffs_base__ptr_u8__reader(const_cast<uint8_t*>(data.data()), data.size(), true);
    wuffs_base__image_config config{};
    if (!codec->decode_image_config(&config, &input).is_ok()) return failure("invalid WebP header");
    const uint32_t width = config.pixcfg.width(), height = config.pixcfg.height();
    if (!width || !height || uint64_t(width) * height > 32000000 ||
        std::max(width, height) > 200 * uint64_t(std::min(width, height))) return failure("invalid WebP dimensions");
    const auto le32 = [](const uint8_t* p) {
      return uint32_t(p[0]) | (uint32_t(p[1]) << 8) | (uint32_t(p[2]) << 16) | (uint32_t(p[3]) << 24);
    };
    if (uint64_t(le32(data.data() + 4)) + 8 != data.size()) return failure("invalid WebP RIFF size");
    auto chunks = data.subspan(12);
    bool found = false, lossy = false, alpha = false;
    while (!chunks.empty()) {
      if (chunks.size() < 8) return failure("truncated WebP chunk");
      const std::string_view tag(reinterpret_cast<const char*>(chunks.data()), 4);
      if (tag == "ANIM" || tag == "ANMF") return failure("animated WebP");
      if (tag == "ALPH") alpha = true;
      if (tag == "VP8 " || tag == "VP8L") {
        if (found) return failure("multiple WebP images");
        found = true; lossy = tag == "VP8 ";
      }
      const auto size = uint64_t(le32(chunks.data() + 4));
      const auto stride = size + (size & 1u) + 8;
      if (stride > chunks.size()) return failure("truncated WebP chunk body");
      chunks = chunks.subspan(size_t(stride));
    }
    if (!found) return failure("missing WebP image");
    auto frame = wuffs_base__null_frame_config();
    if (!codec->decode_frame_config(&frame, &input).is_ok()) return failure("invalid WebP frame header");
    const auto canvas = config.pixcfg.bounds(), bounds = frame.bounds();
    if (bounds.is_empty() || !canvas.contains_rect(bounds)) return failure("invalid WebP frame bounds");
    const bool full = bounds.equals(canvas);
    const bool opaque = full && lossy && !alpha;
    const uint32_t channels = opaque ? 3 : 4;
    const size_t stride = size_t(width) * channels, bytes = stride * height;
    const auto needed = codec->workbuf_len();
    if (needed.is_empty() || needed.max_incl > (256u << 20)) return failure("invalid WebP scratch size");
    ZERO_CHECK(pixels.reserve(bytes));
    ZERO_CHECK(scratch.reserve(size_t(needed.max_incl)));
    if (!full) std::memset(pixels.memory.get(), 0, bytes);
    auto cfg = wuffs_base__null_pixel_config();
    cfg.set(channels == 3 ? WUFFS_BASE__PIXEL_FORMAT__RGB : WUFFS_BASE__PIXEL_FORMAT__RGBA_NONPREMUL,
            WUFFS_BASE__PIXEL_SUBSAMPLING__NONE, width, height);
    auto output = wuffs_base__null_pixel_buffer();
    if (!output.set_from_slice(&cfg, wuffs_base__make_slice_u8(pixels.memory.get(), bytes)).is_ok())
      return failure("invalid WebP pixel buffer");
    if (!codec->decode_frame(&output, &input, WUFFS_BASE__PIXEL_BLEND__SRC,
                             wuffs_base__make_slice_u8(scratch.memory.get(), size_t(needed.max_incl)), nullptr).is_ok())
      return failure("invalid WebP pixels");
    const auto next = codec->decode_frame_config(nullptr, &input);
    if (next.is_ok() || next.repr != wuffs_base__note__end_of_data) return failure("multiple or invalid WebP frames");
    return Frame{width, height, channels, stride, pixels.memory.get()};
  }
#else
  vl::DecodeWorkspace workspace;
  size_t live_bytes() const { return workspace.pixels.size() + workspace.scratch.size(); }
  size_t reserved_bytes() const { return workspace.pixels.capacity() + workspace.scratch.capacity(); }
  [[nodiscard]] Result<Frame> decode(std::span<const uint8_t> data) {
    ZERO_ASSIGN(image, vl::decode_image(data, workspace));
    return Frame{image.header.width, image.header.height, image.channels, image.stride, image.pixels.data()};
  }
#endif
};
[[nodiscard]] Status run(int argc, char** argv) {
  if (argc < 4 || argc > 8) return failure("usage: vision_stage_webp WEBP REPS OUTPUT [--fresh] [--reject] [--profile] [--mutate]");
  bool fresh = false, reject = false, profile = false, mutate = false;
  for (int i = 4; i < argc; ++i) {
    const std::string_view flag = argv[i];
    if (flag == "--fresh" && !fresh) fresh = true;
    else if (flag == "--reject" && !reject) reject = true;
    else if (flag == "--profile" && !profile) profile = true;
    else if (flag == "--mutate" && !mutate) mutate = true;
    else return failure("invalid option");
  }
  ZERO_ASSIGN(reps, parse_number<uint32_t>(argv[2], "repetitions"));
  if (!reps || reps > (profile ? 1000000u : 10000u)) return failure("invalid repetitions");
  std::ifstream in(argv[1], std::ios::binary | std::ios::ate);
  if (!in) return failure("cannot open fixture");
  const auto length = in.tellg();
  if (length <= 0 || length > std::streamoff(16u << 20)) return failure("invalid fixture size");
  std::vector<uint8_t> bytes(size_t(length), uint8_t{});
  in.seekg(0);
  if (!in.read(reinterpret_cast<char*>(bytes.data()), length)) return failure("cannot read fixture");
  Decoder decoder;
  if (mutate) {
    constexpr char hex[] = "0123456789abcdef";
    for (size_t i = 0; i < bytes.size(); ++i) for (uint8_t bit = 0; bit < 8; ++bit) {
      bytes[i] ^= uint8_t(1u << bit);
      auto frame = decoder.decode(bytes);
      std::cout << i << ',' << unsigned(bit) << ',' << bool(frame);
      if (frame) {
        std::cout << ',' << frame->width << ',' << frame->height << ',' << frame->channels << ',';
        for (size_t j = 0; j < size_t(frame->height) * frame->stride; ++j) {
          const auto byte = frame->pixels[j];
          std::cout << hex[byte >> 4] << hex[byte & 15];
        }
      }
      std::cout << '\n';
      bytes[i] ^= uint8_t(1u << bit);
    }
    return {};
  }
  auto initial = decoder.decode(bytes);
  if (!initial && !reject) return failure("unexpected decode failure: " + initial.error().message);
  if (initial && reject) return failure("unexpected accepted WebP");
  std::vector<uint8_t> expected;
  if (initial) expected.assign(initial->pixels, initial->pixels + size_t(initial->height) * initial->stride);
  std::ofstream out(argv[3], std::ios::binary);
  if (!out || (!expected.empty() && !out.write(reinterpret_cast<const char*>(expected.data()), std::streamsize(expected.size()))))
    return failure("cannot write decoded fixture");
  if (fresh) decoder = {};
  size_t peak_live = decoder.live_bytes(), peak_reserved = decoder.reserved_bytes();
  std::cout << "sample,width,height,microseconds\n";
  for (uint32_t i = 0; i < reps; ++i) {
    Decoder empty;
    auto& active = fresh ? empty : decoder;
    const auto start = Clock::now();
    auto frame = active.decode(bytes);
    const auto end = Clock::now();
    peak_live = std::max(peak_live, active.live_bytes());
    peak_reserved = std::max(peak_reserved, active.reserved_bytes());
    if (bool(frame) == reject) return failure("WebP outcome changed");
    if (frame && (frame->width != initial->width || frame->height != initial->height ||
                  frame->channels != initial->channels || frame->stride != initial->stride ||
                  std::memcmp(frame->pixels, expected.data(), expected.size()))) return failure("WebP pixels changed");
    if (!profile) std::cout << i << ',' << (frame ? frame->width : 0) << ',' << (frame ? frame->height : 0) << ','
                            << std::chrono::duration<double, std::micro>(end - start).count() << '\n';
  }
  if (!profile) std::cerr << "workspace_live=" << peak_live << " workspace_reserved=" << peak_reserved
                          << " workspace_retained=" << decoder.reserved_bytes()
                          << " expected_bytes=" << expected.size() << " compressed_bytes=" << bytes.size()
                          << " decoder_object_bytes=" << sizeof__wuffs_webp__decoder()
                          << " excludes_transient_growth\n";
  return {};
}
}
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status ? 0 : 1;
}
