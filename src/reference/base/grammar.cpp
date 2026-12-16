#include "reference/base/grammar.hpp"

namespace zero {
uint32_t grammar_advance(const ByteGrammar& grammar, uint32_t packed, std::string_view text) {
  const auto& w = grammar.words;
  uint32_t state = packed & 0x3fff, remaining = packed >> 16;
  if (w.size() < 4 || !state || state >= w[0] || w.size() != 4 + size_t(w[0])*257) return 0;
  for (const char byte : text) {
    const uint32_t edge = w[4 + w[0] + size_t(state)*256 + uint8_t(byte)];
    if (w[2]) {
      switch ((edge >> 14) & 3) {
        case 0: remaining = edge >> 16; break;
        case 1: break;
        case 2: if (!remaining) return 0; --remaining; break;
        case 3: if (remaining > (edge >> 16)) return 0; remaining = 0; break;
      }
    }
    state = edge & 0x3fff;
    if (!state || state >= w[0]) return 0;
  }
  return (remaining << 16) | state;
}

bool grammar_accepts(const ByteGrammar& grammar, std::string_view text) {
  if (grammar.words.size() < 4) return false;
  const auto state = grammar_advance(grammar,grammar.words[1],text);
  return state && grammar.words[4 + (state & 0x3fff)] != 0;
}
}
