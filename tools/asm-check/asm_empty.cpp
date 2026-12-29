#include "asm_empty.hpp"
#include <algorithm>
#include <array>

namespace zero {
namespace {
// Jumps whose lane rules are not followed here: the thread may arrive at their labels with no lane.
bool unfollowed(std::string_view base) {
  constexpr std::array<std::string_view,9> kJumps{"if","else","endif","while","break","cont","brd","brc","halt"};
  return std::ranges::contains(kJumps,base);
}
}

std::vector<bool> asm_may_arrive_empty(const AsmProgram& program) {
  const size_t end=program.code.size();
  std::vector<bool> empty(end);
  std::vector<size_t> work;
  const auto reach=[&](size_t at) {
    if (at>=end || empty[at]) return;
    empty[at]=true;
    work.push_back(at);
  };
  const auto target=[&](const AsmOperand& operand) {
    if (operand.file!=AsmFile::label) return end;
    const auto found=program.labels.find(operand.text);
    return found==program.labels.end() ? end : found->second;
  };
  for (const auto& in:program.code) {
    // A subroutine's way back is not followed at all.
    if (in.base=="call" || in.base=="calla" || in.base=="ret") return std::vector<bool>(end,true);
    if (in.base=="goto" && in.operands.size()==2 && !in.opcode.starts_with("goto.b")) {
      // The thread jumps to the first label when no lane stays; the lanes wait for the second, where a join enables them.
      const size_t jip=target(in.operands[0]);
      if (jip<end && (jip!=target(in.operands[1]) || program.code[jip].base!="join")) reach(jip);
    } else if (in.base=="goto" || unfollowed(in.base)) {
      for (const auto& operand:in.operands) reach(target(operand));
    }
  }
  while (!work.empty()) {
    const size_t at=work.back();
    work.pop_back();
    const auto& in=program.code[at];
    if (in.base.starts_with("send") && in.has_tag("EOT")) continue;
    // A join that leaves no lane jumps; one that enables some runs on with them.
    if (in.base=="join") {
      for (const auto& operand:in.operands) reach(target(operand));
      continue;
    }
    if (in.base=="goto" || in.base=="jmpi" || unfollowed(in.base))
      for (const auto& operand:in.operands) reach(target(operand));
    if (in.base!="jmpi" || !in.predicate_flag.empty()) reach(at+1);
  }
  return empty;
}
}
