#pragma once
#include <cstdint>
#include <string>
#include <vector>

namespace zero {
// Device ABI: {states, start, reserved, reserved}, accepting[states], next[states][256].
// State zero is dead; every other state has a continuation to an accepting state.
struct ByteGrammar {
  std::vector<uint32_t> words;
};
struct GrammarToken {
  std::string bytes;
  uint32_t kind = 0;  // 0: ordinary bytes, 1: end-of-sequence, 2: blocked control/empty token
};
}
