#pragma once
#include "asm_operand.hpp"
#include <algorithm>
#include <optional>
#include <string>
#include <unordered_map>

namespace zero {
// A wait `X@n` for the n-th last instruction of a unit: X is I, F, L, A for all units, or 0 for the unit of the instruction itself.
struct AsmWait { char unit=0; uint32_t distance=0; };
struct AsmInstruction {
  size_t line=0;                        // counted from 1
  std::string_view text;                // without the comment
  std::string_view predicate;           // inside the leading parentheses: "W", "f0.0", "W&~f0.1"
  std::string_view predicate_flag;      // "f0.1", empty when no flag guards it
  std::string_view opcode, base;        // "send.ugm", and up to the first dot
  uint32_t lanes=0;                     // 0: no `(n|Mm)`
  std::string_view flag;                // the flag a condition such as `(ge)f1.0` writes
  std::string_view condition;           // and the condition itself: "(ge)"
  std::vector<AsmOperand> operands;     // a send's last one is its descriptor
  AsmWait wait;
  std::optional<uint32_t> token;        // `$n`
  std::vector<uint32_t> source_waits, result_waits;   // `$n.src` and `$n.dst`
  std::vector<std::string_view> tags;   // every other word in the braces
  uint32_t distances=0, token_tags=0;   // how many `X@n` and `$n` words stand there; only one of each is kept above
  bool labelled=false;                  // a label stands between it and the instruction before
  [[nodiscard]] bool has_tag(std::string_view tag) const { return std::ranges::contains(tags,tag); }
};
// `// check-ok(rule): reason` behind a line.
struct AsmMark { size_t line=0; std::string_view rule, reason; };
// An Xe assembly file. The views point into the text given to parse_asm, which has to outlive it.
struct AsmProgram {
  std::vector<AsmInstruction> code;
  std::unordered_map<std::string_view,size_t> labels;   // the instruction behind the label
  std::vector<size_t> label_lines;
  std::vector<AsmMark> marks;
  std::vector<std::string_view> lines;                  // the source, line by line
  std::vector<bool> may_arrive_empty;                   // asm_empty.hpp, per instruction
};
// Whether the instruction of this name (up to its first dot) takes labels: the jumps.
[[nodiscard]] bool asm_branch(std::string_view base);
// A line that is not understood is an error, and so is a jump to a label that no line has.
[[nodiscard]] Result<AsmProgram> parse_asm(std::string_view text);
}
