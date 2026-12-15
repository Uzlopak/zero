#include "reference/base/grammar.hpp"

namespace zero {
bool grammar_accepts(const ByteGrammar& grammar, std::string_view text) {
  const auto& w = grammar.words;
  if (w.size() < 4 || !w[0] || w[1] >= w[0] || w.size() != 4 + size_t(w[0]) * 257) return false;
  uint32_t state = w[1];
  for (const unsigned char byte : text) {
    state = w[4 + w[0] + size_t(state) * 256 + byte];
    if (!state || state >= w[0]) return false;
  }
  return w[4 + state] != 0;
}
}
