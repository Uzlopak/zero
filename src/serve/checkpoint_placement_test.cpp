#include "serve/checkpoint_placement.hpp"
#include "core/test_support.hpp"
#include <array>

namespace {
using namespace zero;
using namespace zero::serve;

void check_resume() {
  constexpr std::array<size_t, 4> recurrent{12288, 8192, 4096, 10000};
  constexpr std::array<size_t, 3> auxiliary{7000, 12288, 8192};
  auto request = ResumeCoverage{12016, 12000, 12000, recurrent, std::span(auxiliary), true};
  auto choice = test_value(latest_checkpoint(request));
  test_require(choice.matching_kv == 12000 && choice.usable == 8192 && choice.replay == 3808,
               "12,000 matching KV rows with complete restorable state at 8,192");
  request.auxiliary.reset();
  test_require(test_value(latest_checkpoint(request)).usable == 10000, "optional auxiliary state");
  request.auxiliary = std::span<const size_t>{};
  test_require(test_value(latest_checkpoint(request)).usable == 0, "required auxiliary state is missing");
  request.auxiliary = std::span(auxiliary);
  request.kv_tokens = 8191;
  test_require(test_value(latest_checkpoint(request)).usable == 0, "recurrent and auxiliary state cannot cover a KV gap");

  constexpr std::array<size_t, 1> forced{320};
  request = {336, 319, 320, forced, std::span(forced), true};
  test_require(test_value(latest_checkpoint(request)).usable == 0, "mismatch at 319 cannot restore 320");
  request.matching_tokens = 320;
  test_require(test_value(latest_checkpoint(request)).usable == 320, "append reuses checkpoint at fork 320");
  request.prompt_tokens = 320;
  choice = test_value(latest_checkpoint(request));
  test_require(choice.usable == 0 && choice.replay == 320 && !choice.fully_restored,
               "matching the whole prompt requires a proper-prefix checkpoint for final-token reevaluation");
  constexpr std::array<size_t, 2> final{320, 319};
  request.recurrent = final;
  request.auxiliary = std::span(final);
  choice = test_value(latest_checkpoint(request));
  test_require(choice.usable == 319 && choice.replay == 1 && !choice.fully_restored, "reevaluate the final token");
  request.reevaluate_final_token = false;
  choice = test_value(latest_checkpoint(request));
  test_require(choice.usable == 320 && choice.replay == 0 && choice.fully_restored, "full state is usable when no token needs reevaluation");
  test_require(!latest_checkpoint({1, 2, 2, {}, {}, false}), "matching prefix cannot exceed the prompt");
}

void check_row_zero_boundaries() {
  constexpr std::array<size_t, 4> periodic{8192, 16384, 24576, 32768};
  struct Case { size_t prefix, reused, replay; };
  for (const auto& [prefix, reused, replay] : {Case{8191, 0, 8191}, {8192, 8192, 0},
                                                {8193, 8192, 1}, {40000, 32768, 7232}}) {
    const auto choice = test_value(latest_checkpoint({prefix + 16, prefix, prefix, periodic, std::span(periodic), true}));
    test_require(choice.matching_kv == prefix && choice.usable == reused && choice.replay == replay,
                 "row 0 periodic reuse and replay");
  }
}

void check_forks_and_turns() {
  constexpr std::array<size_t, 3> seen{12000, 45000, 12000};
  constexpr std::array<SavedCheckpoint, 1> ancestor{{{8192, {}, false}}};
  const auto before_arrival = test_value(plan_checkpoint({12000, 16000, {}, false}, {}, ancestor, false));
  test_require(!before_arrival.capture.fork && before_arrival.deferred_forks.empty(), "no future sibling information");
  const auto late = test_value(plan_checkpoint({16000, 16000, {}, true}, seen, ancestor, false));
  test_require(late.capture.turn_end && !late.capture.fork && late.deferred_forks == std::vector<size_t>{12000},
               "late fork is deferred to replay from a valid ancestor");
  const auto during_replay = test_value(plan_checkpoint({12000, 12016, 8192, true}, seen, ancestor, false));
  test_require(during_replay.capture.fork && during_replay.capture.turn_end && !during_replay.capture.near_tail &&
               during_replay.deferred_forks.empty(), "capture the exact fork during replay with one checkpoint for both motives");
  constexpr std::array<SavedCheckpoint, 2> saved{{{8192, {}, false}, {12000, {true, false, false}, false}}};
  const auto sibling = test_value(plan_checkpoint({12000, 12016, 10000, false}, seen, saved, false));
  test_require(sibling.capture == CaptureReasons{} && sibling.deferred_forks.empty(),
               "subsequent sibling deduplicates the fork checkpoint");
}

void check_near_tail() {
  const auto early = test_value(plan_checkpoint({150, 200, 125, false}, {}, {}, false));
  test_require(!early.capture.near_tail, "actual chunk length controls eligibility");
  const auto split = test_value(plan_checkpoint({180, 200, {}, false}, {}, {}, false));
  test_require(!split.capture.near_tail, "no synthetic prefill split");
  const auto tail = test_value(plan_checkpoint({180, 200, 160, false}, {}, {}, false));
  test_require(tail.capture.near_tail, "completed boundary within one actual chunk of the prompt end");
  test_require(!test_value(plan_checkpoint({200, 200, 180, false}, {}, {}, false)).capture.near_tail,
               "the prompt end itself is not a near-tail checkpoint");
  constexpr std::array<SavedCheckpoint, 4> saved{{
      {180, {false, false, true}, false}, {181, {false, false, true}, true},
      {160, {true, false, true}, false}, {187, {false, true, true}, false}}};
  const auto later = test_value(plan_checkpoint({190, 200, 178, false}, {}, saved, false));
  test_require(!later.capture.near_tail, "keep at most one optional tail for this prompt");
  constexpr std::array<size_t, 1> fork{190};
  const auto pressure = test_value(plan_checkpoint({190, 200, 176, true}, fork, saved, true));
  test_require(pressure.capture.fork && pressure.capture.turn_end && !pressure.capture.near_tail &&
               pressure.discard_optional == std::vector<size_t>{180},
               "under pressure discard optional-only state first and preserve pinned state and useful checkpoints");
  test_require(!test_value(plan_checkpoint({190, 200, 180, false}, {}, {}, true)).capture.near_tail,
               "pressure suppresses new optional state");
  constexpr std::array<size_t, 1> known_tail_fork{180};
  const auto promoted = test_value(plan_checkpoint({180, 200, 160, true}, known_tail_fork, saved, true));
  test_require(promoted.capture == CaptureReasons{} && promoted.add_to_saved.fork && promoted.add_to_saved.turn_end &&
               promoted.discard_optional.empty(), "promotion preserves an existing tail when its value is observed");
  test_require(!plan_checkpoint({190, 200, 190, false}, {}, {}, false), "zero-length chunk cannot request capture");
  test_require(!plan_checkpoint({210, 200, 190, false}, {}, {}, false), "prefill chunk cannot end beyond the prompt");
}
}

int main() {
  check_resume();
  check_row_zero_boundaries();
  check_forks_and_turns();
  check_near_tail();
}
