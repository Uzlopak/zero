// Build twice: direct Wuffs frame API and the native wrapper, with identical frame checks.
#include "core/status.hpp"
#include <wuffs-v0.4.c>
extern "C" size_t sizeof__wuffs_bmp__decoder(void);
extern "C" size_t sizeof__wuffs_targa__decoder(void);
extern "C" size_t sizeof__wuffs_netpbm__decoder(void);
extern "C" size_t sizeof__wuffs_qoi__decoder(void);
extern "C" size_t sizeof__wuffs_wbmp__decoder(void);
extern "C" size_t sizeof__wuffs_etc2__decoder(void);
extern "C" size_t sizeof__wuffs_handsum__decoder(void);
extern "C" size_t sizeof__wuffs_nie__decoder(void);
extern "C" size_t sizeof__wuffs_thumbhash__decoder(void);
#ifndef ZERO_VL_EXTRA_REFERENCE
#include "qwen-vl/decode.hpp"
#else
#include <memory>
#include <new>
#endif
#include <algorithm>
#include <array>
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
#ifdef ZERO_VL_EXTRA_REFERENCE
struct Buffer {
  std::unique_ptr<uint8_t[]> memory;
  size_t capacity = 0;
  [[nodiscard]] Status reserve(size_t bytes) {
    if (bytes <= capacity) return {};
    memory.reset(); capacity = 0;
    auto* p = new (std::nothrow) uint8_t[bytes];
    if (!p) return failure("cannot allocate image workspace");
    memory.reset(p); capacity = bytes; return {};
  }
};
#endif
struct Decoder {
#ifdef ZERO_VL_EXTRA_REFERENCE
  Buffer pixels, scratch;
  size_t live_bytes() const { return pixels.capacity + scratch.capacity; }
  size_t reserved_bytes() const { return live_bytes(); }
  [[nodiscard]] Result<Frame> decode(std::span<const uint8_t> data) {
    if (data.empty() || data.size() > (16u << 20)) return failure("invalid image size");
    const auto signature = wuffs_base__magic_number_guess_fourcc(
        wuffs_base__make_slice_u8(const_cast<uint8_t*>(data.data()), data.size()), true);
    wuffs_base__image_decoder::unique_ptr codec;
    if (signature == WUFFS_BASE__FOURCC__BMP) codec = wuffs_bmp__decoder::alloc_as__wuffs_base__image_decoder();
    else if (signature == WUFFS_BASE__FOURCC__TGA) codec = wuffs_targa__decoder::alloc_as__wuffs_base__image_decoder();
    else if (signature == WUFFS_BASE__FOURCC__NPBM) codec = wuffs_netpbm__decoder::alloc_as__wuffs_base__image_decoder();
    else if (signature == WUFFS_BASE__FOURCC__QOI) codec = wuffs_qoi__decoder::alloc_as__wuffs_base__image_decoder();
    else if (signature == WUFFS_BASE__FOURCC__WBMP) codec = wuffs_wbmp__decoder::alloc_as__wuffs_base__image_decoder();
    else if (signature == WUFFS_BASE__FOURCC__ETC2) codec = wuffs_etc2__decoder::alloc_as__wuffs_base__image_decoder();
    else if (signature == WUFFS_BASE__FOURCC__HNSM) codec = wuffs_handsum__decoder::alloc_as__wuffs_base__image_decoder();
    else if (signature == WUFFS_BASE__FOURCC__NIE) codec = wuffs_nie__decoder::alloc_as__wuffs_base__image_decoder();
    else if (signature == WUFFS_BASE__FOURCC__TH) codec = wuffs_thumbhash__decoder::alloc_as__wuffs_base__image_decoder();
    else return failure("unsupported benchmark signature");
    if (!codec) return failure("cannot allocate decoder");
    auto input = wuffs_base__ptr_u8__reader(const_cast<uint8_t*>(data.data()), data.size(), true);
    wuffs_base__image_config config{};
    std::array<uint8_t, 14> qoi_header{};
    const bool normalize_qoi = signature == WUFFS_BASE__FOURCC__QOI && data.size() >= qoi_header.size() && data[12] == 3;
    if (normalize_qoi) {
      std::copy_n(data.begin(), qoi_header.size(), qoi_header.begin());
      qoi_header[12] = 4;
      input = wuffs_base__ptr_u8__reader(qoi_header.data(), qoi_header.size(), false);
    }
    if (!codec->decode_image_config(&config, &input).is_ok()) return failure("invalid image header");
    if (normalize_qoi) {
      input = wuffs_base__ptr_u8__reader(const_cast<uint8_t*>(data.data() + qoi_header.size()),
                                         data.size() - qoi_header.size(), true);
      input.meta.pos = qoi_header.size();
    }
    const uint32_t width = config.pixcfg.width(), height = config.pixcfg.height();
    if (!width || !height || uint64_t(width) * height > 32000000 ||
        std::max(width, height) > 200 * uint64_t(std::min(width, height))) return failure("invalid image dimensions");
    auto frame = wuffs_base__null_frame_config();
    if (!codec->decode_frame_config(&frame, &input).is_ok()) return failure("invalid image frame header");
    const auto canvas = config.pixcfg.bounds(), bounds = frame.bounds();
    if (bounds.is_empty() || !canvas.contains_rect(bounds)) return failure("invalid image frame bounds");
    const bool full = bounds.equals(canvas);
    const bool opaque = full && signature != WUFFS_BASE__FOURCC__QOI && (signature == WUFFS_BASE__FOURCC__NPBM ||
                                 (config.first_frame_is_opaque() && frame.opaque_within_bounds()));
    const uint32_t channels = opaque ? 3 : 4;
    const size_t stride = size_t(width) * channels, bytes = stride * height;
    const auto needed = codec->workbuf_len();
    if (needed.is_empty() || needed.max_incl > (256u << 20)) return failure("invalid image scratch size");
    ZERO_CHECK(pixels.reserve(bytes));
    ZERO_CHECK(scratch.reserve(size_t(needed.max_incl)));
    if (!full) std::memset(pixels.memory.get(), 0, bytes);
    auto cfg = wuffs_base__null_pixel_config();
    cfg.set(channels == 3 ? WUFFS_BASE__PIXEL_FORMAT__RGB : WUFFS_BASE__PIXEL_FORMAT__RGBA_NONPREMUL,
            WUFFS_BASE__PIXEL_SUBSAMPLING__NONE, width, height);
    auto output = wuffs_base__null_pixel_buffer();
    if (!output.set_from_slice(&cfg, wuffs_base__make_slice_u8(pixels.memory.get(), bytes)).is_ok())
      return failure("invalid image pixel buffer");
    if (!codec->decode_frame(&output, &input, WUFFS_BASE__PIXEL_BLEND__SRC,
                             wuffs_base__make_slice_u8(scratch.memory.get(), size_t(needed.max_incl)), nullptr).is_ok())
      return failure("invalid image pixels");
    const auto next = codec->decode_frame_config(nullptr, &input);
    if (next.is_ok() || next.repr != wuffs_base__note__end_of_data) return failure("multiple or invalid image frames");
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
  if (argc < 4 || argc > 8) return failure("usage: vision_stage_extra_formats IMAGE REPS OUTPUT [--fresh] [--reject] [--profile] [--mutate]");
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
  if (bool(initial) == reject) return failure("unexpected reference outcome");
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
    if (bool(frame) == reject) return failure("image outcome changed");
    if (frame && (frame->width != initial->width || frame->height != initial->height ||
                  frame->channels != initial->channels || frame->stride != initial->stride ||
                  std::memcmp(frame->pixels, expected.data(), expected.size()))) return failure("image pixels changed");
    if (!profile) std::cout << i << ',' << (frame ? frame->width : 0) << ',' << (frame ? frame->height : 0) << ','
                            << std::chrono::duration<double, std::micro>(end - start).count() << '\n';
  }
  if (!profile) std::cerr << "workspace_live=" << peak_live << " workspace_reserved=" << peak_reserved
                          << " workspace_retained=" << decoder.reserved_bytes()
                          << " expected_bytes=" << expected.size() << " compressed_bytes=" << bytes.size()
                          << " decoder_object_bytes=" <<
      (bytes.size() >= 2 && bytes[0] == 'B' && bytes[1] == 'M' ? sizeof__wuffs_bmp__decoder() :
       bytes.size() >= 2 && bytes[0] == 'P' && (bytes[1] == '5' || bytes[1] == '6') ?
           sizeof__wuffs_netpbm__decoder() : bytes.size() >= 4 && !std::memcmp(bytes.data(), "qoif", 4) ?
           sizeof__wuffs_qoi__decoder() : bytes.size() >= 4 && !std::memcmp(bytes.data(), "PKM ", 4) ?
           sizeof__wuffs_etc2__decoder() : bytes.size() >= 4 && bytes[0] == 0x6e && bytes[1] == 0xc3 &&
           bytes[2] == 0xaf && bytes[3] == 'E' ? sizeof__wuffs_nie__decoder() :
           bytes.size() >= 3 && bytes[0] == 0xc3 && bytes[1] == 0xbe && bytes[2] == 0xfe ? sizeof__wuffs_thumbhash__decoder() :
           bytes.size() >= 2 && bytes[0] == 0xfe &&
           (bytes[1] == 0xd6 || bytes[1] == 0xd7) ?
           sizeof__wuffs_handsum__decoder() : bytes.size() >= 2 && bytes[0] == 0 && bytes[1] == 0 &&
           wuffs_base__magic_number_guess_fourcc(wuffs_base__make_slice_u8(bytes.data(), bytes.size()), true) == WUFFS_BASE__FOURCC__WBMP ?
           sizeof__wuffs_wbmp__decoder() : sizeof__wuffs_targa__decoder())
                          << " excludes_transient_growth\n";
  return {};
}
}
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status ? 0 : 1;
}
