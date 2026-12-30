#include "check_pairs.hpp"
#include "check_pairs_entry.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "asm_message.hpp"
#include "check_pairs_why.hpp"
#include <algorithm>
#include <map>
#include <set>

namespace zero {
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
  // A load of local memory is left out: run for nothing it cannot fault, and no other thread sees it.
  const auto nomask_send=[&](size_t i) {
    const auto& in=program.code[i];
    if (!in.base.starts_with("send") || in.predicate!="W") return false;
    const auto message=asm_message(in);
    return !message || message->memory!=AsmMemory::slm || !message->load();
  };
  const bool split_goto=std::ranges::any_of(reached,[&](size_t i) { return program.code[i].base=="goto" && splits(i); });
  std::map<size_t,std::set<size_t>> depends;
  if (std::ranges::any_of(reached,dpasw) || (split_goto && std::ranges::any_of(reached,nomask_send)))
    depends=asm_control_dependence(program,reached);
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
