#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <unordered_map>
#include <vector>

namespace zero {

class NgramDraft {
 public:
  void append(uint32_t token);
  void append(std::span<const uint32_t> tokens);

  // Borrows a known continuation from history until the next append.
  std::span<const uint32_t> propose(size_t max_tokens) const;

 private:
  static constexpr size_t kMinSuffix = 2;
  static constexpr size_t kMaxSuffix = 4;
  static constexpr size_t kMaxProposal = 6;
  using Key = std::array<uint32_t, kMaxSuffix>;
  struct KeyHash {
    size_t operator()(const Key& key) const noexcept;
  };
  using Index = std::unordered_map<Key, size_t, KeyHash>;

  Key key_ending_at(size_t end, size_t length) const;

  std::vector<uint32_t> history_;
  // Each suffix length has its own index. Full token keys resolve hash collisions.
  std::array<Index, kMaxSuffix - kMinSuffix + 1> continuations_;
};

bool run_model_ngram_tests();

} // namespace zero
