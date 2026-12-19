#include "serve/session_id.hpp"
#include <array>
#include <cerrno>
#include <sys/random.h>

namespace zero::serve {
namespace {
constexpr size_t kUuidLength = 36;
constexpr std::string_view kHex = "0123456789abcdef";

constexpr bool separator(size_t position) {
  return position == 8 || position == 13 || position == 18 || position == 23;
}
}

Result<std::optional<std::string>> parse_session_id(std::optional<std::string_view> input) {
  if (!input) return std::optional<std::string>{};
  if (input->size() != kUuidLength) return failure("session_id must be a 36-byte UUIDv4");

  std::array<char, kUuidLength> normalized{};
  for (size_t i = 0; i < normalized.size(); ++i) {
    char c = (*input)[i];
    if (separator(i)) {
      if (c != '-') return failure("session_id has an invalid UUID separator");
    } else {
      if (c >= 'A' && c <= 'F') c = char(c + ('a' - 'A'));
      if (!kHex.contains(c)) return failure("session_id must contain ASCII hexadecimal digits");
    }
    normalized[i] = c;
  }
  if (normalized[14] != '4' || !std::string_view("89ab").contains(normalized[19]))
    return failure("session_id must use UUID version 4 and the RFC variant");

  return std::optional<std::string>(std::in_place, normalized.data(), normalized.size());
}

Result<std::string> generate_session_id() {
  std::array<uint8_t, 16> entropy{};
  size_t filled = 0;
  while (filled < entropy.size()) {
    const auto count = ::getrandom(entropy.data() + filled, entropy.size() - filled, 0);
    if (count < 0) {
      const auto code = errno;
      if (code == EINTR) continue;
      return failure("getrandom failed for session_id", ErrorCode::io, code);
    }
    if (count == 0) return failure("getrandom returned no bytes for session_id", ErrorCode::io);
    filled += static_cast<size_t>(count);
  }

  entropy[6] = uint8_t((entropy[6] & 0x0fu) | 0x40u);
  entropy[8] = uint8_t((entropy[8] & 0x3fu) | 0x80u);
  std::string id;
  id.reserve(kUuidLength);
  for (const uint8_t byte : entropy) {
    if (separator(id.size())) id.push_back('-');
    id.push_back(kHex[byte >> 4]);
    id.push_back(kHex[byte & 0x0fu]);
  }
  return id;
}
}
