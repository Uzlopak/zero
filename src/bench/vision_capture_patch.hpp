#pragma once
#include "core/status.hpp"
#include <bit>
#include <cmath>
#include <span>

namespace zero::vl {
struct NormalizationMatches { size_t division=0, multiplication=0, both=0; };
// Reconstruct packed RGB8 from mtmd's planar normalized input. Re-normalizing
// every byte must recover the exact captured FP32 bits with at least one
// of the division or rounded-reciprocal forms.
[[nodiscard]] inline Status reconstruct_mtmd_rgb(std::span<const float> planar, uint32_t width, uint32_t height,
                                                std::span<uint8_t> rgb, NormalizationMatches* matches=nullptr) {
  const uint64_t pixels=uint64_t(width)*height;
  if (!width || !height || pixels>32'000'000 || planar.size()!=pixels*3 || rgb.size()!=pixels*3)
    return failure("invalid mtmd normalized input dimensions",ErrorCode::validation);
  for (size_t i=0;i<size_t(pixels);++i) for (size_t c=0;c<3;++c) {
    const float value=planar[c*size_t(pixels)+i];
    if (!std::isfinite(value) || value < -1.0f || value > 1.0f)
      return failure("invalid mtmd normalized input value",ErrorCode::validation);
    const long rounded=std::lround((value*0.5f+0.5f)*255.0f);
    if (rounded<0 || rounded>255) return failure("invalid mtmd RGB reconstruction",ErrorCode::validation);
    const auto byte=uint8_t(rounded);
    const float division=(float(byte)/255.0f-0.5f)/0.5f;
    const float multiplication=(float(byte)*(1.0f/255.0f)-0.5f)/0.5f;
    const bool div_match=std::bit_cast<uint32_t>(value)==std::bit_cast<uint32_t>(division);
    const bool mul_match=std::bit_cast<uint32_t>(value)==std::bit_cast<uint32_t>(multiplication);
    if (!div_match && !mul_match)
      return failure("mtmd normalized input differs at pixel "+std::to_string(i)+" channel "+std::to_string(c)+
                     ": captured="+std::to_string(value)+" reconstructed="+std::to_string(division),ErrorCode::validation);
    if (matches) { matches->division+=div_match; matches->multiplication+=mul_match; matches->both+=div_match&&mul_match; }
    rgb[3*i+c]=byte;
  }
  return {};
}
}
