#include "qwen-vl/decode.hpp"
#include "qwen-vl/codec.hpp"
#include <algorithm>
#include <functional>
#include <limits>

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
[[nodiscard]] Result<bool> read_webp_opacity(std::span<const uint8_t> bytes) {
  if (bytes.size() < 12) return failure("truncated WebP RIFF header", ErrorCode::validation);
  const auto size = wuffs_base__peek_u32le__no_bounds_check(bytes.data() + 4);
  if (uint64_t(size) + 8 != bytes.size())
    return failure("invalid WebP RIFF size", ErrorCode::validation);
  auto chunks = bytes.subspan(12);
  bool found_image = false, lossy = false, has_alpha = false;
  while (!chunks.empty()) {
    if (chunks.size() < 8) return failure("truncated WebP chunk header", ErrorCode::validation);
    const auto tag = std::string_view(reinterpret_cast<const char*>(chunks.data()), 4);
    if (tag == "ANIM" || tag == "ANMF") return failure("animated WebP is unsupported", ErrorCode::unsupported);
    if (tag == "ALPH") has_alpha = true;
    if (tag == "VP8 " || tag == "VP8L") {
      if (found_image) return failure("multiple WebP image chunks", ErrorCode::validation);
      found_image = true;
      lossy = tag == "VP8 ";
    }
    const auto chunk_size = wuffs_base__peek_u32le__no_bounds_check(chunks.data() + 4);
    const auto stride = uint64_t(chunk_size) + (chunk_size & 1u) + 8;
    if (stride > chunks.size()) return failure("truncated WebP chunk body", ErrorCode::validation);
    chunks = chunks.subspan(static_cast<size_t>(stride));
  }
  if (!found_image) return failure("missing WebP image chunk", ErrorCode::validation);
  return lossy && !has_alpha;
}

bool overlaps(std::span<const uint8_t> a, std::span<const uint8_t> b) {
  if (a.empty() || b.empty()) return false;
  const std::less<const uint8_t*> before;
  return before(a.data(), b.data() + b.size()) && before(b.data(), a.data() + a.size());
}

void resize_workspace(std::vector<uint8_t>& buffer, size_t size) {
  // Growing needs fresh storage only. Releasing the old allocation first
  // avoids copying its pixels and overlapping the old and new workspaces.
  if (size > buffer.capacity()) buffer = std::vector<uint8_t>{};
  buffer.resize(size);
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

Result<PixelView> decode_image(std::span<const uint8_t> bytes, DecodeWorkspace& workspace, ImageLabels labels) {
  if (overlaps(bytes, workspace.pixels) || overlaps(bytes, workspace.scratch))
    return failure("compressed image aliases decode workspace");

  ZERO_ASSIGN(source, read_image_source(bytes, labels));
  auto& codec = *source.decoder;
  const auto [format, width, height] = source.header;
  using enum ImageFormat;
  if (format != png && format != jpeg && format != gif && format != webp)
    return failure(std::string(source.name) + " pixel decode is disabled", ErrorCode::unsupported);
  bool webp_opaque = false;
  if (format == webp) {
    ZERO_ASSIGN(opaque_container, read_webp_opacity(bytes));
    webp_opaque = opaque_container;
  }

  auto frame = wuffs_base__null_frame_config();
  ZERO_CHECK(check_status(codec.decode_frame_config(&frame, &source.input), source.name, "frame header"));
  const auto canvas = source.config.pixcfg.bounds();
  const auto bounds = frame.bounds();
  if (bounds.is_empty() || !canvas.contains_rect(bounds))
    return failure(std::string(source.name) + " frame lies outside its canvas", ErrorCode::validation);
  const bool full_canvas = bounds.equals(canvas);
  // VP8 carries alpha only in a separate RIFF chunk. VP8L can carry alpha in its bitstream.
  const bool opaque = full_canvas && (format == webp ? webp_opaque :
      source.config.first_frame_is_opaque() && frame.opaque_within_bounds());
  // Four-byte output enables Wuffs' vectorized YCbCr conversion. Resize
  // reads RGB at this stride, so there is no separate compaction pass.
  const bool color_jpeg = format == jpeg && source.config.pixcfg.pixel_format().repr != WUFFS_BASE__PIXEL_FORMAT__Y;
  const uint32_t channels = opaque && !color_jpeg ? 3 : 4;
  const uint32_t pixel_type = channels == 3 ? WUFFS_BASE__PIXEL_FORMAT__RGB : WUFFS_BASE__PIXEL_FORMAT__RGBA_NONPREMUL;

  const uint64_t pixel_bytes = uint64_t(width) * height * channels;
  const auto required = codec.workbuf_len();
  if (pixel_bytes > std::numeric_limits<size_t>::max() || required.is_empty() ||
      required.max_incl > kMaxScratchBytes || required.max_incl > std::numeric_limits<size_t>::max())
    return failure(std::string(source.name) + " decode workspace exceeds limits", ErrorCode::unsupported);
  resize_workspace(workspace.pixels, static_cast<size_t>(pixel_bytes));
  resize_workspace(workspace.scratch, static_cast<size_t>(required.max_incl));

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
  return PixelView{source.header, channels, stride, workspace.pixels};
}
}
