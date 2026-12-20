#include "serve/request.hpp"
#include "qwen-vl/image_format.hpp"
#include <array>

namespace zero::serve {
Result<ImageBytes> image_data_url(std::string_view url) {
  constexpr std::string_view base64=";base64,";
  const auto marker=url.find(base64);
  if (!url.starts_with("data:image/") || marker==url.npos || marker>64)
    return failure("image_url requires an inline base64 image data URL");
  const auto mime=url.substr(5,marker-5);
  bool known=false;
  for (const auto& format:vl::image_formats())
    for (const auto label:format.mime_types) known |= label==mime;
  if (!known) return failure("unsupported image MIME type");
  url.remove_prefix(marker+base64.size());
  ZERO_ASSIGN(data,decode_media(url,max_image_bytes));
  ZERO_CHECK(vl::identify_image(data,{{},mime}));
  return data;
}

Result<std::vector<uint8_t>> decode_media(std::string_view url, size_t limit) {
  if (url.empty() || url.size()%4 || url.size()/4*3>limit+2)
    return failure("invalid base64 media size");
  static constexpr auto table=[] {
    std::array<uint8_t,256> entries;
    entries.fill(255);
    constexpr std::string_view alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    for (size_t i=0;i<alphabet.size();++i) entries[uint8_t(alphabet[i])]=uint8_t(i);
    return entries;
  }();
  const size_t padding=url.ends_with("==")?2:url.ends_with('=')?1:0;
  url.remove_suffix(padding);
  std::vector<uint8_t> data;
  data.reserve(url.size()*3/4);
  uint32_t bits=0,live=0;
  for (const char c:url) {
    const auto value=table[uint8_t(c)];
    if (value==255) return failure("invalid base64 media data");
    bits=(bits<<6)|value;
    live+=6;
    if (live>=8) {
      live-=8;
      data.push_back(uint8_t(bits>>live));
    }
  }
  if ((bits & ((1u<<live)-1)) || data.size()>limit) return failure("invalid base64 media padding or size");
  return data;
}
}
