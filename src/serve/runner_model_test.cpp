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
  PenaltyParams penalties;
  Status set_sampling(double t, double p, uint64_t s, PenaltyParams values) {
    temperature = t; top_p = p; seed = s; penalties = values; return {};
  }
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
  params.penalties = {1.25f, -1, 0.75f, -0.5f};
  test_ok(model.configure(params));
  test_require(runner->penalties.repeat_penalty == 1.25f, "sampling configuration includes penalties");
  test_require(runner->temperature == 0.5 && runner->top_p == 0.9 && runner->seed == 42, "runner->temperature == 0.5 && runner->top_p == 0.9 && runner->seed == 42");
  params.temperature = 0;
  test_ok(model.configure(params));
  test_require(runner->temperature == 0, "runner->temperature == 0");  // below greedy_temperature means greedy
  const uint32_t tokens[] = {1, 2, 3};
  runner->penalties = {};
  const auto next = model.select(tokens);
  test_require(runner->penalties.repeat_last_n == -1 && runner->penalties.repeat_penalty == 1.25f &&
      runner->penalties.presence_penalty == 0.75f && runner->penalties.frequency_penalty == -0.5f,
      "first greedy selection restores all penalties");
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
  std::optional<float> mtp_threshold() const { return 0.3125f; }
  uint32_t drafted() const { return 9; }
  uint32_t accepted() const { return 6; }
  std::array<uint32_t, 7> drafted_at() const { return {5, 3, 1, 0, 0, 0, 0}; }
  std::array<uint32_t, 7> accepted_at() const { return {4, 2, 0, 0, 0, 0, 0}; }
};

// A runner that takes wide prompt pieces and is told how much of the prompt follows each.
struct WideRunner : StubRunner {
  static constexpr size_t prefill_piece = 1024;
  size_t following = 0;
  bool skipped = false;
  Status prefill_only(std::span<const uint32_t> tokens, size_t after) {
    skipped = true;
    following = after;
    return StubRunner::prefill(tokens);
  }
  using StubRunner::prefill;
  Status prefill(std::span<const uint32_t> tokens, size_t after) { following = after; return prefill(tokens); }
};

// A runner that reads two pieces faster together, but only when both are there.
struct PairingRunner : WideRunner {
  size_t prompt_piece(size_t count) const { return count >= 2048 ? 2048 : std::min(count, prefill_piece); }
};

struct PhaseRunner : StubRunner {
  size_t decoded=0;
  Status forward(uint32_t) { ++fed; ++decoded; return {}; }
};
void prompt_tail() {
  auto stub=std::make_unique<PhaseRunner>();
  auto* runner=stub.get();
  RunnerModel<PhaseRunner> model(nullptr,std::move(stub),0);
  const uint32_t token=123;
  for (int i=0;i<2;++i) {
    test_ok(model.configure({}));
    test_value(model.select({&token,1}));
    test_value(model.select({&token,1}));
  }
  test_require(runner->decoded==2 && runner->fed==4,"one prompt tail and one decode per request");
}

void prompt_pieces() {
  auto stub = std::make_unique<WideRunner>();
  auto* runner = stub.get();
  RunnerModel<WideRunner> model(nullptr, std::move(stub), 0);
  test_require(model.prefill_chunk() == 1024, "the runner's widest piece");
  const uint32_t tokens[] = {1, 2, 3};
  test_ok(model.feed(tokens, 40));
  test_require(runner->following == 40 && runner->fed == 3, "what follows reaches the runner");
  test_require(runner->skipped, "intermediate prompt pieces skip the output head");
  runner->skipped = false;
  test_require(bool(model.select(tokens)), "a selection");
  test_require(!runner->skipped, "selection runs the output head");
  test_require(runner->following == 0, "nothing follows a selection");
  RunnerModel<StubRunner> plain(nullptr, std::make_unique<StubRunner>(), 0);
  test_require(plain.prefill_chunk() == 256, "a runner that names no piece");
  test_require(plain.prefill_piece(1000) == 256 && plain.prefill_piece(7) == 7, "the default piece");
  test_require(model.prefill_piece(5000) == 1024, "a runner that pairs nothing");
  RunnerModel<PairingRunner> pairing(nullptr, std::make_unique<PairingRunner>(), 0);
  test_require(pairing.prefill_piece(5000) == 2048 && pairing.prefill_piece(2047) == 1024 &&
      pairing.prefill_piece(1000) == 1000, "two pieces only when both are there");
}

