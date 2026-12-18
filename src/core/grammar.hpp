#pragma once
#include <cstddef>
#include <memory>
#include <cstdint>
#include <string>
#include <vector>

namespace zero {
// Device ABI: {states, start, counted, reserved}, accepting[states], next[states][256].
// State zero is dead; every other state has a continuation to an accepting state.
struct ByteGrammar : std::enable_shared_from_this<ByteGrammar> {
  ByteGrammar() = default;
  std::vector<uint32_t> words;
  // Stack programs have a separate layout with checked instruction offsets.
  bool stack() const { return words.size()>=4 && !words[0] && words[2]==2; }
  [[nodiscard]] bool valid_stack(uint32_t vocab=INT32_MAX) const;
  // Counted edges use bits 0..13 for the target, 14..15 for the operation
  // and 16..31 for the initial remaining length or the closing threshold.
  [[nodiscard]] bool valid() const {
    if (stack()) return valid_stack();
    if (words.size()<4 || words[0]>8193 || !words[1] || words[1]>=words[0] ||
        words[2]>1 || words[3] || words.size()!=4+std::size_t(words[0])*257 || words[4]) return false;
    for (std::size_t i=4;i<4+words[0];++i) if (words[i]>1) return false;
    for (std::size_t i=4+words[0];i<words.size();++i) {
      const auto edge=words[i];
      if (edge<words[0]) continue;
      if (!words[2] || !(edge&0x3fff) || (edge&0x3fff)>=words[0]) return false;
    }
    return true;
  }
};
struct GrammarToken {
  std::string bytes;
  uint32_t kind = 0;  // 0: ordinary bytes, 1: end-of-sequence, 2: blocked control/empty token
};
}
