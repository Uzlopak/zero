#pragma once
#include "core/status.hpp"
#include <array>
#include <cstddef>
#include <utility>
#include <memory>

namespace zero {
// A runner's graphs borrow that sequence's state and are used serially. Keep
// recent widths first and move only the owning pointers, never a recorded graph.
template<class Graph, size_t Capacity>
class PromptGraphs {
  static_assert(Capacity>0);
 public:
  template<class Create>
  [[nodiscard]] Result<Graph*> get(uint32_t width,Create create) {
    size_t i=0;
    while (i<Capacity && graphs_[i] && graphs_[i]->width!=width) ++i;
    if (i==Capacity || !graphs_[i]) {
      ZERO_ASSIGN(graph,create());
      if (i==Capacity) --i;
      graphs_[i]=std::move(graph);
    }
    while (i>0) {
      graphs_[i].swap(graphs_[i-1]);
      --i;
    }
    return graphs_.front().get();
  }
 private:
  std::array<std::unique_ptr<Graph>,Capacity> graphs_;
};
}
