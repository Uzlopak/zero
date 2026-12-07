#include "chat_session.hpp"

namespace zero {
size_t incomplete_utf8(std::string_view s) {
  for (size_t back=1;back<=std::min<size_t>(3,s.size());++back) {
    const auto byte=static_cast<unsigned char>(s[s.size()-back]);
    if ((byte&0xc0)==0x80) continue;
    const size_t width=byte>=0xf0?4:byte>=0xe0?3:byte>=0xc0?2:1;
    return width>back?back:0;
  }
  return 0;
}
Status write_stdout(std::string_view text) {
  if (!(std::cout<<text<<std::flush)) return failure("cannot write output",ErrorCode::io);
  return {};
}
}
