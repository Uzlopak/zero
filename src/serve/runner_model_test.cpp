// CPU-only: the adapter that serves a Qwen4 runner, checked against a stub runner.
#include "serve/runner_model.hpp"
#include "core/test_support.hpp"

#include <array>

namespace {
using namespace zero;
using namespace zero::serve;

struct StubRunner {
  size_t fed = 0, resets = 0;
  double temperature = -1, top_p = -1;
  uint64_t seed = 0;
  Status set_sampling(double t, double p, uint64_t s) { temperature = t; top_p = p; seed = s; return {}; }
  Status prefill(std::span<const uint32_t> tokens) { fed += tokens.size(); return {}; }
  Result<int32_t> selected() const { return int32_t(fed); }
  void reset() { fed = 0; ++resets; }
  // Accepts two drafts: the pending token and both are consumed, the token after them is returned too.
  Result<std::vector<uint32_t>> speculate(uint32_t) { fed += 3; return std::vector<uint32_t>{7, 8, 9}; }
};

void sampling_and_feeding() {
  auto stub = std::make_unique<StubRunner>();
  auto* runner = stub.get();
  RunnerModel<StubRunner> model(nullptr, std::move(stub), 3);
  SamplingParams params;
  params.temperature = 0.5;
  params.top_p = 0.9;
  params.seed = 42;
  test_ok(model.configure(params));
  test_require(runner->temperature == 0.5 && runner->top_p == 0.9 && runner->seed == 42, "runner->temperature == 0.5 && runner->top_p == 0.9 && runner->seed == 42");
  params.temperature = 0;
  test_ok(model.configure(params));
  test_require(runner->temperature == 0, "runner->temperature == 0");  // below greedy_temperature means greedy
  const uint32_t tokens[] = {1, 2, 3};
  const auto next = model.select(tokens);
  test_require(next && *next == 3, "next && *next == 3");
  test_require(model.draft_width() == 3, "model.draft_width() == 3");
}

void rewind_keeps_everything_or_nothing() {
  auto stub = std::make_unique<StubRunner>();
  auto* runner = stub.get();
  RunnerModel<StubRunner> model(nullptr, std::move(stub), 0);
  const uint32_t tokens[] = {1, 2, 3, 4};
  test_ok(model.feed(tokens, 0));
  test_ok(model.rewind(4));  // unchanged: allowed
  test_require(runner->resets == 0, "runner->resets == 0");
  test_require(!model.rewind(2), "!model.rewind(2)");  // the recurrent state cannot step back
  test_ok(model.rewind(0));
  test_require(runner->resets == 1 && runner->fed == 0, "runner->resets == 1 && runner->fed == 0");
}

// The prompt cache reaches the runner only when it has the calls; the restored count becomes the position.
struct StatefulRunner : StubRunner {
  std::string saved;
  Result<size_t> load_state(const std::string&, std::span<const uint32_t>) { return size_t(5); }
  Status save_state(const std::string& path) { saved = path; return {}; }
};

// The runner's draft counters, by position too, reach the model as one Speculation.
struct DraftingRunner : StubRunner {
  uint32_t drafted() const { return 9; }
  uint32_t accepted() const { return 6; }
  std::array<uint32_t, 7> drafted_at() const { return {5, 3, 1, 0, 0, 0, 0}; }
  std::array<uint32_t, 7> accepted_at() const { return {4, 2, 0, 0, 0, 0, 0}; }
};

// A runner that takes wide prompt pieces and is told how much of the prompt follows each.
struct WideRunner : StubRunner {
  static constexpr size_t prefill_piece = 1024;
  size_t following = 0;
  using StubRunner::prefill;
  Status prefill(std::span<const uint32_t> tokens, size_t after) { following = after; return prefill(tokens); }
};

void prompt_pieces() {
  auto stub = std::make_unique<WideRunner>();
  auto* runner = stub.get();
  RunnerModel<WideRunner> model(nullptr, std::move(stub), 0);
  test_require(model.prefill_chunk() == 1024, "the runner's widest piece");
  const uint32_t tokens[] = {1, 2, 3};
  test_ok(model.feed(tokens, 40));
  test_require(runner->following == 40 && runner->fed == 3, "what follows reaches the runner");
  test_require(bool(model.select(tokens)), "a selection");
  test_require(runner->following == 0, "nothing follows a selection");
  RunnerModel<StubRunner> plain(nullptr, std::make_unique<StubRunner>(), 0);
  test_require(plain.prefill_chunk() == 256, "a runner that names no piece");
}

void speculation_counts() {
  RunnerModel<DraftingRunner> model(nullptr, std::make_unique<DraftingRunner>(), 3);
  const auto counts = model.speculation();
  test_require(counts.proposed == 9 && counts.accepted == 6 && counts.proposed_at[1] == 3 && counts.accepted_at[0] == 4 &&
      counts.proposed_at[3] == 0, "the runner's counters");
  RunnerModel<StubRunner> plain(nullptr, std::make_unique<StubRunner>(), 0);
  test_require(plain.speculation().proposed == 0, "a runner that does not draft counts nothing");
}

void prompt_cache_passes_through() {
  RunnerModel<StubRunner> plain(nullptr, std::make_unique<StubRunner>(), 0);
  const uint32_t input[] = {1, 2, 3};
  const auto none = plain.load_state("f", input);
  test_require(none && *none == 0, "a runner without a cache restores nothing");
  test_ok(plain.save_state("f"));
  auto stateful = std::make_unique<StatefulRunner>();
  auto* runner = stateful.get();
  RunnerModel<StatefulRunner> model(nullptr, std::move(stateful), 0);
  const auto restored = model.load_state("f", input);
  test_require(restored && *restored == 5, "the runner restores");
  test_ok(model.rewind(5));  // the position follows the restored count
  test_ok(model.save_state("g"));
  test_require(runner->saved == "g", "the runner saves");
}

void drafting_counts_the_consumed_tokens() {
  auto stub = std::make_unique<StubRunner>();
  RunnerModel<StubRunner> model(nullptr, std::move(stub), 2);
  const auto drafted = model.draft(5);
  test_require(drafted && drafted->size() == 3, "drafted && drafted->size() == 3");
  test_ok(model.rewind(3));  // position follows the returned count
  test_require(!model.rewind(2), "!model.rewind(2)");
}

struct ConstraintRunner : StubRunner {
  const ByteGrammar* grammar = nullptr;
  bool active = false, fail = false;
  std::vector<bool> selections;
  Status set_grammar(const ByteGrammar* program, const Tokenizer*) { grammar = program; return {}; }
  void constraint_selection(bool on) { active = on; }
  Status prefill(std::span<const uint32_t> tokens) {
    selections.push_back(active);
    if (fail) return failure("test feed failure");
    return StubRunner::prefill(tokens);
  }
  Result<std::vector<uint32_t>> speculate(uint32_t pending) {
    selections.push_back(active); return StubRunner::speculate(pending);
  }
};
void constraint_lifecycle() {
  auto stub = std::make_unique<ConstraintRunner>(); auto* runner = stub.get();
  RunnerModel<ConstraintRunner> model(nullptr, std::move(stub), 2);
  ByteGrammar grammar;
  test_ok(model.constrain(&grammar));
  test_require(runner->grammar == &grammar, "the constraint reaches the native runner");
  const uint32_t input[] = {1,2};
  test_ok(model.feed(input,0));
  test_require(!runner->selections.back(), "prompt-only feeds do not advance the output grammar");
  test_value(model.select(input));
  test_require(runner->selections.back() && !runner->active, "the first output selection uses the grammar");
  test_value(model.draft(1));
  test_require(runner->selections.back() && !runner->active, "speculative selection uses the grammar");
  runner->fail = true;
  test_require(!model.select(input) && !runner->active, "errors restore the selection window");
  test_ok(model.constrain(nullptr));
  test_require(!runner->grammar, "the following ordinary request clears the constraint");
}
}

int main() {
  sampling_and_feeding();
  rewind_keeps_everything_or_nothing();
  prompt_pieces();
  speculation_counts();
  prompt_cache_passes_through();
  drafting_counts_the_consumed_tokens();
  constraint_lifecycle();
}
