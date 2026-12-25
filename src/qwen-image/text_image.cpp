#include "qwen-image/text_image.hpp"
#include <algorithm>

namespace zero::qwen_image {
Result<std::vector<std::array<uint32_t,3>>> text_positions(uint32_t tokens, std::span<const TextImage> images) {
  std::vector<std::array<uint32_t,3>> out;
  out.reserve(tokens);
  uint32_t next=0;
  const auto text_until=[&](uint32_t end) {
    for (;out.size()<end;++next) out.push_back({next,next,next});
  };
  for (const TextImage& image:images) {
    const uint64_t count=uint64_t(image.height)*image.width;
    if (!count || image.start<out.size() || image.start>tokens || count>tokens-image.start)
      return failure("Qwen-Image text: a picture lies outside the prompt or over another",ErrorCode::validation);
    text_until(image.start);
    for (uint32_t row=0;row<image.height;++row)
      for (uint32_t column=0;column<image.width;++column) out.push_back({next,next+row,next+column});
    next+=std::max(image.height,image.width);
  }
  text_until(tokens);
  return out;
}

Status check_images(std::span<const TextImage> images, uint32_t hidden, uint32_t layers) {
  for (const TextImage& image:images) {
    const size_t values=size_t(image.height)*image.width*hidden;
    if (image.rows.size()!=values || image.deep.size()>layers ||
        std::ranges::any_of(image.deep,[&](const auto& rows) { return rows.size()!=values; }))
      return failure("Qwen-Image text: a picture's rows do not fit the encoder",ErrorCode::validation);
  }
  return {};
}
}
