#include "runner/checkpoint_budget.hpp"

#include "core/test_support.hpp"

#include <array>
#include <limits>

namespace zero {
namespace {
using Entry = CheckpointBudget::Entry;

std::vector<HostBytes> block(size_t first, size_t second) {
  return test_value(host_block(std::array{first, second}, {}));
}

std::shared_ptr<Checkpoint> snapshot(std::vector<uint32_t> tokens, size_t bytes = 0) {
  auto entry = std::make_shared<Checkpoint>();
  entry->tokens = std::move(tokens);
  entry->end = true;
  if (bytes) entry->whole.push_back(test_value(HostBytes::create(bytes)));
  return entry;
}

struct Slots {
  CheckpointBudget budget;
  std::array<std::vector<Entry>, 3> kept;
  std::vector<size_t> evictions;

  explicit Slots(size_t limit) : budget(limit) {}

  [[nodiscard]] CheckpointBudget::Evict evict() {
    return [&](size_t slot, const Checkpoint* checkpoint) {
      evictions.push_back(slot);
      std::erase_if(kept[slot], [&](const Entry& entry) { return entry.get() == checkpoint; });
    };
  }

  void keep(size_t slot, Entry entry, size_t bytes) {
    auto reservation = test_value(budget.reserve(bytes, evict()));
    test_ok(reservation.publish(slot, entry));
    kept[slot].push_back(std::move(entry));
  }

