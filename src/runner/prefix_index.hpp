#pragma once
#include "runner/checkpoints.hpp"
#include <limits>

namespace zero {

// One index per compatible namespace and model state. The caller serializes
// access and publishes immutable snapshots after checking model compatibility.
class CheckpointPrefixIndex {
 public:
  using Entry = std::shared_ptr<const Checkpoint>;

  [[nodiscard]] Status add(const Entry& entry);
  // The result ends within usable_limit and strictly before the prompt ends.
  [[nodiscard]] Entry find(std::span<const uint32_t> input,
                           size_t usable_limit = std::numeric_limits<size_t>::max()) const;
  void erase(const Entry& entry);
  void prune();

 private:
  struct Node {
    uint32_t first = 0;
    size_t end = 0;
    std::weak_ptr<const Checkpoint> backing{};
    std::vector<std::weak_ptr<const Checkpoint>> members{};
    std::vector<Node> children{};

    [[nodiscard]] Entry representative() const;
    bool compact();
    bool erase(const Entry& entry);
    bool prune();
  };
  Node root_;
};
}
