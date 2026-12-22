#pragma once
// Which checkpoint of a sequence is written to disk after a reply, and which earlier write it makes redundant.
#include "runner/checkpoints.hpp"

namespace zero {
class WriteThrough {
 public:
  static constexpr size_t every=1024;  // tokens a conversation grows before it is written again
  struct Choice {
    std::shared_ptr<const Checkpoint> entry;
    std::vector<uint32_t> replaces;  // the state two writes back, when the entry extends it
  };
  // The longest of `entries` that begins `sequence`; null when none is due.
  [[nodiscard]] Choice choose(std::span<const std::shared_ptr<const Checkpoint>> entries,
                              std::span<const uint32_t> sequence) const;
  // Once a chosen entry was queued.
  void wrote(const std::vector<uint32_t>& tokens);
 private:
  std::vector<uint32_t> last_, before_;
};
}
