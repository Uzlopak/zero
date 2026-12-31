#include "asm_schedule.hpp"
#include <algorithm>
#include <unordered_map>

namespace zero {
namespace {
struct Edge { uint32_t to=0, after=0; };   // `to` issues at least `after` behind
struct Graph { std::vector<std::vector<Edge>> next; std::vector<uint32_t> waiting; };

Graph depend(const std::vector<AsmStep>& steps) {
  Graph graph{std::vector<std::vector<Edge>>(steps.size()),std::vector<uint32_t>(steps.size())};
  struct Byte { int64_t writer=-1; std::vector<uint32_t> readers; };
  std::unordered_map<uint32_t,Byte> bytes;
  const auto link=[&](uint32_t from, uint32_t to, uint32_t after) {
    if (from==to) return;
    auto& edges=graph.next[from];
    if (!edges.empty() && edges.back().to==to) { edges.back().after=std::max(edges.back().after,after); return; }
    edges.push_back({to,after});
    ++graph.waiting[to];
  };
  for (uint32_t i=0;i<steps.size();++i) {
    for (const uint32_t at:steps[i].reads) {
      auto& byte=bytes[at];
      if (byte.writer>=0) link(uint32_t(byte.writer),i,steps[size_t(byte.writer)].latency);
      byte.readers.push_back(i);
    }
    for (const uint32_t at:steps[i].writes) {
      auto& byte=bytes[at];
      if (byte.writer>=0) link(uint32_t(byte.writer),i,steps[size_t(byte.writer)].gap);
      for (const uint32_t reader:byte.readers) link(reader,i,steps[reader].gap);
      byte={i,{}};
    }
  }
  return graph;
}
}

AsmScheduled asm_schedule(const std::vector<AsmStep>& steps, std::vector<uint32_t>* order) {
  auto graph=depend(steps);
  const size_t size=steps.size();
  AsmScheduled times;
  std::vector<uint32_t> earliest(size);
  uint32_t clock=0;
  const auto issue=[&](uint32_t i, uint32_t& end) {
    const uint32_t at=std::max(clock,earliest[i]);
    clock=at+steps[i].gap;
    end=std::max(end,at+steps[i].latency);
    for (const Edge& edge:graph.next[i]) earliest[edge.to]=std::max(earliest[edge.to],at+edge.after);
  };
  for (uint32_t i=0;i<size;++i) issue(i,times.written);

  // Then, of what can go within one issue of the soonest, the one with the longest way to the end behind it: a filler
  // that starts just before a longer chain is ready would hold that chain up.
  std::vector<uint32_t> height(size), ready;
  for (size_t i=size;i-->0;) {
    height[i]=steps[i].latency;
    for (const Edge& edge:graph.next[i]) height[i]=std::max(height[i],edge.after+height[edge.to]);
  }
  std::ranges::fill(earliest,0);
  clock=0;
  if (order) order->clear();
  for (uint32_t i=0;i<size;++i) if (!graph.waiting[i]) ready.push_back(i);
  while (!ready.empty()) {
    const auto at=[&](uint32_t i) { return std::max(clock,earliest[i]); };
    const uint32_t soonest=*std::ranges::min_element(ready,{},at), limit=at(soonest)+steps[soonest].gap;
    const auto best=std::ranges::min_element(ready,[&](uint32_t a, uint32_t b) {
      const bool left=at(a)<limit, right=at(b)<limit;
      if (left!=right) return left;
      return height[a]!=height[b] ? height[a]>height[b] : at(a)!=at(b) ? at(a)<at(b) : a<b;
    });
    const uint32_t i=*best;
    ready.erase(best);
    if (order) order->push_back(i);
    issue(i,times.moved);
    for (const Edge& edge:graph.next[i]) if (!--graph.waiting[edge.to]) ready.push_back(edge.to);
  }
  return times;
}
}
