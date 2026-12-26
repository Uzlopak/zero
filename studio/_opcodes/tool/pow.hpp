// How exact the compiler's pow() is on this GPU: the inputs, and the scoring against double precision.
#pragma once
#include "sweep.hpp"
#include <span>
#include <string_view>
#include <utility>

namespace zero::opcodes {
// What the kernel pow.cl writes for each pair, in this order.
inline constexpr std::string_view kPowForms[]={"pow","powr","native_powr","native_exp2(y*native_log2(x))"};
inline constexpr size_t kPowClasses=4, kPowNearOne=2, kPowTen=3;

[[nodiscard]] std::span<const std::string_view> pow_classes();
// Pair i of a class: a positive normal x and a y whose x^y is a normal float.
[[nodiscard]] std::pair<float,float> pow_pair(size_t cls, uint64_t i);

struct PowTally {
  Tally ulps;
  double relative=0;  // the largest |got - exact| / exact, at x and y
  float x=0, y=0;
  void add(float x, float y, float got, double exact);
  void merge(const PowTally&);
};
}
