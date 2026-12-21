#include "runner/checkpoint_budget.hpp"

#include "core/test_support.hpp"

#include <algorithm>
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

void check_collective_release() {
  Slots slots(64);
  slots.budget.rank(serve::EvictionPolicy::saved_time_per_mib,1);
  slots.budget.measure_eviction();
  auto row=std::make_shared<Segment>();
  row->rows=block(16,16);
  for (uint32_t i=0;i<2;++i) {
    auto a=snapshot({1,i});
    a->retention.optional=i==0;
    a->segments={row};
    slots.keep(i,std::move(a),i?0:32);
  }
  slots.keep(2,slots.kept[0].front(),0);
  test_require(!slots.budget.evict_one(slots.evict()),"live KV prevents collective release");
  row.reset();
  test_require(!slots.budget.evict_one(slots.evict(),true),"optional pressure cannot take a required co-owner");
  {
    const auto pin=slots.budget.pin(slots.kept[1].front());
    test_require(!slots.budget.evict_one(slots.evict()) && slots.evictions.empty(),
                 "a pinned co-owner prevents partial eviction");
  }
  auto slices=block(8,24);
  auto reader=slices.front();
  for (uint32_t i=0;i<2;++i) {
    auto a=snapshot({2,i});
    a->whole.push_back(std::move(slices[i]));
    slots.keep(i,std::move(a),i?0:32);
  }
  test_require(slots.budget.evict_one(slots.evict()) && slots.budget.usage().realized==32 &&
               slots.kept[2].empty() && slots.kept[0].size()==1 && slots.kept[1].size()==1,
               "release just the shared segment and every slot membership");
  test_require(!slots.budget.evict_one(slots.evict()),"external slice prevents reclaiming a whole block");
  reader={};
  test_require(slots.budget.evict_one(slots.evict()) && !slots.budget.usage().realized &&
               slots.budget.eviction_stats().freed==64 && slots.budget.eviction_stats().decisions==2,
               "two backing allocations reclaimed exactly once each");
}

void check_alternative_rankings() {
  using enum serve::EvictionPolicy;
  Slots recent(40);
  recent.budget.rank(recent_session,1);
  recent.keep(0,snapshot({1},20),20);
  recent.budget.restored(*recent.kept[0].front(),0);
  recent.keep(1,snapshot({2,3},20),20);
  recent.keep(2,snapshot({3},20),20);
  test_require(recent.evictions==std::vector<size_t>{1},"prefer a resumed branch independent of rebuild cost");
  recent.budget.restored(*recent.kept[2].front(),0);
  test_require(recent.budget.evict_one(recent.evict()) && recent.evictions.back()==0,
               "all preferred branches are still reclaimable");

  Slots cost(60);
  cost.budget.rank(recurrent_rebuild,1);
  cost.keep(0,snapshot({1,2,3,4},20),20);
  cost.keep(1,snapshot({9,8},20),20);
  cost.keep(2,snapshot({1,2,3,4,5},20),20);
  test_require(cost.budget.evict_one(cost.evict()) && cost.evictions.back()==2,
               "a one-token extension is cheaper to rebuild than an unrelated two-token path");
  cost.keep(2,snapshot({1,2,3,4,5},20),20);
  cost.drop(0,cost.kept[0].front());
  test_require(cost.budget.evict_one(cost.evict()) && cost.evictions.back()==1,
               "recompute rebuild costs after losing the ancestor");
}

void check_changing_working_set() {
  Slots slots(60);
  slots.budget.rank(serve::EvictionPolicy::saved_time_per_mib,1.0);
  for(uint32_t phase=0;phase<3;++phase) {
    slots.keep(0,snapshot({phase},20),20);
    slots.budget.restored(*slots.kept[0].back(),0);
    for(uint32_t i=0;i<5;++i) slots.keep(1,snapshot({10+5*phase+i},20),20);
    test_require(!slots.kept[0].empty() && slots.kept[0].back()->tokens.front()==phase,
                 "newly active branch survives after older hits expire");
    slots.budget.restored(*slots.kept[0].back(),0);
  }

  Slots tools(60);
  tools.budget.rank(serve::EvictionPolicy::saved_time_per_mib,1.0);
  tools.keep(0,snapshot({1,2},20),20);
  tools.budget.restored(*tools.kept[0].front(),0);
  tools.keep(1,snapshot({1,2,3},20),20);
  tools.keep(2,snapshot({9,8},20),20);
  test_require(tools.budget.evict_one(tools.evict()) && tools.evictions.back()==0,
               "one restore on the way to a longer turn does not displace the new continuation");
}

