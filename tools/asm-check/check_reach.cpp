#include "check_reach.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "check_thread.hpp"
#include <algorithm>
#include <map>
#include <numeric>
#include <set>
#include <unordered_map>

namespace zero {
namespace {
bool jump(const AsmInstruction& in) { return in.base=="jmpi" || in.base=="goto"; }
bool holds(std::string_view condition, int64_t a, int64_t b) {
  return condition=="(eq)" ? a==b : condition=="(ne)" ? a!=b : condition=="(lt)" ? a<b : condition=="(le)" ? a<=b :
      condition=="(gt)" ? a>b : a>=b;
}

// What a predicate lets through: every thread alike, or `through` by thread, which is all of its lanes, and `kept` none.
struct Branch { bool together=true; std::vector<bool> through, kept; };

// For each instruction the writers of `flag` whose value it may find there, the start of the kernel among them.
std::unordered_map<uint64_t,AsmList> writers(const AsmProgram& program, std::string_view flag) {
  constexpr uint64_t kNone=~uint64_t{0};
  std::unordered_map<uint64_t,AsmList> states;
  asm_flow(states,0,AsmList{kNone},[&](uint64_t at, const AsmList& incoming, auto&& emit) {
    const auto& in=program.code[at];
    AsmList out=incoming;
    // A flag written as a register may be any of them.
    const bool moved=!in.operands.empty() && in.operands[0].file==AsmFile::flag;
    // A sel only names the flag its condition would use.
    if (moved || (in.flag==flag && in.base!="sel" && in.base!="csel")) {
      if (in.predicate_flag.empty() && !moved) out={at};
      else if (!std::ranges::binary_search(out,at)) out.insert(std::ranges::upper_bound(out,at),at);
    }
    // The first round, as the addresses are: not along jumps back.
    for (const size_t next:asm_successors(program,at))
      if (next>at && next<program.code.size()) emit(next,out);
  });
  return states;
}

// The compares whose flag may guard `at`; nothing where something else may have written it.
using Writers=std::unordered_map<std::string_view,std::unordered_map<uint64_t,AsmList>>;
AsmList setters(const AsmProgram& program, Writers& known, size_t at) {
  const auto flag=program.code[at].predicate_flag;
  auto found=known.find(flag);
  if (found==known.end()) found=known.emplace(flag,writers(program,flag)).first;
  const auto state=found->second.find(at);
  if (state==found->second.end()) return {};
  // The start's mark sorts last. A way without a writer cannot run: a kernel does not read a flag it never set.
  AsmList writes=state->second;
  if (writes.size()>1 && writes.back()>=program.code.size()) writes.pop_back();
  for (const uint64_t k:writes) {
    if (k>=program.code.size()) return {};
    const auto& in=program.code[k];
    const bool tests=in.base=="cmp" || in.base=="cmpn" || (in.base=="and" && (in.condition=="(eq)" || in.condition=="(ne)"));
    if (!tests || (!in.predicate_flag.empty() && in.predicate_flag!=flag)) return {};
  }
  return writes;
}
bool alike(const std::vector<std::pair<Affine,Affine>>& values) {
  return !values.empty() && std::ranges::all_of(values,[](const auto& v) { return v.first.uniform() && v.second.uniform(); });
}

std::optional<Branch> passing(const AsmProgram& program, const AffineFacts& facts, Writers& known, size_t at,
    uint32_t threads) {
  const auto& user=program.code[at];
  if (user.predicate.contains("any") || user.predicate.contains("all")) return {};
  const auto sets=setters(program,known,at);
  if (sets.empty()) return {};
  Branch branch;
  // Every compare of what all threads have alike leaves a flag they have alike.
  if (std::ranges::all_of(sets,[&](uint64_t k) { return alike(facts.compared[k]); })) return branch;
  // Which threads: from the one compare.
  if (sets.size()!=1 || !program.code[sets[0]].predicate_flag.empty()) return {};
  const auto& cmp=program.code[sets[0]];
  const auto& values=facts.compared[sets[0]];
  if (values.empty()) return {};
  // A jmpi takes lane 0; a goto goes only if every lane does; a message of one lane reads its own.
  if (user.base!="goto" && user.base!="jmpi" && user.lanes>1) return {};
  const size_t lanes=user.base=="goto" ? values.size() : 1;
  const bool inverted=user.predicate.contains('~'), sign=cmp.operands[1].type=="d" || cmp.operands[1].type=="w";
  branch.together=false;
  branch.through.assign(threads,true);
  branch.kept.assign(threads,true);
  for (size_t lane=0;lane<lanes;++lane) {
    const auto& [a,b]=values[lane];
    if (a.sym || b.sym || a.kind!=AffineKind::plain || b.kind!=AffineKind::plain) return {};
    for (uint32_t thread=0;thread<threads;++thread) {
      int64_t left=a.constant+a.step*thread, right=b.constant+b.step*thread;
      // An `and` compares its result with zero.
      if (cmp.base=="and") { left=int64_t(uint32_t(left)&uint32_t(right)); right=0; }
      const bool passes=sign ? holds(cmp.condition,int32_t(left),int32_t(right))
          : holds(cmp.condition,int64_t(uint32_t(left)),int64_t(uint32_t(right)));
      branch.through[thread]=branch.through[thread] && passes!=inverted;
      branch.kept[thread]=branch.kept[thread] && passes==inverted;
    }
  }
  return branch;
}

// The instructions some lane gets to from `start`.
std::vector<bool> ahead(const AsmProgram& program, size_t start) {
  std::vector<bool> seen(program.code.size());
  std::vector<size_t> open{start};
  while (!open.empty()) {
    const size_t i=open.back();
    open.pop_back();
    if (i>=program.code.size() || seen[i]) continue;
    seen[i]=true;
    for (const size_t next:asm_lane_successors(program,i)) open.push_back(next);
  }
  return seen;
}
}

Result<std::vector<std::optional<std::vector<bool>>>> asm_threads_at(const AsmProgram& program, const AsmInfo& info,
    const AffineFacts& facts) {
  const uint32_t threads=asm_group_threads(info);
  std::vector<std::optional<std::vector<bool>>> found(program.code.size(),std::vector<bool>(threads,true));
  std::vector<size_t> all(program.code.size());
  std::iota(all.begin(),all.end(),0);
  auto depends=asm_control_dependence(program,all,asm_lane_successors);
  Writers known;
  const auto keep=[&](size_t i, const std::vector<bool>& through, bool wanted) {
    for (uint32_t thread=0;thread<threads;++thread) (*found[i])[thread]=(*found[i])[thread] && through[thread]==wanted;
  };
  for (size_t i=0;i<program.code.size();++i) {
    if (!program.code[i].predicate_flag.empty() && !jump(program.code[i])) {
      const auto branch=passing(program,facts,known,i,threads);
      if (!branch) found[i]=std::nullopt;
      else if (!branch->together) keep(i,branch->through,true);
    }
    std::set<size_t> seen;
    std::vector<size_t> open(depends[i].begin(),depends[i].end());
    while (!open.empty() && found[i]) {
      const size_t j=open.back();
      open.pop_back();
      if (!seen.insert(j).second) continue;
      open.insert(open.end(),depends[j].begin(),depends[j].end());
      const auto& in=program.code[j];
      if (!jump(in) || in.operands.empty()) continue;
      const auto target=program.labels.find(in.operands[0].text);
      // A jump back decides about later rounds, not about the first.
      if (target!=program.labels.end() && target->second<=j) continue;
      const auto branch=passing(program,facts,known,j,threads);
      if (!branch) { found[i]=std::nullopt; continue; }
      if (branch->together) continue;
      // Only a jump over the instruction is followed: it runs in the threads that do not take it.
      if (target!=program.labels.end() && i>j && i<target->second) keep(i,branch->through,false);
      else if (std::ranges::count(branch->through,true)%threads) found[i]=std::nullopt;
    }
  }
  return found;
}

Result<std::vector<std::optional<size_t>>> asm_split_by(const AsmProgram& program, const AsmInfo& info) {
  std::vector<std::optional<size_t>> found(program.code.size());
  const uint32_t threads=asm_group_threads(info);
  if (threads<2) return found;
  ZERO_ASSIGN(facts,asm_thread_facts(program,info));
  Writers known;
  // The jumps that send whole threads apart, each with what both ways lead to: empty where one thread goes each way alone.
  // A thread whose lanes differ goes both ways, so beside threads of one way only the other way can leave anyone out.
  std::map<size_t,std::vector<bool>> splitting;
  for (size_t j=0;j<program.code.size();++j) {
    if (!jump(program.code[j]) || program.code[j].predicate_flag.empty()) continue;
    const auto branch=passing(program,facts,known,j,threads);
    if (!branch || branch->together) continue;
    const auto taken=std::ranges::count(branch->through,true), left=std::ranges::count(branch->kept,true);
    if (taken && left) splitting.emplace(j,std::vector<bool>{});
    else if ((taken && taken<threads) || (left && left<threads)) {
      // The one way of the threads that do not differ.
      const auto& operands=program.code[j].operands;
      const auto target=program.labels.find(operands.back().text);
      if (target!=program.labels.end()) splitting.emplace(j,ahead(program,taken ? target->second : j+1));
    }
  }
  if (splitting.empty()) return found;
  std::vector<size_t> all(program.code.size());
  std::iota(all.begin(),all.end(),0);
  auto depends=asm_control_dependence(program,all,asm_lane_successors);
  // A jump decides directly, or by deciding whether a jump that does is reached.
  for (size_t i=0;i<program.code.size();++i) {
    std::set<size_t> seen;
    std::vector<size_t> open(depends[i].begin(),depends[i].end());
    while (!open.empty() && !found[i]) {
      const size_t j=open.back();
      open.pop_back();
      if (!seen.insert(j).second) continue;
      const auto split=splitting.find(j);
      if (split!=splitting.end() && (split->second.empty() || !split->second[i])) found[i]=j;
      else open.insert(open.end(),depends[j].begin(),depends[j].end());
    }
  }
  return found;
}
}
