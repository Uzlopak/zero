#include "check_cold.hpp"
#include "asm_cfg.hpp"
#include <format>

namespace zero {
namespace {
constexpr size_t kLongPiece=64;

// Whether the piece between jump `from` and its label holds another conditional jump there. `from` is then an early exit
// of a chain, as of an unrolled loop, and what it skips is the later steps: the loop's own work, not a rare piece.
bool chained(const AsmProgram& program, size_t from, size_t target) {
  const auto& label=program.code[from].operands[0].text;
  for (size_t i=from+1;i<target;++i) {
    const auto& in=program.code[i];
    if ((in.base=="jmpi" || in.base=="goto") && !in.predicate_flag.empty() && !in.operands.empty() &&
        in.operands[0].text==label) return true;
  }
  return false;
}
}

Result<std::vector<Finding>> check_cold(const AsmProgram& program, const AsmInfo&) {
  const auto looped=asm_in_loops(program);
  size_t jumps=0, first=0, longest=0;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if (!looped[i] || (in.base!="jmpi" && in.base!="goto") || in.predicate_flag.empty() || in.operands.empty()) continue;
    const auto target=program.labels.find(in.operands[0].text);
    if (target==program.labels.end() || target->second<=i || target->second-i-1<kLongPiece ||
        chained(program,i,target->second)) continue;
    ++jumps;
    longest=std::max(longest,target->second-i-1);
    if (!first) first=in.line;
  }
  if (!jumps) return std::vector<Finding>{};
  return std::vector<Finding>{{first,"cold",AsmLevel::report,std::format("{} jumps in loops over {} instructions or more, "
      "up to {}: a piece that rarely runs belongs behind the end message; the first here",jumps,kLongPiece,longest),0,{}}};
}
}
