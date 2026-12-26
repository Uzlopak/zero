#pragma once
// ZeArg only checks that an argument starts inside its buffer: how much a kernel reads or writes is the layer's to
// check, before it records anything.
#include "ze/buffer.hpp"

#include <cstdint>
#include <initializer_list>
#include <string>

namespace zero {
struct Qwen4ZeNeed {
  const char* name;
  const ZeBuffer& buffer;
  uint64_t bytes;
};
// a * b * c, or UINT64_MAX where that overflows: no buffer is that large.
inline uint64_t qwen4_ze_bytes(uint64_t a, uint64_t b, uint64_t c=1) {
  uint64_t product=0;
  if (__builtin_mul_overflow(a,b,&product) || __builtin_mul_overflow(product,c,&product)) return UINT64_MAX;
  return product;
}
[[nodiscard]] inline Status qwen4_ze_need(const char* layer, std::initializer_list<Qwen4ZeNeed> needs) {
  for (const auto& need:needs)
    if (need.buffer.size()<need.bytes)
      return failure(std::string("Qwen4: the ")+layer+" "+need.name+" buffer holds "+
          std::to_string(need.buffer.size())+" bytes of "+std::to_string(need.bytes));
  return {};
}
}
