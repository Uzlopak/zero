#pragma once
#include "core/status.hpp"
#include <cstdint>
#include <functional>
#include <memory>
#include <mutex>
#include <span>
#include <vector>

namespace zero {
// Only completed target-model work. Each slot writes to the same bounded totals.
// A joint pass may contain both prompt tails and generated rows.
class ExpertActivity {
 public:
  struct Phase {
    uint64_t rows=0;
    uint32_t latest_rows=0;
    std::vector<uint64_t> counts;
    std::vector<uint32_t> latest;
  };
  struct Snapshot {
    uint32_t layers, experts, used;
    Phase prefill, decode;
  };
  [[nodiscard]] static Result<std::shared_ptr<ExpertActivity>> create(uint32_t layers,uint32_t experts,uint32_t used);
  [[nodiscard]] Status groups(std::span<const uint32_t> data,size_t stride,uint32_t rows);
  // With pooled slots expert_lists keeps a cached list at its expert's number, its length in the lower half.
  [[nodiscard]] Status streamed(std::span<uint32_t> slots,size_t stride,std::span<const uint32_t> split,uint32_t rows,
                                bool pooled=false);
  [[nodiscard]] Status routes(std::span<const uint32_t> data,size_t stride,uint32_t rows,uint32_t prompt_mask);
  [[nodiscard]] Snapshot snapshot() const;
  // Sees each completed pass: whether it decoded, its rows, and how many of them picked each expert, by layer
  // then expert. It runs under the lock and must not call back in.
  using Observer=std::function<void(bool decode,uint32_t rows,std::span<const uint32_t> counts)>;
  void observe(Observer observer) {
    const std::lock_guard lock(mutex_);
    observer_=std::move(observer);
  }
 private:
  ExpertActivity(uint32_t layers,uint32_t experts,uint32_t used);
  mutable std::mutex mutex_;
  Snapshot data_;
  Observer observer_;
};
}
