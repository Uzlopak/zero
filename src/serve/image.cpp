#include "serve/request.hpp"
#include <array>

namespace zero::serve {
Result<ImageBytes> image_data_url(std::string_view url) {
  constexpr std::string_view png="data:image/png;base64,", jpeg="data:image/jpeg;base64,";
  if (url.starts_with(png)) url.remove_prefix(png.size());
  else if (url.starts_with(jpeg)) url.remove_prefix(jpeg.size());
  else return failure("image_url requires an inline base64 PNG or JPEG data URL");
  if (url.empty() || url.size()%4 || url.size()/4*3>max_image_bytes+2)
    return failure("invalid base64 image size");
  static constexpr auto table=[] {
    std::array<uint8_t,256> entries;
    entries.fill(255);
    constexpr std::string_view alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    for (size_t i=0;i<alphabet.size();++i) entries[uint8_t(alphabet[i])]=uint8_t(i);
    return entries;
  }();
  const size_t padding=url.ends_with("==")?2:url.ends_with('=')?1:0;
  url.remove_suffix(padding);
  ImageBytes data;
  data.reserve(url.size()*3/4);
  uint32_t bits=0,live=0;
  for (const char c:url) {
    const auto value=table[uint8_t(c)];
    if (value==255) return failure("invalid base64 image data");
    bits=(bits<<6)|value;
    live+=6;
    if (live>=8) {
      live-=8;
      data.push_back(uint8_t(bits>>live));
    }
  }
  if ((bits & ((1u<<live)-1)) || data.size()>max_image_bytes) return failure("invalid base64 image padding or size");
  return data;
}
}
