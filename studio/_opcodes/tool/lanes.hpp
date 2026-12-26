#pragma once
#include "probe.hpp"
#include <bit>
#include <random>

namespace zero::opcodes {
// One lane's operands: x, y, z, w are the four registers a kernel loads from a.
struct Lane { uint32_t x, y, z, w, n; const uint32_t* all; };

// A probe whose eight result dwords each follow from one lane.
template<class F>
Probe lane(std::string name, uint32_t slot, F f, float tolerance=0) {
  return {std::move(name),slot,8,[f](const Inputs& in, uint32_t, uint32_t* out) {
    for (uint32_t n=0;n<8;++n) out[n]=f(Lane{in.a[n],in.a[8+n],in.a[16+n],in.a[24+n],n,in.a.data()});
  },tolerance};
}

[[nodiscard]] inline std::vector<uint32_t> random_words(uint32_t seed, size_t count) {
  std::mt19937 rng(seed);
  std::vector<uint32_t> out(count);
  for (auto& word:out) word=uint32_t(rng());
  return out;
}
}
