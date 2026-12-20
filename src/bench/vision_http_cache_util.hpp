#pragma once
#include "core/status.hpp"
#include <charconv>
#include <fstream>
#include <iterator>
#include <string>
#include <string_view>
namespace zero::bench_media {
[[nodiscard]] inline Result<std::string> read(std::string_view path) {
  std::ifstream file(std::string(path), std::ios::binary);
  if (!file)
    return failure("cannot open " + std::string(path), ErrorCode::io);
  std::string bytes{std::istreambuf_iterator<char>(file), std::istreambuf_iterator<char>()};
  if (file.bad())
    return failure("cannot read " + std::string(path), ErrorCode::io);
  return bytes;
}
inline std::string base64(std::string_view bytes) {
  constexpr std::string_view chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  std::string out;
  out.reserve(((bytes.size() + 2) / 3) * 4);
  for (size_t i = 0; i < bytes.size(); i += 3) {
    uint32_t bits = uint32_t(uint8_t(bytes[i])) << 16;
    if (i + 1 < bytes.size())
      bits |= uint32_t(uint8_t(bytes[i + 1])) << 8;
    if (i + 2 < bytes.size())
      bits |= uint32_t(uint8_t(bytes[i + 2]));
    out.push_back(chars[(bits >> 18) & 63]);
    out.push_back(chars[(bits >> 12) & 63]);
    out.push_back(i + 1 < bytes.size() ? chars[(bits >> 6) & 63] : '=');
    out.push_back(i + 2 < bytes.size() ? chars[bits & 63] : '=');
  }
  return out;
}
} // namespace zero::bench_media
