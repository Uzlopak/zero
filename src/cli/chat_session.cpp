#include "cli/chat_session.hpp"

namespace zero {
size_t incomplete_utf8(std::string_view s) {
  for (size_t back=1;back<=std::min<size_t>(3,s.size());++back) {
    const auto byte=static_cast<unsigned char>(s[s.size()-back]);
    if ((byte&0xc0)==0x80) continue;
    // Lead bytes are 0xc2 to 0xf4; no character starts with any other byte.
    const size_t width=byte<0xc2||byte>0xf4?1:byte>=0xf0?4:byte>=0xe0?3:2;
    return width>back?back:0;
  }
  return 0;
}
bool holds_prefix(std::span<const uint32_t> held, size_t position, std::span<const uint32_t> input) {
  return position<=held.size() && position<=input.size() && std::ranges::equal(held.first(position),input.first(position));
}
Status write_stdout(std::string_view text) {
  if (!(std::cout<<text<<std::flush)) return failure("cannot write output",ErrorCode::io);
  return {};
}
}
