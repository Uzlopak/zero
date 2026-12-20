#include "qwen-vl/codec.hpp"
#include "model/projector.hpp"
#include <algorithm>
#include <cstdlib>

namespace zero::vl {
namespace {
using enum ImageFormat;
constexpr ImageFormatInfo kFormats[] = {
    {bmp, WUFFS_BASE__FOURCC__BMP, "BMP", {".bmp"}, {"image/bmp", "image/x-ms-bmp"}, "BMP"},
    {etc2, WUFFS_BASE__FOURCC__ETC2, "ETC2", {".pkm"}, {"image/x-pkm"}, "PKM 1.0 or 2.0"},
    {gif, WUFFS_BASE__FOURCC__GIF, "GIF", {".gif"}, {"image/gif"}, "GIF87a or GIF89a, single frame"},
    {handsum, WUFFS_BASE__FOURCC__HNSM, "Handsum", {".handsum"}, {"image/x-handsum"}, "Handsum preview"},
    {jpeg, WUFFS_BASE__FOURCC__JPEG, "JPEG", {".jpeg", ".jpg", ".jpe"}, {"image/jpeg"}, "baseline or progressive"},
    {nie, WUFFS_BASE__FOURCC__NIE, "NIE", {".nie"}, {"image/x-nie"}, "still NIE"},
    {netpbm, WUFFS_BASE__FOURCC__NPBM, "Netpbm", {".pgm", ".ppm", ".pnm"},
     {"image/x-portable-graymap", "image/x-portable-pixmap", "image/x-portable-anymap"}, "binary P5 or P6"},
    {png, WUFFS_BASE__FOURCC__PNG, "PNG", {".png"}, {"image/png"}, "PNG"},
    {qoi, WUFFS_BASE__FOURCC__QOI, "QOI", {".qoi"}, {"image/qoi", "image/x-qoi"}, "RGB or RGBA"},
    {tga, WUFFS_BASE__FOURCC__TGA, "TGA", {".tga"}, {"image/x-tga", "image/x-targa"}, "Targa"},
    {thumbhash, WUFFS_BASE__FOURCC__TH, "ThumbHash", {".thumbhash"}, {"image/x-thumbhash"}, "signature-prefixed preview"},
    {wbmp, WUFFS_BASE__FOURCC__WBMP, "WBMP", {".wbmp"}, {"image/vnd.wap.wbmp"}, "monochrome type 0"},
    {webp, WUFFS_BASE__FOURCC__WEBP, "WebP", {".webp"}, {"image/webp"}, "still lossy, lossless or extended"},
};

template<class Codec>
wuffs_base__image_decoder::unique_ptr initialize_decoder(size_t size) {
  auto* codec = static_cast<Codec*>(std::malloc(size));
  if (!codec) return {};
  // Wuffs initializes its public state and overwrites internal buffers before reading them.
  if (!codec->initialize(size, WUFFS_VERSION, WUFFS_INITIALIZE__LEAVE_INTERNAL_BUFFERS_UNINITIALIZED).is_ok()) {
    std::free(codec);
    return {};
  }
  return wuffs_base__image_decoder::unique_ptr(codec->upcast_as__wuffs_base__image_decoder());
}

wuffs_base__image_decoder::unique_ptr decoder(ImageFormat format) {
  switch (format) {
    case bmp: return wuffs_bmp__decoder::alloc_as__wuffs_base__image_decoder();
    case etc2: return wuffs_etc2__decoder::alloc_as__wuffs_base__image_decoder();
    case gif: return initialize_decoder<wuffs_gif__decoder>(sizeof__wuffs_gif__decoder());
    case handsum: return initialize_decoder<wuffs_handsum__decoder>(sizeof__wuffs_handsum__decoder());
    case jpeg: return wuffs_jpeg__decoder::alloc_as__wuffs_base__image_decoder();
    case nie: return wuffs_nie__decoder::alloc_as__wuffs_base__image_decoder();
    case netpbm: return wuffs_netpbm__decoder::alloc_as__wuffs_base__image_decoder();
    case png: return wuffs_png__decoder::alloc_as__wuffs_base__image_decoder();
    case qoi: return wuffs_qoi__decoder::alloc_as__wuffs_base__image_decoder();
    case tga: return wuffs_targa__decoder::alloc_as__wuffs_base__image_decoder();
    case thumbhash: return wuffs_thumbhash__decoder::alloc_as__wuffs_base__image_decoder();
    case wbmp: return wuffs_wbmp__decoder::alloc_as__wuffs_base__image_decoder();
    case webp: return webp_decoder();
  }
  return wuffs_base__image_decoder::unique_ptr(nullptr);
}

bool equals_ascii(std::string_view a, std::string_view b) {
  const auto lower = [](char c) { return c >= 'A' && c <= 'Z' ? char(c + ('a' - 'A')) : c; };
  return std::ranges::equal(a, b, [&](char x, char y) { return lower(x) == lower(y); });
}

std::string_view extension(std::string_view name) {
  const auto separator = name.find_last_of("/\\");
  if (separator != name.npos) name.remove_prefix(separator + 1);
  const auto dot = name.find_last_of('.');
  return dot == name.npos ? std::string_view{} : name.substr(dot);
}

bool has_label(const auto& labels, std::string_view value) {
  return !value.empty() && std::ranges::any_of(labels, [&](auto label) { return equals_ascii(label, value); });
}

[[nodiscard]] Status check_labels(const ImageFormatInfo& info, ImageLabels labels, uint8_t discriminator) {
  const auto ext = extension(labels.filename);
  const auto mime = labels.mime_type;
  if (!mime.empty() && !has_label(info.mime_types, mime))
    return failure("image MIME type does not match " + std::string(info.name));
  for (const auto& candidate : kFormats) {
    if (candidate.format != info.format && has_label(candidate.extensions, ext))
      return failure("image filename extension does not match " + std::string(info.name));
  }
  if (info.format == netpbm) {
    const auto variant = discriminator == '5' ? 0u : 1u;
    if (equals_ascii(ext, info.extensions[1u - variant]) ||
        equals_ascii(mime, info.mime_types[1u - variant]))
      return failure("Netpbm label does not match the binary P5/P6 variant");
  }
  return {};
}
}

std::span<const ImageFormatInfo> image_formats() { return kFormats; }

wuffs_base__image_decoder::unique_ptr webp_decoder() {
  // Avoid clearing the 3 MiB VP8 workspace on each still or extended-header retry.
  return initialize_decoder<wuffs_webp__decoder>(sizeof__wuffs_webp__decoder());
}

Result<const ImageFormatInfo*> identify_image(std::span<const uint8_t> bytes, ImageLabels labels) {
  if (bytes.empty() || bytes.size() > max_image_bytes) return failure("invalid compressed image size");
  // Wuffs' reader takes a mutable pointer. Its image decoders only read the source bytes.
  auto input = wuffs_base__ptr_u8__reader(const_cast<uint8_t*>(bytes.data()), bytes.size(), true);
  const int32_t guess = wuffs_base__magic_number_guess_fourcc(input.reader_slice(), true);
  const auto it = std::ranges::find(kFormats, uint32_t(guess), &ImageFormatInfo::fourcc);
  if (it == std::end(kFormats)) return failure("unrecognized or unsupported still-image signature", ErrorCode::unsupported);
  const auto& info = *it;
  ZERO_CHECK(check_labels(info, labels, bytes.size() >= 2 ? bytes[1] : 0));
  // The animated NIE container shares three signature bytes with still NIE.
  if (info.format == nie && bytes.size() >= 4 && bytes[3] == 'A')
    return failure("animated NIE is unsupported", ErrorCode::unsupported);
  if (info.format == webp && bytes.size() >= 21 &&
      std::ranges::equal(bytes.subspan(12, 4), std::string_view("VP8X")) && (bytes[20] & 0x02u))
    return failure("animated WebP is unsupported", ErrorCode::unsupported);

  return &info;
}

Result<ImageSource> read_image_source(std::span<const uint8_t> bytes, ImageLabels labels) {
  ZERO_ASSIGN(identified, identify_image(bytes, labels));
  const auto& info = *identified;
  auto input = wuffs_base__ptr_u8__reader(const_cast<uint8_t*>(bytes.data()), bytes.size(), true);
  auto codec = decoder(info.format);
  if (!codec) return failure("cannot allocate " + std::string(info.name) + " decoder", ErrorCode::internal);
  if (info.format == gif) {
    for (const auto quirk : {WUFFS_GIF__QUIRK_IMAGE_BOUNDS_ARE_STRICT, WUFFS_GIF__QUIRK_REJECT_EMPTY_FRAME,
                             WUFFS_GIF__QUIRK_REJECT_EMPTY_PALETTE}) {
      const auto status = codec->set_quirk(quirk, 1);
      if (!status.is_ok()) return failure("cannot configure GIF decoder", ErrorCode::internal);
    }
  }
  wuffs_base__image_config config{};
  // QOI's channel count is a hint. Wuffs would discard alpha from later RGBA
  // opcodes with a three-channel hint. Override only the header, then resume
  // from the original payload so the returned source owns no temporary bytes.
  std::array<uint8_t, 14> qoi_header;
  const bool qoi_rgb = info.format == qoi && bytes.size() >= qoi_header.size() && bytes[12] == 3;
  if (qoi_rgb) {
    std::ranges::copy(bytes.first(qoi_header.size()), qoi_header.begin());
    qoi_header[12] = 4;
    input = wuffs_base__ptr_u8__reader(qoi_header.data(), qoi_header.size(), false);
  }
  const auto status = codec->decode_image_config(&config, &input);
  if (!status.is_ok())
    return failure("invalid " + std::string(info.name) + " header: " + status.message(), ErrorCode::validation);
  if (qoi_rgb) {
    if (input.meta.ri != qoi_header.size()) return failure("invalid normalized QOI header", ErrorCode::validation);
    const auto payload = bytes.subspan(qoi_header.size());
    input = wuffs_base__ptr_u8__reader(const_cast<uint8_t*>(payload.data()), payload.size(), true);
    input.meta.pos = qoi_header.size();
  }
  const auto width = config.pixcfg.width(), height = config.pixcfg.height();
  if (!width || !height || uint64_t(width) * height > 32'000'000 ||
      std::max(width, height) > 200 * uint64_t(std::min(width, height)))
    return failure("image dimensions exceed size or aspect ratio limits", ErrorCode::validation);
  return ImageSource{{info.format, width, height}, info.name, std::move(codec), input, config};
}

Result<ImageHeader> inspect_image(std::span<const uint8_t> bytes, ImageLabels labels) {
  ZERO_ASSIGN(source, read_image_source(bytes, labels));
  return source.header;
}
}
