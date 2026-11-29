#include "model_ngram.hpp"

#include <algorithm>
#include <array>
#include <initializer_list>
#include <iostream>
#include <limits>
#include <stdexcept>
#include <vector>

namespace zero {
namespace {

void check(bool ok, const char* message) {
  if (!ok) throw std::runtime_error(message);
}

void check_tokens(std::span<const uint32_t> actual, std::initializer_list<uint32_t> expected,
                  const char* message) {
  check(std::ranges::equal(actual, expected), message);
}

void test_bounds() {
  NgramDraft draft;
  check(draft.propose(6).empty(), "empty history produced a proposal");
  draft.append(7);
  check(draft.propose(6).empty(), "one token produced a proposal");
  draft.append(7);
  check(draft.propose(6).empty(), "the current suffix alone has no known continuation");
  draft.append(std::span<const uint32_t>{});
  check(draft.propose(6).empty(), "an empty append changed the proposal");

  NgramDraft bounded;
  bounded.append(std::array<uint32_t, 15>{10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 10, 20, 30, 40});
  check(bounded.propose(0).empty(), "a zero budget produced tokens");
  const auto partial = bounded.propose(2);
  check_tokens(partial, {50, 60}, "partial token budget was ignored");
  check_tokens(bounded.propose(3), {50, 60, 70}, "K=3 lost a known continuation");
  const auto capped = bounded.propose(std::numeric_limits<size_t>::max());
  check_tokens(capped, {50, 60, 70, 80, 90, 100, 110}, "a proposal exceeded the seven-token cap");
  check(partial.data() == capped.data(), "proposal views must share the history slice");

  NgramDraft one_token_match;
  one_token_match.append(std::array<uint32_t, 4>{10, 20, 30, 10});
  check(one_token_match.propose(6).empty(), "a one-token match produced a proposal");
}

void test_match_priority() {
  NgramDraft longest;
  longest.append(std::array<uint32_t, 14>{1, 2, 3, 4, 40, 9, 2, 3, 4, 50, 1, 2, 3, 4});
  check_tokens(longest.propose(1), {40}, "a newer three-token match beat a four-token match");

  NgramDraft fallback_three;
  fallback_three.append(std::array<uint32_t, 13>{1, 2, 3, 4, 40, 9, 3, 4, 50, 8, 2, 3, 4});
  check_tokens(fallback_three.propose(1), {40}, "a newer two-token match beat a three-token match");

  NgramDraft fallback_two;
  fallback_two.append(std::array<uint32_t, 11>{9, 10, 20, 33, 8, 10, 20, 44, 7, 10, 20});
  check_tokens(fallback_two.propose(2), {44, 7}, "two-token matches did not use the most recent occurrence");

  NgramDraft recent;
  recent.append(std::array<uint32_t, 15>{1, 2, 3, 4, 50, 51, 1, 2, 3, 4, 60, 1, 2, 3, 4});
  check_tokens(recent.propose(4), {60, 1, 2, 3}, "four-token matches did not use the most recent occurrence");
}

void test_overlap() {
  NgramDraft draft;
  draft.append(std::array<uint32_t, 5>{7, 8, 7, 8, 7});
  check_tokens(draft.propose(6), {8, 7}, "overlapping three-token match read beyond the history");
  draft.append(8);
  check_tokens(draft.propose(6), {7, 8}, "the pending token did not complete the four-token suffix");
  draft.append(draft.propose(6));
  check_tokens(draft.propose(6), {7, 8}, "appending a borrowed proposal changed the overlap rule");
  draft.append(draft.propose(6));
  check_tokens(draft.propose(6), {7, 8}, "appending a borrowed proposal across growth lost tokens");

  NgramDraft repeat;
  repeat.append(std::array<uint32_t, 6>{7, 7, 7, 7, 7, 7});
  check_tokens(repeat.propose(6), {7}, "an older match with more continuation beat a recent tie");
}

void test_full_token_keys() {
  constexpr uint32_t high = 0xffff0001u;
  constexpr uint32_t low = 1u;
  NgramDraft draft;
  draft.append(std::array<uint32_t, 14>{low, 0, 3, 4, 50, high, 0, 3, 4, 60, low, 0, 3, 4});
  check_tokens(draft.propose(1), {50}, "distinct 32-bit token IDs shared an index entry");

  // These two length-two keys collide under the current KeyHash.
  constexpr uint32_t a = 0x4c83ee78u, b = 0x48241032u;
  constexpr uint32_t c = 0xb583ee7bu, d = 0xf724138fu;
  NgramDraft collision;
  collision.append(std::array<uint32_t, 8>{a, b, 31, c, d, 32, a, b});
  check_tokens(collision.propose(1), {31}, "a hash collision replaced an exact match");
  collision.append(std::array<uint32_t, 3>{99, c, d});
  check_tokens(collision.propose(1), {32}, "a colliding key lost its own continuation");
}

std::span<const uint32_t> scan(std::span<const uint32_t> history, size_t max_tokens) {
  for (size_t length : {4u, 3u, 2u}) {
    if (length >= history.size()) continue;
    const auto suffix = history.last(length);
    // Starting one position before the suffix permits a known continuation.
    for (size_t start = history.size() - length; start != 0;) {
      --start;
      if (std::ranges::equal(history.subspan(start, length), suffix)) {
        const auto continuation = history.subspan(start + length);
        return continuation.first(std::min({size_t(7), max_tokens, continuation.size()}));
      }
    }
  }
  return {};
}

void test_stream() {
  constexpr std::array alphabet{0u, 1u, std::numeric_limits<uint32_t>::max()};
  std::vector<uint32_t> history;
  NgramDraft draft;
  uint32_t state = 19;
  for (size_t i = 0; i < 480; ++i) {
    state = state * 1664525u + 1013904223u;
    history.push_back(alphabet[(state >> 16) % alphabet.size()]);
    if (i % 4 == 0) {
      draft.append(history.back());
    } else if (i % 4 == 3) {
      draft.append(std::span(history).last(3));
    } else {
      continue;
    }
    for (size_t budget : {0u, 1u, 3u, 5u, 6u, 7u, 9u})
      check(std::ranges::equal(draft.propose(budget), scan(history, budget)),
            "incremental proposals differ from a backward scan");
  }
}

} // namespace

bool run_model_ngram_tests() {
  try {
    test_bounds();
    test_match_priority();
    test_overlap();
    test_full_token_keys();
    test_stream();
    return true;
  } catch (const std::exception& error) {
    std::cerr << "model n-gram test: " << error.what() << '\n';
    return false;
  }
}

} // namespace zero
