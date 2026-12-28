#pragma once
#include "check_pairs_effects.hpp"

namespace zero {
// The fixed point of the analysis: the thread-dependent units before each instruction, none if it is not reached.
struct PairAnalysis {
  std::vector<std::vector<Effect>> effects;
  std::unordered_map<uint64_t,ThreadUnits> before;
  ThreadUnits entry;
};
// How the thread number reaches the predicate of the jump at `jump`: the message's explanation, and the line of the
// last instruction that wrote the flag (0 if it comes with the payload).
struct PairReason { std::string text; size_t flag_line=0; };
[[nodiscard]] PairReason pair_reason(const AsmProgram& program, const PairAnalysis& analysis, size_t jump);
}
