#include "check_pairs_why.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include <algorithm>
#include <format>
#include <set>

namespace zero {
namespace {
// A unit with a definition that reaches an instruction: the index of the writer plus 1, or 0 for the thread payload.
uint64_t definition(uint32_t unit, size_t writer) { return uint64_t(unit)<<32 | writer; }

// For each instruction, the definitions of every unit that reach it.
std::unordered_map<uint64_t,AsmList> reaching(const AsmProgram& program, const PairAnalysis& analysis) {
  AsmList entry;
  for (uint32_t u=0;u<kUnits;++u) if (analysis.entry[u]) entry.push_back(definition(u,0));
  std::unordered_map<uint64_t,AsmList> before;
  asm_flow(before,0,entry,[&](uint64_t at, const AsmList& incoming, const auto& emit) {
    AsmList state=incoming;
    for (const auto& effect:analysis.effects[at])
      for (const uint32_t unit:effect.touched) {
        if (program.code[at].predicate_flag.empty() && std::ranges::contains(effect.full,unit))
          std::erase_if(state,[&](uint64_t d) { return d>>32==unit; });
        const uint64_t added=definition(unit,at+1);
        const auto place=std::ranges::lower_bound(state,added);
        if (place==state.end() || *place!=added) state.insert(place,added);
      }
    for (const size_t next:asm_successors(program,at)) emit(next,state);
  });
  return before;
}

std::string unit_name(uint32_t unit) {
  if (unit==kUnitPayload || unit==2 || unit==5) return unit==5 ? "r0.5" : "r0.2";
  if (asm_register_unit(unit)) return std::format("r{}.{}",unit/8,unit%8);
  if (unit<kUnitAcc) return std::format("f{}.{}",(unit-kUnitFlag)/2,(unit-kUnitFlag)%2);
  return unit>=kUnitAddress ? std::format("a0.{}",unit-kUnitAddress) : "acc";
}
}

PairReason pair_reason(const AsmProgram& program, const PairAnalysis& analysis, size_t jump) {
  const auto before=reaching(program,analysis);
  const auto& flag_name=program.code[jump].predicate_flag;
  const uint32_t flag=asm_flag_unit(uint32_t(flag_name[1]-'0'),uint32_t(flag_name[3]-'0'));
  PairReason reason;
  std::vector<std::pair<size_t,uint32_t>> work{{jump,flag}};
  std::set<std::pair<size_t,uint32_t>> seen;
  std::set<size_t> lines;
  std::set<std::string> sources;
  while (!work.empty()) {
    const auto [at,unit]=work.back();
    work.pop_back();
    const auto found=before.find(at);
    if (found==before.end()) continue;
    for (const uint64_t d:found->second) {
      if (d>>32!=unit) continue;
      const size_t writer=size_t(d&0xFFFFFFFF);
      if (!writer) { sources.insert(unit_name(unit)); continue; }
      const size_t i=writer-1;
      if (at==jump && unit==flag) reason.flag_line=std::max(reason.flag_line,program.code[i].line);
      if (!seen.insert({i,unit}).second) continue;
      const auto& in=program.code[i];
      const auto incoming=analysis.before.find(i);
      if (incoming==analysis.before.end()) continue;
      const auto& state=incoming->second;
      const uint32_t guard=in.predicate_flag.empty() ? 0
          : asm_flag_unit(uint32_t(in.predicate_flag[1]-'0'),uint32_t(in.predicate_flag[3]-'0'));
      const bool guarded=guard && state[guard];
      for (const auto& effect:analysis.effects[i]) {
        std::vector<uint32_t> dependent;
        std::ranges::copy_if(effect.reads,std::back_inserter(dependent),[&](uint32_t u) { return state[u]; });
        // A read through a0 that differs is where the chain starts, unless its address says more.
        const bool read_through=differs_through(effect,state);
        if (!std::ranges::contains(effect.touched,unit) || (!effect.by_itself && !read_through && !guarded && dependent.empty()))
          continue;
        lines.insert(in.line);
        if (effect.by_itself || (read_through && dependent.empty())) sources.insert(std::format("line {}",in.line));
        for (const uint32_t u:dependent) work.push_back({i,u});
        if (guarded) work.push_back({i,guard});
      }
      if (guard && state[unit]) work.push_back({i,unit});
    }
  }
  std::string from, through;
  for (const auto& source:sources) from+=(from.empty() ? "" : ", ")+source;
  // The first and last few lines of a long chain are enough to follow it.
  size_t index=0;
  for (const size_t line:lines) {
    if (lines.size()<=8 || index<4 || index+4>=lines.size())
      through+=(through.empty() ? "line " : ", ")+std::to_string(line);
    else if (index==4) through+=", ...";
    ++index;
  }
  reason.text="the thread number comes from "+(from.empty() ? std::string("the payload") : from);
  if (!through.empty()) reason.text+=" through "+through;
  return reason;
}
}
