#include "dispatch_graph.hpp"
#include <algorithm>
#include <map>
#include <set>
#include <tuple>

namespace zero {
Result<std::vector<DispatchDependency>> DispatchGraph::dependencies() const {
  for (const auto& dispatch : dispatches)
    if (dispatch.scope >= scopes.size()) return failure("dispatch scope index outside graph");
  for (const auto& command : commands)
    if (!command.is_barrier && command.dispatch >= dispatches.size())
      return failure("command dispatch index outside graph");
  struct Access { uint32_t dispatch, command; };
  std::map<uint32_t,Access> writers;
  std::map<uint32_t,std::vector<Access>> readers;
  std::vector<DispatchDependency> result;
  std::set<std::tuple<uint32_t,uint32_t,uint32_t,BufferHazard>> seen;
  uint32_t barrier = no_barrier;
  for (uint32_t i = 0; i < commands.size(); ++i) {
    const auto& c = commands[i];
    if (c.is_barrier) { barrier = i; continue; }
    const auto append = [&](Access from, uint32_t buffer, BufferHazard hazard) {
      if (from.dispatch == c.dispatch || !seen.emplace(from.dispatch,c.dispatch,buffer,hazard).second) return;
      result.push_back({from.dispatch,c.dispatch,buffer,
                       barrier != no_barrier && barrier > from.command ? barrier : no_barrier,hazard});
    };
    // Merge aliased descriptor bindings before updating access history.
    std::map<uint32_t,bool> uses;
    for (const auto& b : dispatches[c.dispatch].buffers) uses[b.buffer] = uses[b.buffer] || b.writes;
    for (auto [buffer, writes] : uses) {
      if (auto w = writers.find(buffer); w != writers.end())
        append(w->second,buffer,writes ? BufferHazard::waw : BufferHazard::raw);
      if (writes) {
        for (auto reader : readers[buffer]) append(reader,buffer,BufferHazard::war);
        readers[buffer].clear();
        writers.insert_or_assign(buffer,Access{c.dispatch,i});
      } else readers[buffer].push_back({c.dispatch,i});
    }
  }
  return result;
}

Result<std::vector<FusionCandidate>> DispatchGraph::fusion_candidates(uint32_t register_limit) const {
  std::vector<FusionCandidate> result;
  ZERO_ASSIGN(deps, dependencies());
  for (uint32_t i = 1; i+1 < commands.size(); ++i) {
    if (!commands[i].is_barrier || commands[i-1].is_barrier || commands[i+1].is_barrier) continue;
    const auto from = commands[i-1].dispatch, to = commands[i+1].dispatch;
    const auto& a = dispatches[from];
    const auto& b = dispatches[to];
    if (!a.registers || !b.registers || a.registers > register_limit || b.registers > register_limit ||
        a.indirect_buffer || b.indirect_buffer || a.scope != b.scope) continue;
    if (std::ranges::any_of(deps,[&](const auto& d) {
      return d.producer == from && d.consumer == to && d.barrier_command == i &&
             d.hazard == BufferHazard::raw;
    })) result.push_back({from,to,i});
  }
  std::ranges::stable_sort(result,{},[&](auto c) {
    return dispatches[c.producer].registers + dispatches[c.consumer].registers;
  });
  return result;
}
}