void speculation_counts() {
  RunnerModel<DraftingRunner> model(nullptr, std::make_unique<DraftingRunner>(), 3);
  const auto counts = model.speculation();
  test_require(counts.proposed == 9 && counts.accepted == 6 && counts.proposed_at[1] == 3 && counts.accepted_at[0] == 4 &&
      counts.proposed_at[3] == 0 && counts.mtp_threshold == 0.3125f, "the runner's counters and adaptive gate");
  RunnerModel<StubRunner> plain(nullptr, std::make_unique<StubRunner>(), 0);
  test_require(plain.speculation().proposed == 0 && !plain.speculation().mtp_threshold,
               "a runner without an MTP gate reports no threshold");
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

// Native prefill selects even when its sampled token is discarded by feed().
struct SamplingRunner : ConstraintRunner {
  size_t configurations = 0;
  uint32_t draws = 0;
  int32_t last = -1;
  bool sampling_error = false, selection_error = false, draft_error = false;
  Status set_sampling(double t, double p, uint64_t s, PenaltyParams values) {
    ++configurations;
    if (sampling_error) return failure("sampling configuration failed", ErrorCode::validation, 71);
    draws = 0; return StubRunner::set_sampling(t,p,s,values);
  }
  int32_t sample() { return temperature == 0 ? 7 : int32_t((seed % 1000) * 100 + draws++); }
  Status prefill(std::span<const uint32_t> tokens) {
    ZERO_CHECK(ConstraintRunner::prefill(tokens));last = sample();return {};
  }
  Result<int32_t> selected() const {
    if (selection_error) return failure("selected token unavailable", ErrorCode::internal);
    return last;
  }
  Result<std::vector<uint32_t>> speculate(uint32_t) {
    selections.push_back(active);
    if (draft_error) return failure("draft selection failed", ErrorCode::internal);
    fed += 3;
    return std::vector<uint32_t>{uint32_t(sample()),uint32_t(sample()),uint32_t(sample())};
  }
};
void sampling_ignores_discarded_prompt_selections() {
  const uint32_t input[] = {1};
  for (size_t feeds : {size_t(0),size_t(1),size_t(2),size_t(7)}) for (bool draft_first : {false,true}) {
    auto stub = std::make_unique<SamplingRunner>();auto* runner = stub.get();
    RunnerModel<SamplingRunner> model(nullptr,std::move(stub),2);
    SamplingParams params;params.temperature=0.7;params.top_p=0.9;params.seed=42;
    test_ok(model.configure(params));
    for(size_t i=0;i<feeds;++i)test_ok(model.feed(input,1));
    uint32_t expected=4200;
    if(draft_first)for(const auto token:test_value(model.draft(1)))
      test_require(token==expected++,"first draft must ignore discarded prompt draws");
    else test_require(test_value(model.select(input))==int32_t(expected++),
        "cold/warm first output must ignore discarded prompt draws");
    const auto configurations=runner->configurations;
    test_require(test_value(model.select(input))==int32_t(expected++),"continued selection must not reseed");
    for(const auto token:test_value(model.draft(1)))test_require(token==expected++,"draft continues the output random stream");
    test_require(runner->configurations==configurations&&!runner->active,"continued output does not reconfigure sampling or leak scope");
    test_ok(model.configure(params));test_ok(model.feed(input,1));
    test_require(test_value(model.select(input))==4200,"a new request resets output draws");
    params.seed=0;test_ok(model.configure(params));test_ok(model.feed(input,1));
    const auto zero=test_value(model.draft(1));
    test_require(zero==std::vector<uint32_t>{0,1,2}&&test_value(model.select(input))==3,
        "explicit seed zero resets once and then advances normally");
  }
  for(const double temperature:{0.0,greedy_temperature/2,greedy_temperature}) {
    auto stub=std::make_unique<SamplingRunner>();auto* runner=stub.get();
    RunnerModel<SamplingRunner> model(nullptr,std::move(stub),2);
    SamplingParams params;params.temperature=temperature;params.seed=0;
    test_ok(model.configure(params));test_ok(model.feed(input,1));
    const auto token=test_value(model.select(input));
    test_require(runner->temperature==(temperature<greedy_temperature?0:temperature)&&
        token==(temperature<greedy_temperature?7:0),"greedy threshold normalization survives the delayed sampling reset");
  }
}
void sampling_error_cleanup() {
  const uint32_t input[]={1};
  auto stub=std::make_unique<SamplingRunner>();auto* runner=stub.get();
  RunnerModel<SamplingRunner> model(nullptr,std::move(stub),2);
  SamplingParams params;params.temperature=0.7;params.seed=42;
  test_ok(model.configure(params));
  runner->sampling_error=true;auto invalid=params;invalid.seed=43;invalid.temperature=1.1;
  const auto configured=model.configure(invalid);
  test_require(!configured&&configured.error().code==ErrorCode::validation&&configured.error().native_code==71,
      "initial configuration failures preserve the native error");
  const auto first=model.select(input);
  test_require(!first&&first.error().native_code==71&&!runner->active&&runner->fed==0,
      "delayed configuration failure does not consume prompt/output and clears the selection scope");
  runner->sampling_error=false;test_ok(model.feed(input,1));
  test_require(test_value(model.select(input))==4200&&runner->seed==42&&runner->temperature==0.7,
      "failed configuration never replaces the last successful request parameters");
  for(unsigned failure=0;failure<3;++failure) {
    test_ok(model.configure(params));
    runner->fail=failure==0;runner->selection_error=failure==1;runner->draft_error=failure==2;
    if(failure==2)test_require(!model.draft(1),"first draft failure propagates");
    else test_require(!model.select(input),"first feed/selected-token failure propagates");
    test_require(!runner->active,"first-output failure clears the selection scope");
    runner->fail=false;runner->selection_error=false;runner->draft_error=false;
    test_ok(model.rewind(0));test_ok(model.configure(params));test_ok(model.feed(input,1));
    test_require(test_value(model.select(input))==4200,"the next configured request recovers with its own first draw");
  }
}
}

