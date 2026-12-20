// Build twice: native against Zero, reference against the pinned mtmd Wuffs helper.
#include "core/status.hpp"
#ifndef ZERO_VL_REFERENCE
#include "qwen-vl/decode.hpp"
#else
#include <climits>
#include <cstdlib>
extern "C" int wuffs_image_info_from_memory(const unsigned char*, size_t, int*, int*);
extern "C" unsigned char* wuffs_image_load_rgb_from_memory(const unsigned char*, size_t, int*, int*);
extern "C" void wuffs_image_free(void*);
#endif
#include <algorithm>
#include <chrono>
#include <cstring>
#include <fstream>
#include <iostream>
#include <memory>
#include <span>
#include <vector>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
struct Frame { uint32_t width, height, channels; size_t stride; const uint8_t* pixels; };
struct Decoder {
#ifdef ZERO_VL_REFERENCE
  std::unique_ptr<unsigned char, decltype(&wuffs_image_free)> pixels{nullptr, &wuffs_image_free};
#else
  vl::DecodeWorkspace workspace;
#endif
  [[nodiscard]] Result<Frame> decode(std::span<const uint8_t> data) {
#ifdef ZERO_VL_REFERENCE
    pixels.reset();
    if (data.empty() || data.size() > (16u << 20)) return failure("invalid compressed size");
    int width = 0, height = 0;
    if (!wuffs_image_info_from_memory(data.data(), data.size(), &width, &height) || width <= 0 || height <= 0)
      return failure("invalid image header");
    const uint64_t w = uint32_t(width), h = uint32_t(height);
    if (w * h > 32000000 || std::max(w, h) > 200 * std::min(w, h)) return failure("image dimensions exceed limits");
    int decoded_width = 0, decoded_height = 0;
    pixels.reset(wuffs_image_load_rgb_from_memory(data.data(), data.size(), &decoded_width, &decoded_height));
    if (!pixels || decoded_width != width || decoded_height != height) return failure("invalid image pixels");
    return Frame{uint32_t(width), uint32_t(height), 3, size_t(width) * 3, pixels.get()};
#else
    ZERO_ASSIGN(image, vl::decode_image(data, workspace));
    return Frame{image.header.width, image.header.height, image.channels, image.stride, image.pixels.data()};
#endif
  }
};
[[nodiscard]] Status run(int argc, char** argv) {
  if (argc != 4 && argc != 5) return failure("usage: vision_stage_decode IMAGE REPETITIONS RGB_OUTPUT [--fresh]");
  const bool fresh = argc == 5 && std::string_view(argv[4]) == "--fresh";
  if (argc == 5 && !fresh) return failure("expected --fresh");
  ZERO_ASSIGN(repetitions, parse_number<uint32_t>(argv[2], "repetitions"));
  if (!repetitions || repetitions > 10000) return failure("invalid repetition count");
  std::ifstream in(argv[1], std::ios::binary | std::ios::ate);
  if (!in) return failure("cannot open fixture", ErrorCode::io);
  const auto size = in.tellg();
  if (size <= 0 || size > std::streamoff(16u << 20)) return failure("invalid fixture size");
  std::vector<uint8_t> bytes(size_t(size), uint8_t{});
  in.seekg(0);
  if (!in.read(reinterpret_cast<char*>(bytes.data()), size)) return failure("cannot read fixture", ErrorCode::io);
  Decoder decoder;
  ZERO_ASSIGN(first, decoder.decode(bytes));
  std::vector<uint8_t> rgb(size_t(first.width) * first.height * 3);
  const auto unpack = [&](const Frame& frame, std::span<uint8_t> out) {
    for (uint32_t y = 0; y < frame.height; ++y) for (uint32_t x = 0; x < frame.width; ++x) {
      const auto* src = frame.pixels + size_t(y) * frame.stride + size_t(x) * frame.channels;
      auto* dst = out.data() + (size_t(y) * frame.width + x) * 3;
      std::memcpy(dst, src, 3);
    }
  };
  unpack(first, rgb);
  std::ofstream out(argv[3], std::ios::binary);
  if (!out.write(reinterpret_cast<const char*>(rgb.data()), std::streamsize(rgb.size())))
    return failure("cannot write reference RGB", ErrorCode::io);
  std::vector<uint8_t> actual(rgb.size());
  size_t live = 0, reserved = 0;
#ifdef ZERO_VL_REFERENCE
  decoder.pixels.reset();
#else
  if (fresh) decoder.workspace = {};
#endif
  std::cout << "sample,width,height,microseconds\n";
  for (uint32_t i = 0; i < repetitions; ++i) {
    Decoder fresh_decoder;
#ifdef ZERO_VL_REFERENCE
    auto& active = fresh_decoder;
#else
    auto& active = fresh ? fresh_decoder : decoder;
#endif
    const auto start = Clock::now();
    ZERO_ASSIGN(frame, active.decode(bytes));
    const auto end = Clock::now();
    if (frame.width != first.width || frame.height != first.height) return failure("dimensions changed");
#ifdef ZERO_VL_REFERENCE
    live = reserved = size_t(frame.width) * frame.height * 4;
#else
    live = std::max(live, active.workspace.pixels.size() + active.workspace.scratch.size());
    reserved = std::max(reserved, active.workspace.pixels.capacity() + active.workspace.scratch.capacity());
#endif
    unpack(frame, actual);
    if (actual != rgb) return failure("RGB changed between repetitions", ErrorCode::validation);
    std::cout << i << ',' << frame.width << ',' << frame.height << ','
              << std::chrono::duration<double, std::micro>(end - start).count() << '\n';
  }
  std::cerr << "observed_live_bytes=" << live << " observed_reserved_bytes=" << reserved;
#ifdef ZERO_VL_REFERENCE
  std::cerr << " excludes_reference_decoder_internal_scratch";
#else
  std::cerr << " excludes_transient_growth_and_codec_internal_storage";
#endif
  std::cerr << '\n';
  return {};
}
}
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status ? 0 : 1;
}
