#include "asm_cfg.hpp"
#include <algorithm>
#include <array>

namespace zero {
namespace {
bool branch(std::string_view base) {
  constexpr std::array<std::string_view,16> kBranches{"jmpi","goto","join","if","else","endif","while","break","cont","call","calla",
      "ret","brd","brc","halt","switchj"};
  return std::ranges::contains(kBranches,base);
}
}

std::vector<size_t> asm_successors(const AsmProgram& program, size_t at) {
  const auto& in=program.code[at];
  if (in.base.starts_with("send") && in.has_tag("EOT")) return {};
  std::vector<size_t> next;
  if (branch(in.base))
    for (const auto& operand:in.operands)
      if (operand.file==AsmFile::label)
        if (const auto found=program.labels.find(operand.text);found!=program.labels.end() && found->second<program.code.size())
          next.push_back(found->second);
  const bool leaves=in.base=="jmpi" && in.predicate_flag.empty() && !next.empty();
  if (!leaves && at+1<program.code.size()) next.push_back(at+1);
  return next;
}

bool asm_straight(const AsmProgram& program, size_t from, size_t to) {
  if (from>=to) return false;
  for (size_t i=from+1;i<=to;++i) if (program.code[i].labelled) return false;
  for (size_t i=from+1;i<to;++i) if (branch(program.code[i].base)) return false;
  return true;
}

std::vector<bool> asm_in_loops(const AsmProgram& program) {
  const size_t size=program.code.size();
  // Blocks begin at a label and behind a branch or the end.
  std::vector<size_t> starts, block(size);
  for (size_t i=0;i<size;++i) {
    const auto* before=i ? &program.code[i-1] : nullptr;
    if (!before || program.code[i].labelled || branch(before->base) || before->has_tag("EOT")) starts.push_back(i);
    block[i]=starts.size()-1;
  }
  std::vector<std::vector<size_t>> next(starts.size());
  for (size_t b=0;b<starts.size();++b) {
    const size_t last=(b+1<starts.size() ? starts[b+1] : size)-1;
    for (const size_t i:asm_successors(program,last)) next[b].push_back(block[i]);
  }
  std::vector<bool> cyclic(starts.size()), result(size);
  for (size_t start=0;start<starts.size();++start) {
    std::vector<bool> seen(starts.size());
    auto open=next[start];
    while (!open.empty() && !cyclic[start]) {
      const size_t at=open.back();
      open.pop_back();
      cyclic[start]=at==start;
      if (seen[at]) continue;
      seen[at]=true;
      open.insert(open.end(),next[at].begin(),next[at].end());
    }
  }
  for (size_t i=0;i<size;++i) result[i]=cyclic[block[i]];
  return result;
}
}
