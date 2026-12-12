#include "serve/serve_json.hpp"

#include <cstdint>

namespace zero::serve {
namespace {
// Length of the sequence a lead byte opens; 0 for a byte that cannot lead.
size_t width(unsigned char lead) {
  if (lead < 0x80) return 1;
  if (lead >= 0xc2 && lead <= 0xdf) return 2;
  if (lead >= 0xe0 && lead <= 0xef) return 3;
  return lead >= 0xf0 && lead <= 0xf4 ? 4 : 0;
}
bool continuation(unsigned char byte) { return (byte & 0xc0) == 0x80; }
// Whether text[i..i+n) is a well-formed scalar value.
bool well_formed(std::string_view text, size_t i, size_t n) {
  if (!n || i + n > text.size()) return false;
  for (size_t k = 1; k < n; ++k)
    if (!continuation(static_cast<unsigned char>(text[i + k]))) return false;
  if (n < 3) return true;
  const auto lead = static_cast<unsigned char>(text[i]), next = static_cast<unsigned char>(text[i + 1]);
  // Overlong forms, surrogates and values beyond U+10FFFF.
  return !(lead == 0xe0 && next < 0xa0) && !(lead == 0xed && next > 0x9f) &&
         !(lead == 0xf0 && next < 0x90) && !(lead == 0xf4 && next > 0x8f);
}
}

size_t utf8_complete(std::string_view text) {
  for (size_t back = 1; back <= 3 && back <= text.size(); ++back) {
    const auto byte = static_cast<unsigned char>(text[text.size() - back]);
    if (continuation(byte)) continue;
    return width(byte) > back ? text.size() - back : text.size();
  }
  return text.size();
}

std::string json_quote(std::string_view text) {
  constexpr std::string_view hex = "0123456789abcdef";
  std::string out = "\"";
  for (size_t i = 0; i < text.size();) {
    const auto byte = static_cast<unsigned char>(text[i]);
    const size_t n = width(byte);
    if (!well_formed(text, i, n)) {
      out += "\xef\xbf\xbd";
      ++i;
      continue;
    }
    if (byte == '"' || byte == '\\') (out += '\\') += char(byte);
    else if (byte == '\n') out += "\\n";
    else if (byte == '\r') out += "\\r";
    else if (byte == '\t') out += "\\t";
    else if (byte < 0x20) ((out += "\\u00") += hex[byte >> 4]) += hex[byte & 15];
    else out.append(text.substr(i, n));
    i += n;
  }
  return out += '"';
}
}
