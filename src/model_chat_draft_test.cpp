#include "model_chat_draft.hpp"
#include "model_runner.hpp"
#include "model_runner_test_fixture.hpp"
#include "test_support.hpp"

#include <algorithm>
#include <vector>

namespace zero {
namespace {
using namespace model_runner_test;
using Speculation = ModelRunner::Speculation;
constexpr uint32_t kContext = 96, kWindow = kContext;
// Repeated phrases give the n-gram drafter something to propose.
const std::vector<uint32_t> kPrompt{7, 13, 4, 19, 7, 13, 4, 19, 7, 13};

ModelRunner create(const GgufFile& file, Speculation mode, std::optional<ModelSampling> sampling = {}) {
  return test_value(ModelRunner::create(file, kContext, mode, INKLING_SMALL_VERIFY_BATCH,
      ModelRunner::DraftRouting::top_two, unpadded_vocab, false, sampling));
}

struct Transcript {
  std::vector<int32_t> emitted;
  std::vector<uint32_t> positions, observed;
  size_t forgotten = 0;
  double accepted = 0;
};

// Three turns and a reset; `drafting` adds the production n-gram controls.
Transcript converse(ModelRunner& runner, bool drafting) {
  Transcript out;
  ChatControls controls{26, 27, [](int32_t id) { return id == 27; },
      [&runner](std::span<const float>) -> Result<int32_t> {
        return runner.greedy_tokens(unpadded_vocab).back();
      }, {}, {}, {}};
  ChatDrafting draft(runner, unpadded_vocab, ChatDrafting::Source::ngram, 3);
  if (drafting) controls = draft.attach(std::move(controls));
  const auto observe = controls.observe;
  controls.observe = [&out, observe](uint32_t token) {
    out.observed.push_back(token);
    if (observe) observe(token);
  };
  const auto forget = controls.forget;
  controls.forget = [&out, forget] {
    ++out.forgotten;
    if (forget) forget();
  };
  ChatTurns turns(runner, kWindow, std::move(controls));
  for (const uint32_t budget : {20u, 12u, 40u}) {
    draft.start_reply();
    const auto stats = test_value(turns.run(kPrompt, budget, [&](int32_t id) -> Status {
      out.emitted.push_back(id);
      return {};
    }));
    out.positions.push_back(runner.position());
    // The observer sees exactly the tokens the caches consumed.
    test_require(out.observed.size() == runner.position(), "observed history differs from the cursor");
    out.accepted += draft.accepted_per_round().value_or(0);
    if (stats.finish == ChatFinish::context) break;
  }
  test_ok(turns.reset());
  const auto again = test_value(turns.run(kPrompt, 8, [&](int32_t id) -> Status {
    out.emitted.push_back(id);
    return {};
  }));
  out.positions.push_back(uint32_t(again.generated));
  return out;
}

void check_greedy(const GgufFile& file) {
  auto serial = create(file, Speculation::disabled);
  const auto expected = converse(serial, false);
  auto runner = create(file, Speculation::ngram);
  const auto actual = converse(runner, true);
  test_require(actual.emitted == expected.emitted && actual.positions == expected.positions &&
               actual.forgotten == 1 && expected.forgotten == 1, "n-gram chat diverged from serial chat");
  test_require(actual.accepted > 0, "no n-gram proposal was ever accepted");
}

void check_sampled(const GgufFile& file) {
  const ModelSampling sampling{1.3, 0.9, 5};
  auto first = create(file, Speculation::ngram, sampling);
  auto second = create(file, Speculation::ngram, sampling);
  const auto a = converse(first, true), b = converse(second, true);
  test_require(a.emitted == b.emitted && a.positions == b.positions, "sampled n-gram chat is not reproducible");
  test_require(std::ranges::all_of(a.emitted, [](int32_t t) { return t >= 0 && uint32_t(t) < unpadded_vocab; }),
               "sampled token outside the vocabulary");
}
}

bool run_model_chat_draft_tests() {
  const auto file = open_fixture(kContext);
  check_greedy(file);
  check_sampled(file);
  std::cout << "PASS model_chat_draft n-gram chat matches serial decoding\n";
  return true;
}
}
