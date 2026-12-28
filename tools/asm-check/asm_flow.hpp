#pragma once
#include <algorithm>
#include <bitset>
#include <cstdint>
#include <iterator>
#include <unordered_map>
#include <vector>

namespace zero {
// The two kinds of set a may-analysis carries: a sorted list of entries, or a bit for each unit. asm_join adds `from`
// to `into` and tells whether `into` grew.
using AsmList=std::vector<uint64_t>;
[[nodiscard]] inline bool asm_join(AsmList& into, const AsmList& from) {
  if (std::ranges::includes(into,from)) return false;
  AsmList both;
  std::ranges::set_union(into,from,std::back_inserter(both));
  into=std::move(both);
  return true;
}
template<size_t N> [[nodiscard]] bool asm_join(std::bitset<N>& into, const std::bitset<N>& from) {
  const auto before=into;
  into|=from;
  return into!=before;
}

// The worklist of a forward may-analysis, last in first out. `states` ends up with what enters each node reached from
// `start`; `visit(node, incoming, emit)` calls `emit(successor, outgoing)` for every way on.
template<class State, class Visit>
void asm_flow(std::unordered_map<uint64_t,State>& states, uint64_t start, State entry, Visit visit) {
  states[start]=std::move(entry);
  std::vector<uint64_t> work{start};
  const auto emit=[&](uint64_t node, const State& out) {
    const auto [at,added]=states.try_emplace(node,out);
    if (added || asm_join(at->second,out)) work.push_back(node);
  };
  while (!work.empty()) {
    const uint64_t node=work.back();
    work.pop_back();
    const State incoming=states.at(node);   // a copy: `emit` may grow the node's own state
    visit(node,incoming,emit);
  }
}
}
