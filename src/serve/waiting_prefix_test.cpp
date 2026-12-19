#include "serve/waiting_prefix.hpp"
#include "core/test_support.hpp"
#include <array>
#include <vector>

namespace {
using namespace zero;
using namespace zero::serve;

constexpr WaitingPrefixScope scope{.model_state = 7, .name_space = "agents"};

void ordered_match_and_limits() {
  const std::array first{UINT32_MAX, 0u, 42u, 11u};
  const std::array swapped{UINT32_MAX, 42u, 0u, 11u};
  const std::array changed_tail{UINT32_MAX, 0u, 42u, 12u};
  std::array requests{
      WaitingPrefixPrompt{"swapped", swapped, scope},
      WaitingPrefixPrompt{"producer", first, scope},
      WaitingPrefixPrompt{"follower", changed_tail, scope},
  };
  const auto match = test_value(waiting_prefix_producer(requests, "follower", 3));
  test_require(match && match->producer_index == 1 && match->common_tokens == 3 && match->usable_tokens == 3,
               "ordered tokens agree through the last matching position");
  test_require(!test_value(waiting_prefix_producer(requests, "follower", 4)), "short common prefixes are skipped");
  requests[1].usable_limit = 2;
  test_require(!test_value(waiting_prefix_producer(requests, "follower", 3)), "producer boundary can make a match unusable");
  requests[1].usable_limit = 4;
  requests[2].usable_limit = 2;
  const auto limited = test_value(waiting_prefix_producer(requests, "follower", 2));
  test_require(limited && limited->common_tokens == 3 && limited->usable_tokens == 2,
               "exact common prefix is retained alongside the usable bound");

  requests[2].tokens = first;
  requests[2].usable_limit = 4;
  const auto identical = test_value(waiting_prefix_producer(requests, "follower", 3));
  test_require(identical && identical->common_tokens == 4 && identical->usable_tokens == 3,
               "the follower reevaluates its final prompt token even on an exact match");
  requests[1].tokens = std::span(first).first(3);
  const auto shorter_producer = test_value(waiting_prefix_producer(requests, "follower", 3));
  test_require(shorter_producer && shorter_producer->usable_tokens == 3,
               "a producer can publish its completed prompt to a longer follower");
}

void scopes_and_order() {
  const std::array tokens{5u, 4u, 3u, 2u, 1u};
  const std::array early{5u, 4u, 0u, 2u, 1u};
  const std::array mismatch{8u, 4u, 3u, 2u, 1u};
  std::array requests{
      WaitingPrefixPrompt{"namespace", tokens, {scope.model_state, "other"}},
      WaitingPrefixPrompt{"model", tokens, {9, scope.name_space}},
      WaitingPrefixPrompt{"mismatch", mismatch, scope},
      WaitingPrefixPrompt{"early", early, scope},
      WaitingPrefixPrompt{"later", tokens, scope},
      WaitingPrefixPrompt{"follower", tokens, scope},
  };
  const auto match = test_value(waiting_prefix_producer(requests, "follower", 2));
  test_require(match && match->producer_index == 3 && match->common_tokens == 2,
               "earliest compatible producer wins over a later, longer match");
  test_require(!test_value(waiting_prefix_producer(requests, "early", 2)), "a later request cannot produce for FIFO predecessors");
  requests[3].eligible = false;
  const auto rescore = test_value(waiting_prefix_producer(requests, "follower", 2));
  test_require(rescore && rescore->producer_index == 4, "ineligible producers are bypassed on a fresh view");
  requests[5].eligible = false;
  test_require(!test_value(waiting_prefix_producer(requests, "follower", 2)), "an ineligible follower proceeds independently");
}

void shared_long_history() {
  std::array<std::vector<uint32_t>, 5> tokens;
  for (size_t i = 0; i < 30'000; ++i) tokens[0].push_back(static_cast<uint32_t>(i + 1));
  for (size_t i = 1; i < 4; ++i) tokens[i] = tokens[0];
  for (size_t i = 0; i < 4; ++i) tokens[i].push_back(static_cast<uint32_t>(i));
  tokens[4] = {UINT32_MAX, 2, 3, 4};
  const std::array requests{
      WaitingPrefixPrompt{"first", tokens[0], scope},
      WaitingPrefixPrompt{"second", tokens[1], scope},
      WaitingPrefixPrompt{"third", tokens[2], scope},
      WaitingPrefixPrompt{"fourth", tokens[3], scope},
      WaitingPrefixPrompt{"unrelated", tokens[4], scope},
  };
  test_require(!test_value(waiting_prefix_producer(std::span(requests).first(1), "first", 10)),
               "a lone arrival proceeds without a producer");
  for (size_t i = 1; i < 4; ++i) {
    const auto match = test_value(waiting_prefix_producer(requests, requests[i].request_id, 1024));
    test_require(match && match->producer_index == 0 && match->common_tokens == 30'000 && match->usable_tokens == 30'000,
                 "three followers can reuse the first producer's 30,000 evaluations");
  }
  test_require(!test_value(waiting_prefix_producer(requests, "unrelated", 2)), "an unrelated arrival has no dependency");
  const auto after_cancel = std::span(requests).subspan(1);
  const auto match = test_value(waiting_prefix_producer(after_cancel, "fourth", 1024));
  test_require(match && after_cancel[match->producer_index].request_id == "second",
               "removing a cancelled producer makes the next eligible request the producer");
  test_require(!test_value(waiting_prefix_producer(after_cancel, "first", 1024)),
               "a cancelled follower is absent from the fresh view");
}

void invalid_arguments() {
  constexpr std::array tokens{1u, 2u};
  const std::array ambiguous{WaitingPrefixPrompt{"same", tokens, scope}, WaitingPrefixPrompt{"same", tokens, scope}};
  test_require(!waiting_prefix_producer(ambiguous, "same", 1), "duplicate follower IDs make the view ambiguous");
  test_require(!waiting_prefix_producer(ambiguous, "", 1), "an empty request ID is invalid");
  test_require(!waiting_prefix_producer(ambiguous, "same", 0), "the useful prefix threshold must be positive");
}
}

int main() {
  ordered_match_and_limits();
  scopes_and_order();
  shared_long_history();
  invalid_arguments();
}
