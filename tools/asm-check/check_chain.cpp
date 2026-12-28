#include "check_chain.hpp"
#include <format>
#include <set>

namespace zero {
namespace {
// Instructions other than products that may stand between two of them without filling the wait.
constexpr size_t kBetween=3;
bool product(const AsmInstruction& in) { return (in.base=="dpas" || in.base=="dpasw") && in.operands.size()>1; }
}

Result<std::vector<Finding>> check_chain(const AsmProgram& program, const AsmInfo&) {
  size_t waiting=0, first=0;
  for (size_t start=0,end=0;start<program.code.size();start=end) {
    end=start+1;
    if (!product(program.code[start])) continue;
    // The products of a stretch: other work between them leaves a waiting one waiting, a wait on a token does not.
    std::vector<size_t> run{start};
    for (;end<program.code.size() && !program.code[end].labelled;++end) {
      const auto& in=program.code[end];
      if (product(in)) { if (end-run.back()>kBetween+1) break; run.push_back(end); continue; }
      if (!in.result_waits.empty() || !in.source_waits.empty() || in.base=="jmpi" || in.base=="goto" || in.base=="join" ||
          in.base.starts_with("send") || (in.base=="sync" && in.opcode=="sync.bar")) break;
    }
    end=run.back()+1;
    // A product that starts from a register no earlier one of the run wrote begins a chain.
    std::set<uint32_t> sums;
    size_t chains=0, behind=0, line=0;
    for (size_t k=0;k<run.size();++k) {
      const size_t i=run[k];
      const auto &to=program.code[i].operands[0], &from=program.code[i].operands[1];
      const bool carries=from.file==AsmFile::grf;
      if (!carries || !sums.contains(from.reg)) ++chains;
      if (k && carries) {
        const auto& above=program.code[run[k-1]].operands[0];
        if (above.file==AsmFile::grf && above.reg==from.reg) {
          ++behind;
          if (!line) line=program.code[i].line;
        }
      }
      if (to.file==AsmFile::grf) sums.insert(to.reg);
    }
    if (chains<2 || !behind) continue;
    waiting+=behind;
    if (!first) first=line;
  }
  std::vector<Finding> findings;
  if (waiting)
    findings.push_back({first,"chain",AsmLevel::report,std::format("dpas waiting for the dpas before it: {}, "
        "although their run holds another chain: put its dpas between them, without splitting a sum; the first here",
        waiting),0,{}});
  return findings;
}
}
