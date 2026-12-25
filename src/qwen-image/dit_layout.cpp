#include "qwen-image/dit_layout.hpp"
#include <algorithm>

namespace zero::qwen_image {
void append_picture(std::vector<std::array<float,3>>& positions, uint32_t sequence, uint32_t height, uint32_t width) {
  for (uint32_t row=0;row<height;++row)
    for (uint32_t column=0;column<width;++column)
      positions.push_back({static_cast<float>(sequence),static_cast<float>(row)-static_cast<float>(height-height/2),
                           static_cast<float>(column)-static_cast<float>(width-width/2)});
}

Result<DitLayout> dit_layout(uint32_t text_rows, std::span<const DitImage> images) {
  DitLayout out;
  uint32_t row=0, pictures=0;
  const auto text_until=[&](uint32_t end) {
    for (;row<end;++row,++out.next) {
      out.positions.push_back({float(out.next),float(out.next),float(out.next)});
      out.visible.push_back(out.tokens());
      out.source.push_back(row);
      out.picture.push_back(0);
    }
  };
  for (const DitImage& image:images) {
    if (!image.height || !image.width || image.height%2 || image.width%2 || image.height>256 || image.width>256)
      return failure("Qwen-Image: unsupported reference picture size",ErrorCode::validation);
    const uint32_t count=image.height*image.width, slots=count/4;
    if (image.start<row || image.start>text_rows || slots>text_rows-image.start)
      return failure("Qwen-Image: a reference picture lies outside the prompt or over another",ErrorCode::validation);
    text_until(image.start);
    append_picture(out.positions,out.next,image.height,image.width);
    out.visible.insert(out.visible.end(),count,out.tokens());
    out.picture.insert(out.picture.end(),count,1);
    for (uint32_t i=0;i<count;++i) out.source.push_back(pictures++);
    out.next+=std::max(image.height,image.width);
    row+=slots;
  }
  text_until(text_rows);
  return out;
}
}
