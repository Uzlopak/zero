#pragma once
#include "core/status.hpp"

#include <chrono>
#include <functional>
#include <memory>

namespace zero {
struct EngramKeeperTimes {
  std::chrono::milliseconds interval{8}, window{500};
};

// Keeps a drive awake between lookups. One that has had nothing to do for 10-20 ms is slow to answer: a token's engram
// rows took 2.2 ms against 0.5, and a token's GPU time is longer than that. From a lookup until `window` has passed,
// `wake` runs, on the keeper's thread, each time `interval` goes by without another lookup.
class EngramKeeper {
 public:
  [[nodiscard]] static Result<std::unique_ptr<EngramKeeper>> create(std::function<void()> wake,
                                                                    EngramKeeperTimes times={});
  ~EngramKeeper();
  void used();  // a lookup has just been made
 private:
  struct State;
  EngramKeeper();
  std::unique_ptr<State> state_;
};
}
