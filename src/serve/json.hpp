#pragma once
#include <cstddef>
#include <string>
#include <string_view>

namespace zero::serve {
// Bytes of `text` that do not end inside a UTF-8 sequence.
size_t utf8_complete(std::string_view text);
// A quoted JSON string. Bytes that are not valid UTF-8 become U+FFFD.
std::string json_quote(std::string_view text);
}
