#pragma once
#include "core/status.hpp"
#include <array>
#include <span>

namespace zero::vl {
enum class ImageFormat { bmp, etc2, gif, handsum, jpeg, nie, netpbm, png, qoi, tga, thumbhash, wbmp, webp };

struct ImageFormatInfo {
  ImageFormat format;
  uint32_t fourcc;
  std::string_view name;
  std::array<std::string_view, 3> extensions;
  std::array<std::string_view, 3> mime_types;
  std::string_view variants;
};

struct ImageLabels {
  std::string_view filename, mime_type;
};

struct ImageHeader {
  ImageFormat format;
  uint32_t width, height;

  bool operator==(const ImageHeader&) const = default;
};

std::span<const ImageFormatInfo> image_formats();

// Check labels before a byte-keyed cache lookup, without allocating a decoder.
[[nodiscard]] Result<const ImageFormatInfo*> identify_image(std::span<const uint8_t> bytes, ImageLabels labels = {});

// Inspects the compressed header and enforces size, dimensions and explicit MIME labels.
// Recognized filename extensions must agree with the byte-derived format. Full pixel
// and frame validation belong to the decoder.
[[nodiscard]] Result<ImageHeader> inspect_image(std::span<const uint8_t> bytes, ImageLabels labels = {});
}
