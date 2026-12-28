#include "asm_values.hpp"
#include "asm_cfg.hpp"
#include <algorithm>
#include <set>

namespace zero {
uint32_t AsmValueSets::number(std::vector<uint64_t> values) {
  const auto [at,added]=numbers_.try_emplace(std::move(values),uint32_t(sets_.size()));
  if (added) sets_.push_back(&at->first);
  return at->second;
}

uint32_t AsmValueSets::one(uint64_t value) {
  const auto found=ones_.find(value);
  if (found!=ones_.end()) return found->second;
  return ones_[value]=number({value});
}

uint32_t AsmValueSets::join(uint32_t a, uint32_t b) {
  if (a==b) return a;
  const uint64_t pair=uint64_t(std::min(a,b))<<32 | std::max(a,b);
  const auto found=joins_.find(pair);
  if (found!=joins_.end()) return found->second;
  std::vector<uint64_t> both;
  std::ranges::set_union(*sets_[a],*sets_[b],std::back_inserter(both));
  return joins_[pair]=number(std::move(both));
}

namespace {
using State=std::vector<uint32_t>;   // a set for each slot

// `may`: the instruction runs for other lanes while these wait, so it can change a value but not surely.
void step(const AsmValueFlow& flow, size_t i, State& state, bool may, AsmValueSets& sets, std::vector<uint32_t>& made) {
  const AsmUse& use=flow.uses[i];
  if (use.writes.empty() || (!flow.copy[i] && flow.matched[i]==kAsmUnmatched)) return;
  made.clear();
  const size_t constant=flow.constant[i];
  for (size_t k=0;k<use.writes.size();++k) {
    if (flow.copy[i]) made.push_back(state[use.reads[0].slots[k]]);
    else if (constant==kAsmUnmatched) made.push_back(sets.one(uint64_t(flow.matched[i])<<16 | k));
    else made.push_back(sets.one(uint64_t(constant)<<16 | k%asm_type_bytes(flow.program.code[i].operands[0].type)));
  }
  for (size_t k=0;k<use.writes.size();++k) {
    uint32_t& at=state[use.writes[k]];
    at=may || use.predicated ? sets.join(at,made[k]) : made[k];
  }
}
}

std::vector<std::map<uint32_t,std::vector<uint32_t>>> asm_source_values(const AsmValueFlow& flow, size_t count,
    AsmValueSets& sets) {
  std::vector<std::map<uint32_t,std::vector<uint32_t>>> sources(count);
  const size_t size=flow.program.code.size();
  if (!size) return sources;
  const auto skips=asm_skips(flow.program);
  std::vector<State> entry(size);   // of the first instruction of each block reached
  entry[0].resize(kSlots);
  for (uint32_t s=0;s<kSlots;++s) entry[0][s]=sets.one(kAsmStart|s);
  std::vector<uint32_t> made;
  // The earliest block first: most of the code then is walked once the ways into it are known.
  for (std::set<size_t> pending{0};!pending.empty();) {
    const size_t first=*pending.begin();
    pending.erase(pending.begin());
    State state=entry[first];
    const size_t last=asm_block_end(flow.program,first);
    for (size_t i=first;i<=last;++i) step(flow,i,state,false,sets,made);
    for (const size_t next:asm_lane_successors(flow.program,last)) {
      State out=state;
      for (const AsmSkip& skip:skips)
        if (skip.branch==last && skip.arrival==next)
          for (size_t i=skip.first;i<=skip.last;++i)
            if (flow.program.code[i].predicate.starts_with("W")) step(flow,i,out,true,sets,made);
      bool changed=entry[next].empty();
      if (changed) entry[next]=std::move(out);
      else for (uint32_t s=0;s<kSlots;++s) {
        const uint32_t joined=sets.join(entry[next][s],out[s]);
        changed=changed || joined!=entry[next][s];
        entry[next][s]=joined;
      }
      if (changed) pending.insert(next);
    }
  }
  for (size_t first=0;first<size;++first) {
    if (entry[first].empty()) continue;
    State state=entry[first];
    for (size_t i=first;i<=asm_block_end(flow.program,first);++i) {
      if (flow.matched[i]!=kAsmUnmatched)
        for (const AsmRead& read:flow.uses[i].reads) {
          auto& had=sources[flow.matched[i]][read.operand];
          had.clear();
          for (const uint32_t slot:read.slots) had.push_back(state[slot]);
        }
      step(flow,i,state,false,sets,made);
    }
  }
  return sources;
}
}