void check_saved_time() {
  Slots slots(64);
  slots.budget.rank(serve::EvictionPolicy::saved_time_per_mib,1.0);
  slots.budget.measure_eviction();
  slots.keep(0,snapshot({1,2,3,4,5},24),24);
  slots.keep(1,slots.kept[0].front(),0);
  slots.budget.restored(*slots.kept[1].front(),0.5);
  slots.keep(2,snapshot({9,8},24),24);
  slots.keep(0,snapshot({7,8},24),24);
  test_require(slots.evictions==std::vector<size_t>{2},"a reused parent survives a one-off scan");
  slots.budget.restored(*slots.kept[0].back(),0.1);
  auto reader=slots.kept[0].back();
  test_require(slots.budget.evict_one(slots.evict()) && slots.kept[1].empty() &&
               slots.kept[0].size()==1 && slots.budget.usage().realized==24,
               "evict a shared group once, preserving an external reader");
  test_require(!slots.budget.evict_one(slots.evict()),"no immediate yield while pinned");
  const auto stats=slots.budget.eviction_stats();
  test_require(stats.decisions==2 && stats.freed==48,"one physical release per alias group");
  reader.reset();
  test_require(slots.budget.evict_one(slots.evict()),"released reader allows reclamation");

  Slots path(100);
  path.budget.rank(serve::EvictionPolicy::saved_time_per_mib,1.0);
  path.keep(0,snapshot({1,2,3,4},20),20);
  path.keep(1,snapshot({1,2,3,4,5},20),20);
  path.keep(2,snapshot({8,9},20),20);
  for(const auto& kept:path.kept) path.budget.restored(*kept.front(),0.1);
  path.budget.restored(*path.kept[0].front(),0.1);
  test_require(path.budget.evict_one(path.evict()) && path.evictions.back()==1,
               "rebuild only the suffix after the nearest retained checkpoint");
  auto cold=snapshot({55},20);
  cold->retention.optional=true;
  path.keep(1,std::move(cold),20);
  path.budget.restored(*path.kept[1].front(),0);
  test_require(path.budget.evict_one(path.evict(),true) && path.kept[1].empty(),
               "growth reclamation remains restricted to optional entries");

  Slots shared(100);
  shared.budget.rank(serve::EvictionPolicy::saved_time_per_mib,1.0);
  auto row=std::make_shared<Segment>();
  row->rows=block(24,16);
  for(size_t i=0;i<2;++i) {
    auto item=snapshot({uint32_t(i)},i?24:8);
    if (!i) item->segments.push_back(row);
    shared.keep(i,std::move(item),i?24:48);
    shared.budget.restored(*shared.kept[i].front(),0);
  }
  test_require(shared.budget.evict_one(shared.evict()) && shared.evictions.back()==1,
               "externally retained rows cannot inflate reclaimable bytes");
  row.reset();
  shared.keep(1,snapshot({7},32),32);
  shared.budget.restored(*shared.kept[1].front(),0);
  test_require(shared.budget.evict_one(shared.evict()) && shared.evictions.back()==0,
               "releasing the reader changes the cost per reclaimable MiB");
}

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

// The oldest, never restored entry is an anchor: no policy takes it while another entry can go.
void check_anchor_last() {
  using enum serve::EvictionPolicy;
  for (const auto policy : {global_lru, recent_session, recurrent_rebuild, saved_time_per_mib}) {
    Slots slots(64);
    slots.budget.rank(policy, 1);
    auto anchor = snapshot({1}, 16);
    anchor->retention.anchor = true;
    slots.keep(0, std::move(anchor), 16);
    slots.keep(1, snapshot({2}, 16), 16);
    slots.keep(2, snapshot({3}, 16), 16);
    slots.budget.restored(*slots.kept[1].front(), 0);
    test_require(slots.budget.evict_one(slots.evict()) && slots.budget.evict_one(slots.evict()) &&
                 slots.evictions.size() == 2 && slots.evictions[0] != 0 && slots.evictions[1] != 0,
                 "anchors are chosen only after every other checkpoint");
    test_require(slots.budget.evict_one(slots.evict()) && slots.evictions.back() == 0,
                 "an all-anchor pool still evicts");
  }
}

// One anchor is protected in the pool: the most recently kept. An older one competes as an ordinary entry,
// even when its restores rank it above the newer anchor.
void check_newest_anchor_only() {
  using enum serve::EvictionPolicy;
  for (const auto policy : {global_lru, recent_session, recurrent_rebuild, saved_time_per_mib}) {
    Slots slots(64);
    slots.budget.rank(policy, 1);
    auto older = snapshot({1}, 16), newer = snapshot({3}, 16);
    older->retention.anchor = newer->retention.anchor = true;
    slots.keep(0, std::move(older), 16);
    slots.keep(1, snapshot({2}, 16), 16);
    slots.keep(2, std::move(newer), 16);
    slots.budget.restored(*slots.kept[0].front(), 0);
    test_require(slots.budget.evict_one(slots.evict()) && slots.budget.evict_one(slots.evict()) &&
                 std::ranges::count(slots.evictions, 2) == 0, "the newest anchor is kept longest");
    if (policy == global_lru) test_require(slots.evictions.front() == 0, "least recently used, the older anchor goes first");
  }
}

// Groups that free storage only together: the group holding an anchor goes last,
// even when it would lose fewer required checkpoints.
void check_collective_anchor_last() {
  Slots slots(256);
  slots.budget.rank(serve::EvictionPolicy::saved_time_per_mib,1);
  slots.budget.measure_eviction();
  auto held=std::make_shared<Segment>(), plain=std::make_shared<Segment>();
  held->rows=block(16,16);
  plain->rows=block(16,16);
  for (uint32_t i=0;i<2;++i) {
    auto entry=snapshot({1,i});
    entry->retention.anchor=i==0;
    entry->segments={held};
    slots.keep(0,std::move(entry),i?0:32);
  }
  for (uint32_t i=0;i<3;++i) {
    auto entry=snapshot({2,i});
    entry->segments={plain};
    slots.keep(1,std::move(entry),i?0:32);
  }
  held.reset();
  plain.reset();
  test_require(slots.budget.evict_one(slots.evict()) && slots.evictions==std::vector<size_t>{1,1,1},
               "a shared group without an anchor is released first");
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
  zero::check_collective_release();
  zero::check_alternative_rankings();
  zero::check_changing_working_set();
  zero::check_saved_time();
  zero::check_optional_only();
  zero::check_anchor_last();
  zero::check_collective_anchor_last();
  zero::check_newest_anchor_only();
  zero::check_shared_storage();
  zero::check_pending_copy();
  zero::check_global_lru();
  zero::check_replacement_and_stale();
  zero::check_limits();
}
