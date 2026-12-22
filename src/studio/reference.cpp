#include "studio/reference.hpp"
#include <bit>
#include <algorithm>
#include <cmath>
#include <cstring>
#include <limits>

namespace zero {
#define ZERO_STUDIO_REFERENCE(kernel) \
  [[nodiscard]] Result<std::vector<char>> studio_reference_##kernel(const StudioCase&, const StudioBytes&);
#include "studio_references.inc"
#undef ZERO_STUDIO_REFERENCE

Result<std::vector<char>> studio_reference(const StudioCase& spec, const StudioBytes& inputs) {
#define ZERO_STUDIO_REFERENCE(kernel) if (spec.reference==#kernel) return studio_reference_##kernel(spec,inputs);
#include "studio_references.inc"
#undef ZERO_STUDIO_REFERENCE
  return failure("studio: no reference named "+spec.reference);
}

namespace {
// One element of type `as`, `size` bytes long, as a number.
double element(const char* at, std::string_view as) {
  if (as=="i8") return *reinterpret_cast<const int8_t*>(at);
  if (as=="i16" || as=="fp16" || as=="bf16") {
    uint16_t half;
    std::memcpy(&half,at,2);
    if (as=="i16") return int16_t(half);
    if (as=="bf16") return std::bit_cast<float>(uint32_t(half)<<16);
    const int exponent=half>>10&31, mantissa=half&1023;
    const double size=exponent==31 ? (mantissa?std::numeric_limits<double>::quiet_NaN():std::numeric_limits<double>::infinity())
                      : exponent ? std::ldexp(1024+mantissa,exponent-25) : std::ldexp(mantissa,-24);
    return half>>15?-size:size;
  }
  float value;
  std::memcpy(&value,at,4);
  return value;
}
}

double studio_error(const std::vector<char>& got, const std::vector<char>& want, std::string_view as) {
  const size_t size=as=="i8"?1:as.empty()?4:2;
  double worst=0;
  for (size_t at=0;at+size<=got.size() && at+size<=want.size();at+=size) {
    if (!std::memcmp(got.data()+at,want.data()+at,size)) continue;
    const double a=element(got.data()+at,as), b=element(want.data()+at,as);
    if (std::isnan(a) || std::isnan(b)) return std::numeric_limits<double>::infinity();
    worst=std::max(worst,std::abs(a-b)/std::max(1.0,std::abs(b)));
  }
  return worst;
}

double studio_case_error(const StudioCase& spec, const std::vector<char>& got, const std::vector<char>& want) {
  double worst=0;
  size_t at=0;
  for (const auto& id:spec.outputs)
    for (const auto& b:spec.buffers) {
      if (b.name!=id || at+b.bytes>got.size() || at+b.bytes>want.size()) continue;
      const auto part=[&](const std::vector<char>& bytes) { const auto from=bytes.begin()+std::ptrdiff_t(at);
        return std::vector<char>(from,from+std::ptrdiff_t(b.bytes)); };
      worst=std::max(worst,studio_error(part(got),part(want),b.as));
      at+=b.bytes;
    }
  return worst;
}

bool studio_matches(const std::vector<char>& got, const std::vector<char>& want, float tolerance, float absolute) {
  if (got.size()!=want.size()) return false;
  if (tolerance==0.f && absolute==0.f) return got==want;
  for (size_t at=0;at+4<=got.size();at+=4) {
    float a,b;
    std::memcpy(&a,got.data()+at,4);
    std::memcpy(&b,want.data()+at,4);
    if (std::memcmp(&a,&b,4) && (b==0.f || !(std::abs(a-b)<=tolerance*std::abs(b)+absolute))) return false;
  }
  return true;
}
}