  void drop(size_t slot, const Entry& entry) {
    budget.erase(slot, entry.get());
    std::erase(kept[slot], entry);
  }
};

void check_optional_only() {
  Slots slots(64);
  slots.keep(0,snapshot({1},16),16);
  auto spare=snapshot({2},16);
  spare->retention.optional=true;
  slots.keep(1,std::move(spare),16);
  test_require(slots.budget.evict_one(slots.evict(),true) && !slots.budget.evict_one(slots.evict(),true)
               && slots.evictions==std::vector<size_t>{1} && slots.budget.usage().realized==16,
               "memory pressure may reclaim only optional checkpoints");
}

void check_shared_storage() {
  Slots slots(64);
  auto shared = std::make_shared<Segment>();
  shared->rows = block(16, 8);
  auto a = snapshot({1});
  a->whole = block(7, 9);
  a->segments = {shared};
  auto b = snapshot({1, 2});
  b->whole = a->whole;
  b->segments = {shared};
  slots.keep(0, a, 40);
  slots.keep(1, a, 0);
  slots.keep(2, b, 0);
  test_require(slots.budget.usage().realized == 40, "whole and segment aliases charge once");
  test_require(slots.budget.entries(1) == std::vector<Entry>{a}, "slot export stays local");
  slots.drop(0, a);
  slots.drop(1, a);
  a.reset();
  test_require(slots.budget.usage().realized == 40, "other snapshot keeps the shared allocations");
  auto borrowed_slice = b->whole.back();
  slots.drop(2, b);
  b.reset();
  shared.reset();
  slots.budget.reconcile();
  test_require(slots.budget.usage().realized == 16, "remaining slice keeps its full backing allocation");
  borrowed_slice = {};
  slots.budget.reconcile();
  test_require(slots.budget.usage().realized == 0, "last owner releases all realized bytes");
}

void check_pending_copy() {
  Slots slots(32);
  auto pending = std::make_shared<Segment>();
  pending->pending = 24;
  auto a = snapshot({1});
  auto b = snapshot({1, 2});
  a->segments = b->segments = {pending};
  slots.keep(0, a, 24);
  slots.keep(1, b, 0);
  const auto lazy = slots.budget.usage();
  test_require(lazy.realized == 0 && lazy.pending == 24 && lazy.reserved == 0,
               "lazy segment contributes a single promise and no RAM");
  {
    auto copying = test_value(slots.budget.reserve_pending(pending, 28, slots.evict()));
    const auto during = slots.budget.usage();
    test_require(during.realized == 0 && during.pending == 0 && during.reserved == 28,
                 "copy reservation replaces its old promise");
    test_require(!slots.budget.reserve_pending(pending, 1, slots.evict()), "one copy per segment");
    const HostAlloc fail = [](size_t) -> Result<std::shared_ptr<uint8_t>> {
      return failure("test allocation failure", ErrorCode::internal);
    };
    test_require(!HostBytes::create(28, fail), "simulate a failed allocation");
  }
  test_require(pending->rows.empty() && slots.budget.usage().pending == 24 &&
                   slots.budget.usage().reserved == 0, "failed copy restores the original promise");
  auto copying = test_value(slots.budget.reserve_pending(pending, 28, slots.evict()));
  test_require(!copying.materialize(block(20, 20)) && pending->rows.empty(),
               "actual bytes exceeding the budget leave the segment pending");
  test_ok(copying.materialize(block(10, 14)));
  const auto after = slots.budget.usage();
  test_require(after.realized == 24 && after.pending == 0 && after.reserved == 0,
               "successful copy reconciles actual size once for every owner");
}

void check_global_lru() {
  Slots slots(100);
  slots.keep(0, snapshot({1}, 55), 55);
  slots.keep(1, snapshot({2}, 20), 20);
  slots.keep(2, snapshot({3}, 20), 20);
  test_require(slots.budget.usage().realized == 95, "a skewed slot can exceed an equal slice");
  {
    const auto pinned = slots.budget.pin(slots.kept[0][0]);
    slots.budget.touch(1, slots.kept[1][0]);
    auto reservation = test_value(slots.budget.reserve(25, slots.evict()));
    test_require(slots.evictions == std::vector<size_t>{2}, "skip pinned oldest and honor global recency");
    reservation.cancel();
  }
  test_require(slots.budget.usage().reserved == 0, "cancel releases the reservation");
  auto reservation = test_value(slots.budget.reserve(45, slots.evict()));
  test_require(slots.evictions == std::vector<size_t>{2, 0}, "oldest becomes eligible after unpin");
}

void check_replacement_and_stale() {
  Slots slots(100);
  auto old = snapshot({1}, 20);
  slots.keep(0, old, 20);
  slots.keep(1, old, 0);
  auto longer = snapshot({1, 2}, 30);
  slots.keep(0, longer, 30);
  // The slot store's replacement policy drops the shorter end from its own membership.
  slots.drop(0, old);
  test_require(slots.budget.entries(0) == std::vector<Entry>{longer} &&
                   slots.budget.entries(1) == std::vector<Entry>{old},
               "replacing a shorter end affects only the publishing slot");
  old.reset();
  slots.kept[1].clear();
  slots.budget.reconcile();
  test_require(slots.budget.entries(1).empty() && slots.budget.usage().realized == 30,
               "reconcile removes stale weak entries and their expired allocations");
}

void check_limits() {
  Slots off(0);
  test_require(!off.budget.reserve(0, off.evict()), "zero budget retains no RAM checkpoints");
  Slots slots(30);
  slots.keep(0, snapshot({1}, 20), 20);
  test_require(!slots.budget.reserve(31, slots.evict()) && slots.evictions.empty(),
               "entry too large leaves live slots alone");
  auto held = test_value(slots.budget.reserve(10));
  test_require(!slots.budget.reserve(1), "outstanding reservation limits further admission");
  auto candidate = snapshot({2}, 11);
  test_require(!held.publish(1, candidate) && slots.budget.entries(1).empty(),
               "failed publication keeps membership unchanged");
  held.cancel();
  test_require(slots.budget.usage().reserved == 0, "failed publication can be cancelled");

  constexpr auto max = std::numeric_limits<size_t>::max();
  CheckpointBudget huge(max);
  auto wide = test_value(huge.reserve(max));
  auto overflowing = snapshot({3});
  auto first = std::make_shared<Segment>(), second = std::make_shared<Segment>();
  first->pending = max;
  second->pending = 1;
  overflowing->segments = {first, second};
  test_require(!wide.publish(0, overflowing), "reject an overflowing sum of pending promises");
}
}
}

int main() {
  zero::check_optional_only();
  zero::check_shared_storage();
  zero::check_pending_copy();
  zero::check_global_lru();
  zero::check_replacement_and_stale();
  zero::check_limits();
}
