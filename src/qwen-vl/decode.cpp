#include "qwen-vl/decode.hpp"
#include "qwen-vl/codec.hpp"
#include <algorithm>
#include <array>
#include <functional>
#include <limits>
#include <new>

namespace zero::vl {
namespace {
constexpr uint64_t kMaxScratchBytes = 256u << 20;

[[nodiscard]] Status check_status(wuffs_base__status status, std::string_view name,
                                  std::string_view stage) {
  if (!status.is_ok())
    return failure(std::string(name) + " " + std::string(stage) + ": " + status.message(), ErrorCode::validation);
  return {};
}

// RIFF chunks after the image may include metadata or animation records that
// the codec's first-frame decode does not visit. Skip payloads using their sizes.
struct WebpChunks {
  bool opaque = false, extended_lossless = false;
  std::span<const uint8_t> image_chunk;
};

[[nodiscard]] Result<WebpChunks> read_webp_chunks(std::span<const uint8_t> bytes) {
  if (bytes.size() < 12) return failure("truncated WebP RIFF header", ErrorCode::validation);
  const auto size = wuffs_base__peek_u32le__no_bounds_check(bytes.data() + 4);
  if (uint64_t(size) + 8 != bytes.size()) return failure("invalid WebP RIFF size", ErrorCode::validation);
  auto chunks = bytes.subspan(12);
  bool first = true, extended = false, found_image = false, lossy = false, has_alpha = false;
  std::span<const uint8_t> image;
  while (!chunks.empty()) {
    if (chunks.size() < 8) return failure("truncated WebP chunk header", ErrorCode::validation);
    const auto tag = std::string_view(reinterpret_cast<const char*>(chunks.data()), 4);
    const auto chunk_size = wuffs_base__peek_u32le__no_bounds_check(chunks.data() + 4);
    const auto stride = uint64_t(chunk_size) + (chunk_size & 1u) + 8;
    if (stride > chunks.size()) return failure("truncated WebP chunk body", ErrorCode::validation);
    if ((chunk_size & 1u) && chunks[size_t(stride - 1)] != 0)
      return failure("invalid WebP chunk padding", ErrorCode::validation);
    if (tag == "VP8X") {
      if (!first || extended || chunk_size != 10) return failure("invalid WebP extended header", ErrorCode::validation);
      extended = true;
    }
    if (tag == "ANIM" || tag == "ANMF") return failure("animated WebP is unsupported", ErrorCode::unsupported);
    if (tag == "ICCP" && (found_image || has_alpha)) return failure("misordered WebP color profile", ErrorCode::validation);
    if (tag == "ALPH") {
      if (found_image || has_alpha) return failure("invalid WebP alpha chunk", ErrorCode::validation);
      has_alpha = true;
    }
    if (tag == "VP8 " || tag == "VP8L") {
      if (found_image) return failure("multiple WebP image chunks", ErrorCode::validation);
      found_image = true;
      lossy = tag == "VP8 ";
      if (!lossy && has_alpha) return failure("lossless WebP has a separate alpha chunk", ErrorCode::validation);
      image = chunks.first(size_t(stride));
    }
    chunks = chunks.subspan(size_t(stride));
    first = false;
  }
  if (!found_image) return failure("missing WebP image chunk", ErrorCode::validation);
  return WebpChunks{lossy && !has_alpha, extended && !lossy, image};
}

[[nodiscard]] Result<ImageSource> simple_webp_source(std::span<const uint8_t> image, ImageHeader expected) {
  auto codec = webp_decoder();
  if (!codec) return failure("cannot allocate WebP decoder", ErrorCode::internal);
  std::array<uint8_t, 12> header{'R','I','F','F',0,0,0,0,'W','E','B','P'};
  const auto riff_size = uint32_t(4 + image.size());
  for (size_t i = 0; i < 4; ++i) header[4 + i] = uint8_t(riff_size >> (8 * i));
  auto input = wuffs_base__ptr_u8__reader(header.data(), header.size(), false);
  wuffs_base__image_config config{};
  const auto first = codec->decode_image_config(&config, &input);
  if (first.repr != wuffs_base__suspension__short_read || input.meta.ri != input.meta.wi)
    return failure("invalid synthetic WebP header state", ErrorCode::internal);
  // Feed the original VP8L chunk directly after the synthetic header; the payload is never copied.
  input = wuffs_base__ptr_u8__reader(const_cast<uint8_t*>(image.data()), image.size(), true);
  input.meta.pos = header.size();
  ZERO_CHECK(check_status(codec->decode_image_config(&config, &input), "WebP", "lossless header"));
  if (config.pixcfg.width() != expected.width || config.pixcfg.height() != expected.height)
    return failure("WebP canvas and lossless image dimensions differ", ErrorCode::validation);
  return ImageSource{expected, "WebP", std::move(codec), input, config};
}

bool overlaps(std::span<const uint8_t> a, std::span<const uint8_t> b) {
  if (a.empty() || b.empty()) return false;
  const std::less<const uint8_t*> before;
  return before(a.data(), b.data() + b.size()) && before(b.data(), a.data() + a.size());
}


void initialize_canvas_border(std::span<uint8_t> pixels, size_t stride, uint32_t channels,
                              wuffs_base__rect_ie_u32 frame) {
  const auto top = size_t(frame.min_incl_y) * stride;
  const auto bottom = size_t(frame.max_excl_y) * stride;
  const auto left = size_t(frame.min_incl_x) * channels;
  const auto right = size_t(frame.max_excl_x) * channels;
  std::ranges::fill(pixels.first(top), uint8_t{0});
  std::ranges::fill(pixels.subspan(bottom), uint8_t{0});
  for (size_t y = top; y < bottom; y += stride) {
    std::ranges::fill(pixels.subspan(y, left), uint8_t{0});
    std::ranges::fill(pixels.subspan(y + right, stride - right), uint8_t{0});
  }
}
}

Status DecodeBuffer::resize_uninitialized(size_t size) {
  if (size > size_t(std::numeric_limits<std::ptrdiff_t>::max()))
    return failure("decode workspace exceeds addressable size", ErrorCode::unsupported);
  if (size > capacity_) {
    if (borrowed_) return failure("borrowed decode buffer is too small", ErrorCode::validation);
    // No contents survive growth; release first to avoid overlapping allocations.
    data_.reset();
    size_ = capacity_ = 0;
    auto* bytes = new (std::nothrow) uint8_t[size];
    if (!bytes) return failure("cannot allocate decode workspace", ErrorCode::io);
    data_.reset(bytes);
    capacity_ = size;
  }
  size_ = size;
  return {};
}

Status DecodeBuffer::borrow(std::span<uint8_t> bytes) {
  if (bytes.empty()) return failure("borrowed decode buffer is empty", ErrorCode::validation);
  if (data_ && overlaps(bytes, {data_.get(), capacity_}))
    return failure("borrowed decode buffer aliases owned storage", ErrorCode::validation);
  data_.reset();
  external_ = bytes.data();
  borrowed_ = true;
  capacity_ = bytes.size();
  size_ = 0;
  return {};
}

Result<PixelView> decode_image(std::span<const uint8_t> bytes, DecodeWorkspace& workspace,
                               ImageLabels labels, PixelStorage* storage) {
  if (overlaps(bytes, {workspace.pixels.data(), workspace.pixels.capacity()}) ||
      overlaps(bytes, {workspace.scratch.data(), workspace.scratch.capacity()}))
    return failure("compressed image aliases decode workspace");

  ZERO_ASSIGN(source, read_image_source(bytes, labels));
  const auto [format, width, height] = source.header;
  using enum ImageFormat;
  bool webp_opaque = false;
  if (format == webp) {
    ZERO_ASSIGN(chunks, read_webp_chunks(bytes));
    webp_opaque = chunks.opaque;
    if (chunks.extended_lossless) {
      source.decoder.reset();
      ZERO_ASSIGN(simple, simple_webp_source(chunks.image_chunk, source.header));
      source = std::move(simple);
    }
  }
  auto& codec = *source.decoder;

  auto frame = wuffs_base__null_frame_config();
  ZERO_CHECK(check_status(codec.decode_frame_config(&frame, &source.input), source.name, "frame header"));
  const auto canvas = source.config.pixcfg.bounds();
  const auto bounds = frame.bounds();
  if (bounds.is_empty() || !canvas.contains_rect(bounds))
    return failure(std::string(source.name) + " frame lies outside its canvas", ErrorCode::validation);
  const bool full_canvas = bounds.equals(canvas);
  // The parsed PNG IHDR stores its interlace method at byte 28.
  const bool interlaced_png = format == png && bytes.size() > 28 && bytes[28] == 1;
  // VP8 carries alpha only in a separate RIFF chunk. VP8L can carry alpha in its bitstream.
  // The supported binary Netpbm variants (P5/P6) have no alpha channel.
  const bool opaque = full_canvas && (format == netpbm || (format == webp ? webp_opaque :
      source.config.first_frame_is_opaque() && frame.opaque_within_bounds()));
  // Four-byte output accelerates color JPEG and interlaced PNG conversion.
  // Resize reads RGB at this stride, so there is no separate compaction pass.
  const bool color_jpeg = format == jpeg && source.config.pixcfg.pixel_format().repr != WUFFS_BASE__PIXEL_FORMAT__Y;
  const uint32_t channels = opaque && !color_jpeg && !interlaced_png ? 3 : 4;
  const uint32_t pixel_type = channels == 3 ? WUFFS_BASE__PIXEL_FORMAT__RGB : WUFFS_BASE__PIXEL_FORMAT__RGBA_NONPREMUL;

  const uint64_t pixel_bytes = uint64_t(width) * height * channels;
  const auto required = codec.workbuf_len();
  // Repeated medium PNGs benefit from full-frame scratch; fresh and large ones use two rows.
  const bool promote = format == png && required.max_incl <= (2u << 20) &&
      (interlaced_png || workspace.last_png_scratch_max == required.max_incl);
  const uint64_t scratch_bytes = format == png && required.max_incl > (256u << 10) && !promote
      ? required.min_incl : required.max_incl;
  if (pixel_bytes > std::numeric_limits<size_t>::max() || required.is_empty() ||
      scratch_bytes > kMaxScratchBytes || scratch_bytes > std::numeric_limits<size_t>::max())
    return failure(std::string(source.name) + " decode workspace exceeds limits", ErrorCode::unsupported);
  if (storage && pixel_bytes > workspace.pixels.capacity())
    ZERO_CHECK(storage->grow(workspace.pixels, size_t(pixel_bytes)));
  ZERO_CHECK(workspace.pixels.resize_uninitialized(static_cast<size_t>(pixel_bytes)));
  ZERO_CHECK(workspace.scratch.resize_uninitialized(static_cast<size_t>(scratch_bytes)));

  const size_t stride = size_t(width) * channels;
  if (!full_canvas) initialize_canvas_border(workspace.pixels, stride, channels, bounds);
  auto pixel_config = wuffs_base__null_pixel_config();
  pixel_config.set(pixel_type, WUFFS_BASE__PIXEL_SUBSAMPLING__NONE, width, height);
  auto pixels = wuffs_base__null_pixel_buffer();
  const auto destination = wuffs_base__make_slice_u8(workspace.pixels.data(), workspace.pixels.size());
  ZERO_CHECK(check_status(pixels.set_from_slice(&pixel_config, destination), source.name, "pixel buffer"));
  const auto scratch = wuffs_base__make_slice_u8(workspace.scratch.data(), workspace.scratch.size());
  // SRC preserves the straight RGB in transparent pixels. Callers drop alpha
  // by reading only the first three channels.
  ZERO_CHECK(check_status(codec.decode_frame(&pixels, &source.input, WUFFS_BASE__PIXEL_BLEND__SRC, scratch, nullptr),
                         source.name, "frame pixels"));
  if (pixels.pixcfg.width() != width || pixels.pixcfg.height() != height)
    return failure(std::string(source.name) + " decoded dimensions changed", ErrorCode::validation);

  const auto next = codec.decode_frame_config(nullptr, &source.input);
  if (next.is_ok()) return failure("animated " + std::string(source.name) + " is unsupported", ErrorCode::unsupported);
  if (next.repr != wuffs_base__note__end_of_data)
    ZERO_CHECK(check_status(next, source.name, "after first frame"));
  workspace.last_png_scratch_max = format == png ? required.max_incl : 0;
  return PixelView{source.header, channels, stride, workspace.pixels};
}
}
