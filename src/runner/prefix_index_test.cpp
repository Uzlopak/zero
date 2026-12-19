#include "runner/prefix_index.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>

namespace {
using namespace zero;
using Entry = std::shared_ptr<const Checkpoint>;

Entry snapshot(std::vector<uint32_t> tokens, uint32_t from = 0, bool materialized = true) {
  auto entry = std::make_shared<Checkpoint>();
  entry->tokens = std::move(tokens);
  auto segment = std::make_shared<Segment>();
  segment->from = from;
  segment->to = static_cast<uint32_t>(entry->tokens.size());
  if (materialized) segment->rows.push_back(test_value(HostBytes::create(1)));
  entry->segments.push_back(std::move(segment));
  return entry;
}

Entry linear(std::span<const std::weak_ptr<const Checkpoint>> entries, std::span<const uint32_t> query,
             size_t usable_limit) {
  Entry best;
  for (const auto& member : entries) {
    auto entry = member.lock();
    if (!entry || entry->tokens.size() >= query.size() || entry->tokens.size() > usable_limit ||
        (best && entry->tokens.size() <= best->tokens.size()))
      continue;
    if (std::equal(entry->tokens.begin(), entry->tokens.end(), query.begin())) best = std::move(entry);
  }
  return best;
}

void exact_boundaries() {
  CheckpointPrefixIndex index;
  const auto long_path = snapshot({9, 0, 7, UINT32_MAX});
  const auto shorter = snapshot({9, 0});
  const auto divergent = snapshot({9, 0, 7, 42});
  test_ok(index.add(long_path));
  test_ok(index.add(shorter));
  test_ok(index.add(divergent));
  test_require(index.find(std::array{9u, 0u, 7u, UINT32_MAX, 5u}) == long_path, "ordered tokens identify the whole span");
  test_require(index.find(std::array{9u, 0u, 7u, UINT32_MAX}) == shorter, "an exact prompt leaves its last token to evaluate");
  test_require(index.find(std::array{9u, 0u, 7u, UINT32_MAX, 5u}, 3) == shorter, "find the longest usable boundary within the limit");
  test_require(index.find(std::array{9u, 0u, 7u, 42u, 5u}) == divergent, "split edges distinguish the final token");
  test_require(index.find(std::array{9u, 0u, 7u, 43u, 5u}) == shorter, "a last-token mismatch returns only the earlier boundary");
  test_require(!index.find(std::array{8u, 0u, 7u, UINT32_MAX, 5u}), "a first-token mismatch must miss");
  test_require(!index.find(std::array{9u, 0u}), "no boundary fits a shorter query");
  test_require(!index.find(std::array{9u, 0u, 7u}, 0) && !index.find({}), "zero limit and empty query miss");
  test_require(!index.add(snapshot({1, 2, 3}, 1)), "compacted token history lacks a complete prefix");
  test_require(!index.add(snapshot({1, 2, 3}, 0, false)), "pending device state is not a complete shared snapshot");
  test_require(!index.add(snapshot({})) && !index.add({}), "empty checkpoints are ineligible");
}

void expired_and_removed() {
  CheckpointPrefixIndex index;
  auto prefix = snapshot({1, 2});
  auto first = snapshot({1, 2, 3});
  const auto duplicate = snapshot({1, 2, 3});
  const auto other_child = snapshot({1, 2, 7, 1, 2});
  const std::array first_query{1u, 2u, 3u, 4u};
  const std::array other_query{1u, 2u, 7u, 1u, 2u, 4u};
  test_ok(index.add(prefix));
  test_ok(index.add(first));
  test_ok(index.add(first));
  test_ok(index.add(duplicate));
  test_ok(index.add(other_child));
  test_require(index.find(first_query) == first, "first registered identical live snapshot wins a tie");
  index.erase(first);
  test_require(index.find(first_query) == duplicate, "erasing one snapshot leaves an identical snapshot indexed");
  const std::weak_ptr<const Checkpoint> weak_prefix = prefix;
  prefix.reset();
  test_require(weak_prefix.expired(), "the index only holds weak membership");
  test_require(index.find(other_query) == other_child, "a live child supplies the span when its parent expires");
  index.prune();
  test_require(index.find(first_query) == duplicate && index.find(other_query) == other_child,
               "pruning an expired boundary preserves both child branches");
  index.erase(duplicate);
  test_require(!index.find(first_query) && index.find(other_query) == other_child,
               "pruning a sibling leaves the surviving compressed path searchable");
  index.erase(other_child);
  index.prune();
  test_ok(index.add(first));
  test_require(index.find(first_query) == first, "an index can be reused after all paths disappear");
}

void long_shared_history() {
  CheckpointPrefixIndex index;
  std::vector<uint32_t> common(30'000);
  for (size_t i = 0; i < common.size(); ++i) common[i] = static_cast<uint32_t>(3 * i + 1);
  std::array<Entry, 5> owners{snapshot(common)};
  std::array<std::weak_ptr<const Checkpoint>, 5> oracle{owners[0]};
  test_ok(index.add(owners[0]));
  for (uint32_t branch = 1; branch < owners.size(); ++branch) {
    auto tail = common;
    tail.insert(tail.end(), {branch, 0u, UINT32_MAX});
    owners[branch] = snapshot(std::move(tail));
    oracle[branch] = owners[branch];
    test_ok(index.add(owners[branch]));
  }
  const auto compare = [&] {
    for (uint32_t branch = 0; branch < 6; ++branch) {
      auto query = common;
      query.insert(query.end(), {branch, 0u, UINT32_MAX, 0u});
      for (const size_t limit : {29'999u, 30'000u, 30'002u, 30'003u, 30'004u}) {
        test_require(index.find(query, limit) == linear(oracle, query, limit), "compressed lookup matches a linear scan");
        test_require(index.find(std::span(query).first(30'003), limit) ==
                      linear(oracle, std::span(query).first(30'003), limit), "proper-prefix lookup matches a linear scan");
      }
      query[29'999] ^= 1;
      test_require(index.find(query) == linear(oracle, query, query.size()), "exact comparison covers the last token of a long span");
    }
  };
  compare();
  owners[0].reset();
  owners[2].reset();
  compare();
  index.prune();
  compare();
}
}

int main() {
  exact_boundaries();
  expired_and_removed();
  long_shared_history();
}
