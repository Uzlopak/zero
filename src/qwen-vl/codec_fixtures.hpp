#pragma once
#include <array>
#include <string_view>

namespace zero::vl::fixtures {
struct StillImage {
  const char* path;
  std::string_view mime;
};
inline constexpr std::array images{
    StillImage{"tests/vision/still-lossless.webp", "image/webp"},
    StillImage{"tests/vision/still-lossy.webp", "image/webp"},
    StillImage{"tests/vision/still-lossy-alpha.webp", "image/webp"},
    StillImage{"tests/vision/still-alpha.webp", "image/webp"},
    StillImage{"tests/vision/extra-formats/alpha-v4.bmp", "image/bmp"},
    StillImage{"tests/vision/extra-formats/rgb-rle.tga", "image/x-tga"},
    StillImage{"tests/vision/extra-formats/endpoints-16.pgm", "image/x-portable-graymap"},
    StillImage{"tests/vision/extra-formats/pattern-640x480.ppm", "image/x-portable-pixmap"},
    StillImage{"tests/vision/extra-formats/unhinted-alpha.qoi", "image/qoi"},
    StillImage{"tests/vision/extra-formats/pattern-640x480.wbmp", "image/vnd.wap.wbmp"},
    StillImage{"tests/vision/extra-formats/alpha-cropped.pkm", "image/x-pkm"},
    StillImage{"tests/vision/extra-formats/bricks-color.c3q2.handsum", "image/x-handsum"},
    StillImage{"tests/vision/extra-formats/pattern-640x480-p4.nie", "image/x-nie"},
    StillImage{"tests/vision/extra-formats/upstream.thumbhash", "image/x-thumbhash"},
    StillImage{"tests/vision/single-frame.gif", "image/gif"},
    StillImage{"tests/vision/rgb-pattern.png", "image/png"}};
}
