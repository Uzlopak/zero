#pragma once
// The GGUF byte stream: bounded reads of metadata values and tensor directory entries. Internal to the reader.
#include "format/gguf.hpp"

#include <bit>
#include <cstring>

namespace zero {
static_assert(std::endian::native == std::endian::little, "GGUF values are read as the host's");

template <typename T>
T load_le(const uint8_t* data) {
  T value;
  std::memcpy(&value, data, sizeof(T));
  return value;
}

struct GgufReader {
  std::span<const uint8_t> bytes;
  size_t at = 0;

  size_t remaining() const { return bytes.size() - at; }
  [[nodiscard]] Result<std::span<const uint8_t>> take(size_t n) {
    if (n > remaining()) return failure("truncated GGUF",ErrorCode::validation);
    const auto value = bytes.subspan(at, n);
    at += n;
    return value;
  }
  template <typename T>
  [[nodiscard]] Result<T> get() {
    ZERO_ASSIGN(value,take(sizeof(T)));
    return load_le<T>(value.data());
  }
  [[nodiscard]] Result<std::string_view> str();
};

[[nodiscard]] Result<GgufMetadata> read_gguf_value(GgufReader& reader, uint32_t type);
[[nodiscard]] Result<GgufTensor> read_gguf_tensor(GgufReader& reader);
}