namespace {
struct LimitedRunner:StubRunner {
  std::vector<uint32_t> caps;
  using StubRunner::speculate;
  Result<std::vector<uint32_t>> speculate(uint32_t,uint32_t cap) {
    caps.push_back(cap);fed+=cap+1;return std::vector<uint32_t>(cap+1,7);
  }
};
struct JointRunner:ConstraintRunner {
  struct BatchStep {JointRunner* sequence;uint32_t pending,maximum;bool prompt=false;};
  const void* sequence_group() const {static const int group=0;return &group;}
  static Result<DecodeBatch> speculate_batch(std::span<const BatchStep> steps) {
    std::vector<std::vector<uint32_t>> out;
    for(const auto& step:steps) {
      test_require(step.prompt==(step.pending==1),"joint prompt tails are attributed separately");
      test_require(step.sequence->active,"every batched peer must enable output constraints");
      if(step.sequence->fail)return failure("joint runner failed",ErrorCode::validation);
      step.sequence->fed+=step.maximum+1;out.emplace_back(step.maximum+1,step.pending+100);
    }
    return DecodeBatch{std::move(out),true};
  }
};
void joint_selection_scope() {
  auto a=std::make_unique<JointRunner>(),b=std::make_unique<JointRunner>();auto* ra=a.get();auto* rb=b.get();
  RunnerModel<JointRunner> left(nullptr,std::move(a),7),right(nullptr,std::move(b),3);
  for(bool failed:{false,true}) {
    SamplingParams params;params.temperature=.7;params.seed=42;test_ok(left.configure(params));
    params.seed=43;params.penalties.repeat_penalty=1.5f;test_ok(right.configure(params));rb->fail=failed;
    const ModelStep steps[]{{&left,1,6,false},{&right,2,6,true}};
    const auto known=left.batch(steps);
    if(failed)test_require(!known,"joint errors propagate");
    else {
      test_require(known&&known->shared&&known->tokens[0]==std::vector<uint32_t>{101}&&known->tokens[1]==std::vector<uint32_t>(4,102),"plain rows get no drafts and each peer keeps its ceiling");
      test_ok(left.rewind(1));test_ok(right.rewind(4));
    }
    test_require(!ra->active&&!rb->active,"joint success and failure clear every constraint scope");
    test_require(ra->seed==42&&rb->seed==43,"sampling configuration remains private to each peer");
    test_require(!ra->penalties.enabled()&&rb->penalties.repeat_penalty==1.5f,"joint selection keeps penalties per peer");
  }
}
void limited_drafts() {
  auto stub=std::make_unique<LimitedRunner>();auto* runner=stub.get();
  RunnerModel<LimitedRunner> model(nullptr,std::move(stub),7);
  test_value(model.draft(1));
  test_require(runner->caps.empty(),"ordinary drafting must preserve the runner's default stacking policy");
  for(uint32_t cap:{7u,3u,0u,2u,99u}) {
    auto known=test_value(model.draft(1,cap));
    test_require(known.size()==std::min(cap,7u)+1&&runner->caps.back()==std::min(cap,7u),
        "pass the per-call maximum without raising the configured ceiling");
  }
  test_require(model.draft_width()==7,"a transient budget must not change the configured width");
}
}
int main() {
  joint_selection_scope();
  limited_drafts();
  sampling_and_feeding();
  rewind_keeps_everything_or_nothing();
  prompt_pieces();
  prompt_tail();
  speculation_counts();
  prompt_cache_passes_through();
  drafting_counts_the_consumed_tokens();
  constraint_lifecycle();
  sampling_ignores_discarded_prompt_selections();
  sampling_error_cleanup();
}
