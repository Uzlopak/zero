#pragma once
#include "nvfp4_codec.hpp"
#include "test_support.hpp"
#include <cmath>

namespace zero {
inline uint8_t test_nvfp4_scale_shift(uint8_t encoded,int shift) {
  const float value=std::ldexp(nvfp4_scale(encoded),shift);
  for(uint32_t candidate=0;candidate<127;++candidate)
    if(nvfp4_scale(uint8_t(candidate))==value)return uint8_t(candidate);
  test_require(false,"fixture scale is not exactly representable in UE4M3");
  return 0;
}
}
