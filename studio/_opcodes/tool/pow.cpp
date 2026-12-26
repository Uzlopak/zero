#include "pow.hpp"
#include <array>
#include <bit>
#include <cfloat>
#include <cmath>

namespace zero::opcodes {
namespace {
uint64_t scramble(uint64_t v) {
  v=(v+0x9e3779b97f4a7c15ull)*0xbf58476d1ce4e5b9ull;
  v=(v^(v>>27))*0x94d049bb133111ebull;
  return v^(v>>31);
}
// Uniform in [0, 1), and in [from, to).
double unit(uint64_t v) { return double(v>>11)*0x1p-53; }
double between(uint64_t v, double from, double to) { return from+(to-from)*unit(v); }
}

std::span<const std::string_view> pow_classes() {
  static constexpr std::array<std::string_view,kPowClasses> names{
      "x in 2^-16..2^16, y in -4..4","any x, any result","x in 1 +- 2^-8, any result","y = 10"};
  return names;
}

std::pair<float,float> pow_pair(size_t cls, uint64_t i) {
  const uint64_t a=scramble(i*4+cls), b=scramble(a);
  // The exponent of the result, short of both ends of the float range.
  const double result=between(b,-125,127);
  if (cls==0) return {float(std::exp2(between(a,-16,16))),float(between(b,-4,4))};
  if (cls==kPowTen) return {float(std::exp2(between(a,-12.5,12.7))),10.f};
  float x=cls==kPowNearOne?float(1+between(a,-0x1p-8,0x1p-8)):float(std::exp2(between(a,-126,127)));
  if (x==1) x=std::nextafter(1.f,2.f);
  // Rounding y moves the exponent of the result by at most |result| * 2^-24, inside the margin above. Next to x = 1
  // the y that would reach `result` can be past the float range; the result is then nearer 1.
  double y=result/std::log2(double(x));
  if (std::abs(y)>0x1p96) y=std::copysign(0x1p96,y);
  return {x,float(y)};
}

void PowTally::add(float at_x, float at_y, float got, double exact) {
  ulps.add(at_x,at_y,got,exact);
  const double off=std::abs(double(got)-exact)/std::abs(exact);
  if (!(off<=relative)) { relative=off; x=at_x; y=at_y; }
}

void PowTally::merge(const PowTally& other) {
  ulps.merge(other.ulps);
  if (other.relative>relative) { relative=other.relative; x=other.x; y=other.y; }
}
}
