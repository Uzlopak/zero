#include "serve/json.hpp"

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
// The second byte rules out overlong forms, surrogates and values beyond U+10FFFF.
bool second_fits(unsigned char lead, unsigned char next) {
  return !(lead == 0xe0 && next < 0xa0) && !(lead == 0xed && next > 0x9f) &&
         !(lead == 0xf0 && next < 0x90) && !(lead == 0xf4 && next > 0x8f);
}
// Whether text[i..i+n) is a well-formed scalar value.
bool well_formed(std::string_view text, size_t i, size_t n) {
  if (!n || i + n > text.size()) return false;
  for (size_t k = 1; k < n; ++k)
    if (!continuation(static_cast<unsigned char>(text[i + k]))) return false;
  return n < 3 || second_fits(static_cast<unsigned char>(text[i]), static_cast<unsigned char>(text[i + 1]));
}
}

size_t utf8_complete(std::string_view text) {
  for (size_t back = 1; back <= 3 && back <= text.size(); ++back) {
    const auto byte = static_cast<unsigned char>(text[text.size() - back]);
    if (continuation(byte)) continue;
    // Held only while later bytes could still complete it.
    const bool waits = width(byte) > back &&
        (back < 2 || second_fits(byte, static_cast<unsigned char>(text[text.size() - back + 1])));
    return waits ? text.size() - back : text.size();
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
