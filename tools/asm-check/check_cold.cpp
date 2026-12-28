#include "check_cold.hpp"
#include "asm_cfg.hpp"
#include <format>

namespace zero {
namespace {
constexpr size_t kLongPiece=64;
}

Result<std::vector<Finding>> check_cold(const AsmProgram& program, const AsmInfo&) {
  const auto looped=asm_in_loops(program);
  size_t jumps=0, first=0, longest=0;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if (!looped[i] || (in.base!="jmpi" && in.base!="goto") || in.predicate_flag.empty() || in.operands.empty()) continue;
    const auto target=program.labels.find(in.operands[0].text);
    if (target==program.labels.end() || target->second<=i || target->second-i-1<kLongPiece) continue;
    ++jumps;
    longest=std::max(longest,target->second-i-1);
    if (!first) first=in.line;
  }
  if (!jumps) return std::vector<Finding>{};
  return std::vector<Finding>{{first,"cold",AsmLevel::report,std::format("{} jumps in loops over {} instructions or more, "
      "up to {}: a piece that rarely runs belongs behind the end message; the first here",jumps,kLongPiece,longest),0,{}}};
}
}
