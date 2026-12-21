#pragma once
#include "runner/checkpoints.hpp"

#include <cstdint>
#include <cstring>
#include <span>
#include <vector>

namespace zero {
// A checksum for accidental corruption, including changes to buffer boundaries and segment references.
// The directory permissions protect against other users. This is not an authentication tag.
struct Checksum {
  uint64_t value=14695981039346656037ull;
  void word(uint64_t n) { value=(value^n)*1099511628211ull; }
  // A buffer is its size, then its bytes fed in order. Every piece but the last must be a multiple of 8 bytes.
  void feed(std::span<const uint8_t> data) {
    while (data.size()>=8) {
      uint64_t chunk;
      std::memcpy(&chunk,data.data(),8);
      word(chunk);
      data=data.subspan(8);
    }
    for (const uint8_t tail:data) word(tail);
  }
  void bytes(std::span<const uint8_t> data) {
    word(data.size());
    feed(data);
  }
  void buffers(const std::vector<HostBytes>& blocks) {
    word(blocks.size());
    for (const auto& block:blocks) bytes(block.span());
  }
};
}
