#include "check_pairs.hpp"
#include "check_pairs_entry.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "check_pairs_why.hpp"
#include <algorithm>
#include <map>
#include <set>

namespace zero {
namespace {

// The branches each instruction is control dependent on, from post-dominator sets held as bit masks.
std::map<size_t,std::set<size_t>> control_dependence(const AsmProgram& program, const std::vector<size_t>& reached) {
  const size_t end=program.code.size(), words=end/64+1;
  using Mask=std::vector<uint64_t>;
  const auto bit=[](const Mask& m, size_t i) { return (m[i/64]>>(i%64))&1; };
  std::map<size_t,std::vector<size_t>> next;
  std::vector<Mask> pdom(end+1,Mask(words,~uint64_t(0)));
  pdom[end].assign(words,0);
  pdom[end][end/64]|=uint64_t(1)<<(end%64);
  for (const size_t i:reached) {
    next[i]=asm_successors(program,i);
    if (next[i].empty()) next[i]={end};
  }
  for (bool changed=true;changed;) {
    changed=false;
    for (auto at=reached.rbegin();at!=reached.rend();++at) {
      Mask meet(words,~uint64_t(0));
      for (const size_t n:next[*at]) for (size_t w=0;w<words;++w) meet[w]&=pdom[n][w];
      meet[*at/64]|=uint64_t(1)<<(*at%64);
      if (meet!=pdom[*at]) { pdom[*at]=std::move(meet); changed=true; }
    }
  }
  std::map<size_t,std::set<size_t>> depends;
  for (const size_t branch:reached) {
    auto ways=next[branch];
    std::ranges::sort(ways);
    if (std::ranges::unique(ways).begin()-ways.begin()<2) continue;
    for (const size_t n:next[branch])
      for (const size_t node:reached)
        if (bit(pdom[n],node) && (node==branch || !bit(pdom[branch],node))) depends[node].insert(branch);
  }
  return depends;
}
}

Result<std::vector<Finding>> check_pairs(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  if (info.eufusion_off || program.code.empty()) return findings;
  PairAnalysis analysis;
  for (const auto& in:program.code) {
    auto effects=thread_effects(in);
    if (!effects) return failure("line "+std::to_string(in.line)+": "+effects.error().message);
    analysis.effects.push_back(std::move(*effects));
  }
  analysis.entry=pair_entry(program,info);
  asm_flow(analysis.before,0,analysis.entry,[&](uint64_t at, const ThreadUnits& incoming, const auto& emit) {
    ThreadUnits state=incoming;
    thread_step(program.code[at],analysis.effects[at],state);
    pair_loaded_ids(program.code[at],info,state);
    for (const size_t next:asm_successors(program,at)) emit(next,state);
  });
  std::vector<size_t> reached;
  for (size_t i=0;i<program.code.size();++i) if (analysis.before.contains(i)) reached.push_back(i);
  // Whether the jump at `at` reads a flag that differs between threads.
  const auto splits=[&](size_t at) {
    const auto& flag=program.code[at].predicate_flag;
    return !flag.empty() && analysis.before.at(at)[asm_flag_unit(uint32_t(flag[1]-'0'),uint32_t(flag[3]-'0'))];
  };
  const auto dpasw=[&](size_t i) { return program.code[i].base=="dpasw"; };
  const auto nomask_send=[&](size_t i) { return program.code[i].base.starts_with("send") && program.code[i].predicate=="W"; };
  const bool split_goto=std::ranges::any_of(reached,[&](size_t i) { return program.code[i].base=="goto" && splits(i); });
  std::map<size_t,std::set<size_t>> depends;
  if (std::ranges::any_of(reached,dpasw) || (split_goto && std::ranges::any_of(reached,nomask_send)))
    depends=control_dependence(program,reached);
  // The jumps that decide whether the instructions `work` depends on run.
  const auto deciding=[&](std::vector<size_t> work) {
    std::set<size_t> found;
    while (!work.empty()) {
      const size_t branch=work.back();
      work.pop_back();
      if (found.insert(branch).second) work.insert(work.end(),depends[branch].begin(),depends[branch].end());
    }
    return found;
  };
  std::vector<size_t> matrices;
  for (const size_t i:reached) if (dpasw(i)) matrices.insert(matrices.end(),depends[i].begin(),depends[i].end());
  const auto governing=deciding(std::move(matrices));
  // Where one thread of a pair takes a goto's region, the other may run along with its lanes off; its (W) sends still go out.
  if (split_goto)
    for (const size_t i:reached) {
      if (!nomask_send(i)) continue;
      for (const size_t branch:deciding({depends[i].begin(),depends[i].end()})) {
        if (program.code[branch].base!="goto" || !splits(branch)) continue;
        findings.push_back({program.code[i].line,"pairs",AsmLevel::report,"(W) send in the region of a goto on "+
            std::string(program.code[branch].predicate_flag)+" that may split a pair: the other thread can run it with its lanes off",
            program.code[branch].line,{}});
        break;
      }
    }
  for (const size_t at:reached) {
    const auto& in=program.code[at];
    const bool matrix=governing.contains(at);
    if ((in.base!="jmpi" && !matrix) || !splits(at)) continue;
    const auto reason=pair_reason(program,analysis,at);
    findings.push_back({in.line,"pairs",AsmLevel::warning,std::string(in.opcode)+" on "+std::string(in.predicate_flag)+
        (matrix ? " decides whether a dpasw runs and" : "")+" may split a pair: "+reason.text,reason.flag_line,{}});
  }
  return findings;
}
}
