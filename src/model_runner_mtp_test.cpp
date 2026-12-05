#include "model_chat.hpp"
#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_runner_test_fixture.hpp"
#include "model_sampling.hpp"
#include "model_speculative.hpp"
#include "model_weights.hpp"
#include "mtp_test_fixture.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdlib>
#include <map>

namespace zero {
namespace {
using namespace model_runner_test;
using Speculation = ModelRunner::Speculation;
constexpr uint32_t kContext = 96;
const std::vector<uint32_t> kPrompt{7, 13, 4, 19, 2};

ModelRunner create(const GgufFile& file, const MtpModel* speculator,
                   std::optional<ModelSampling> sampling = {}) {
  return test_value(ModelRunner::create(file, kContext,
      speculator ? Speculation::mtp : Speculation::disabled, INKLING_PREFILL_BATCH,
      ModelRunner::DraftRouting::top_two, unpadded_vocab, false, sampling, speculator));
}

uint32_t last_selected(const ModelRunner& runner) {
  const auto rows = runner.greedy_tokens(unpadded_vocab);
  test_require(!rows.empty() && rows.back() >= 0, "no selected token");
  return uint32_t(rows.back());
}

// The prompt followed by greedy continuation tokens, decoded one at a time.
std::vector<uint32_t> greedy_history(const GgufFile& file, size_t generated) {
  auto runner = create(file, nullptr);
  auto history = kPrompt;
  test_value(runner.prefill(history));
  history.push_back(last_selected(runner));
  while (history.size() < kPrompt.size() + generated) {
    test_value(runner.forward(history.back()));
    history.push_back(last_selected(runner));
  }
  return history;
}

// The draft behind history[position] after exactly history[0..position) entered
// a fresh cache one token at a time.
std::pair<std::vector<int32_t>, std::vector<float>> fresh_draft(ModelRunner& runner,
    const std::vector<uint32_t>& history, size_t position) {
  while (runner.position() < position)
    test_value(runner.prefill(std::span(history).subspan(runner.position(), 1), false));
  const auto drafted = test_value(runner.mtp_draft(history[position]));
  const auto hidden = runner.mtp_hidden();
  return {{drafted.begin(), drafted.end()}, {hidden.begin(), hidden.end()}};
}

// Rounds that accept a chosen number of proposals, through rejected rows and
// rewinds, must keep the greedy sequence and leave the draft context equal to
// one that only ever saw the committed tokens.
void check_lossless_rounds(const GgufFile& file, const MtpModel& speculator) {
  const auto history = greedy_history(file, 80);
  auto runner = create(file, &speculator);
  auto serial = create(file, &speculator);
  test_require(!runner.mtp_draft(1), "draft before any context");
  test_value(runner.prefill(kPrompt));
  size_t position = kPrompt.size(), rounds = 0, accepted_total = 0;
  const std::vector<size_t> wanted{0, 7, 3, 1, 7, 5, 0, 2, 6, 4, 7, 7};
  while (position + 8 < history.size() && rounds < wanted.size()) {
    const auto pending = history[position];
    const auto drafted = test_value(runner.mtp_draft(pending));
    test_require(drafted.size() == 7 && std::ranges::all_of(drafted,
                 [](int32_t t) { return t >= 0 && uint32_t(t) < unpadded_vocab; }), "draft tokens");
    const std::vector<int32_t> tokens(drafted.begin(), drafted.end());
    const std::vector<float> hidden(runner.mtp_hidden().begin(), runner.mtp_hidden().end());
    const auto [expected_tokens, expected_hidden] = fresh_draft(serial, history, position);
    float worst = 0, peak = 0;
    for (size_t i = 0; i < hidden.size(); ++i) {
      worst = std::max(worst, std::abs(hidden[i] - expected_hidden[i]));
      peak = std::max(peak, std::abs(expected_hidden[i]));
    }
    test_require(worst < 1e-3f * std::max(1.0f, peak), "draft context diverged at position " +
                 std::to_string(position) + " error=" + std::to_string(worst));
    test_require(tokens == expected_tokens, "draft tokens depend on rejected rows");
    // Proposals follow the greedy history for `wanted` tokens, then differ.
    const auto correct = wanted[rounds];
    std::vector<uint32_t> proposals(history.begin() + ptrdiff_t(position + 1),
                                    history.begin() + ptrdiff_t(position + 8));
    if (correct < proposals.size()) proposals[correct] = (proposals[correct] + 1) % unpadded_vocab;
    if (rounds % 2) {
      std::mt19937_64 rng(1);
      const auto round = test_value(verify_ngram(runner, pending, proposals, unpadded_vocab, std::nullopt, rng));
      test_require(round.accepted == correct && round.tokens.size() == correct + 1 &&
                   std::ranges::equal(round.tokens, std::span(history).subspan(position + 1, correct + 1),
                                      {}, {}, [](uint32_t id) { return int32_t(id); }), "lossless round");
    } else {
      const auto selected = test_value(verify_selected(runner, pending, proposals, unpadded_vocab));
      test_require(selected.size() == correct + 1 &&
                   std::ranges::equal(selected, std::span(history).subspan(position + 1, correct + 1),
                                      {}, {}, [](uint32_t id) { return int32_t(id); }), "selected tokens");
      test_ok(runner.rewind(uint32_t(position + selected.size())));
    }
    position += correct + 1;
    test_require(runner.position() == position, "cursor after the round");
    accepted_total += correct;
    ++rounds;
  }
  test_require(rounds >= 8 && accepted_total > 20, "too few speculative rounds exercised");
  // A single token step keeps drafting possible.
  test_value(verify_selected(runner, history[position], {}, unpadded_vocab));
  test_value(runner.mtp_draft(history[position + 1]));
  test_ok(runner.reset());
  test_require(test_value(runner.state_clear()) && !runner.mtp_draft(1), "reset kept draft context");
  test_value(runner.prefill(kPrompt));
  const auto again = test_value(runner.mtp_draft(history[kPrompt.size()]));
  auto other = create(file, &speculator);
  test_require(std::ranges::equal(again, fresh_draft(other, history, kPrompt.size()).first),
               "reset did not restore the first draft");
}

struct Turns {
  std::vector<int32_t> tokens;
  std::vector<uint32_t> positions;
  std::vector<ChatFinish> finishes;
  bool operator==(const Turns&) const = default;
};
using Advance = std::function<Result<std::vector<int32_t>>(uint32_t token, uint32_t limit)>;

// Two chat turns over a 40-token context: the first ends at its budget, the
// second at the context unless `stop` ends them earlier.
Turns converse(ModelRunner& runner, uint32_t stop, Advance advance) {
  Turns result;
  ChatTurns turns(runner, 40, {26, 27, [stop](int32_t id) { return id == int32_t(stop); },
      [&runner](std::span<const float>) -> Result<int32_t> { return int32_t(last_selected(runner)); },
      std::move(advance)});
  for (const uint32_t budget : {9u, 40u}) {
    const auto stats = test_value(turns.run(kPrompt, budget, [&](int32_t id) -> Status {
      result.tokens.push_back(id);
      return {};
    }));
    result.positions.push_back(runner.position());
    result.finishes.push_back(stats.finish);
    result.tokens.insert(result.tokens.end(), turns.pending().begin(), turns.pending().end());
    result.tokens.push_back(int32_t(stats.decode_tokens));
  }
  return result;
}

// Budget, stop and context limits that fall inside accepted rounds must leave
// the same tokens, cursor, pending tail and counts as one token at a time.
void check_chat_rounds(const GgufFile& file, const MtpModel& speculator) {
  auto serial = create(file, nullptr);
  const auto probe = converse(serial, UINT32_MAX, nullptr);
  test_require(probe.finishes[0] == ChatFinish::limit && probe.finishes[1] == ChatFinish::context,
               "the fixture should reach both limits");
  for (const uint32_t stop : {UINT32_MAX, uint32_t(probe.tokens[3]), uint32_t(probe.tokens[6])}) {
    // The serial run records the token at every position it decodes.
    std::map<uint32_t, uint32_t> decoded;
    test_ok(serial.reset());
    const auto expected = converse(serial, stop, [&](uint32_t token, uint32_t) {
      decoded[serial.position()] = token;
      auto selected = verify_selected(serial, token, {}, unpadded_vocab);
      if (selected) decoded[serial.position()] = uint32_t(selected->front());
      return selected;
    });
    test_require(stop == UINT32_MAX || expected.finishes != probe.finishes, "the stop never fired");
    for (const size_t accept : {size_t(7), size_t(3), size_t(1), size_t(0)}) {
      auto runner = create(file, &speculator);
      size_t longest = 0;
      // The oracle proposes `accept` true continuations, then a wrong one.
      const auto actual = converse(runner, stop, [&](uint32_t token, uint32_t limit) {
        test_value(runner.mtp_draft(token));
        std::vector<uint32_t> drafts;
        for (uint32_t i = 0; drafts.size() < accept && i + 1 < limit; ++i) {
          const auto found = decoded.find(runner.position() + 1 + i);
          if (found == decoded.end()) break;
          drafts.push_back(found->second);
        }
        if (drafts.size() + 1 < limit && drafts.size() < 7) drafts.push_back(28);
        auto selected = verify_selected(runner, token, drafts, unpadded_vocab);
        if (selected) longest = std::max(longest, selected->size());
        return selected;
      });
      test_require(actual == expected, "speculative chat diverged, accept=" + std::to_string(accept) +
                   " stop=" + std::to_string(stop));
      test_require(accept < 3 || longest > 2, "the oracle rounds never accepted tokens");
    }
  }
}

void check_sampling(const GgufFile& file, const MtpModel& speculator, uint32_t width=8) {
  const ModelSampling sampling{1.5, 0.95, 11};
  const auto sampled = [&](ModelRunner& runner) {
    return converse(runner, UINT32_MAX, [&](uint32_t token, uint32_t limit) {
      const auto drafted = test_value(runner.mtp_draft(token));
      const std::vector<uint32_t> drafts(drafted.begin(),
          drafted.begin() + ptrdiff_t(std::min<size_t>(drafted.size(), limit - 1)));
      return verify_selected(runner, token, drafts, unpadded_vocab);
    });
  };
  const auto make = [&] {
    return test_value(ModelRunner::create(file,kContext,Speculation::mtp,width,
        ModelRunner::DraftRouting::top_two,unpadded_vocab,false,sampling,&speculator,width-1));
  };
  auto first = make();
  auto second = make();
  const auto a = sampled(first);
  test_require(a == sampled(second), "sampled speculation is not reproducible");
  test_ok(first.reset());
  test_require(a == sampled(first), "reset did not restart sampled speculation");
  // A verification batch draws every row: all selections are drawable tokens.
  test_ok(second.reset());
  test_value(second.prefill(kPrompt));
  const std::vector<uint32_t> inputs{7, 1, 2, 3, 4, 5, 6, 7};
  test_value(second.verify(std::span(inputs).first(width)));
  const auto rows = second.greedy_tokens(unpadded_vocab);
  test_require(rows.size() == width && std::ranges::all_of(rows,
               [](int32_t t) { return t >= 0 && uint32_t(t) < unpadded_vocab; }), "sampled rows");
}

// A runner asked for fewer drafts records only those Markov steps, and they
// equal the first tokens of the full rollout.
void check_short_rollout(const GgufFile& file, const MtpModel& speculator, uint32_t count) {
  const auto history = greedy_history(file, 24);
  auto full = create(file, &speculator);
  auto brief = test_value(ModelRunner::create(file, kContext, Speculation::mtp, INKLING_SMALL_VERIFY_BATCH,
      ModelRunner::DraftRouting::top_two, unpadded_vocab, false, {}, &speculator, count));
  test_require(brief.verification_width()==4 && full.verification_width()==8,
               "short MTP rollout did not select the four-row verifier");
  test_require(!brief.captured_mtp_head(1),"captured an unexecuted draft head");
  for (auto* runner : {&full, &brief}) test_value(runner->prefill(kPrompt));
  test_require(!brief.captured_mtp_head(1),"prefill exposed stale draft logits");
  brief.enable_profile();
  size_t position = kPrompt.size();
  for (uint32_t round = 0; round < 4; ++round) {
    const auto pending = history[position];
    const auto long_draft = test_value(full.mtp_draft(pending));
    const std::vector<int32_t> expected(long_draft.begin(), long_draft.begin() + count);
    brief.clear_profile();
    const auto drafted = test_value(brief.mtp_draft(pending));
    test_require(std::ranges::equal(drafted, expected), "short rollout differs from the full one");
    test_require(!brief.captured_mtp_head(0) && !brief.captured_mtp_head(count+1),"invalid capture step");
    for (uint32_t step=1;step<=count;++step) {
      const auto capture=test_value(brief.captured_mtp_head(step));
      test_require(capture.context_begin==position && capture.token==(step==1?pending:uint32_t(drafted[step-2])) &&
          capture.input.size()==hidden && capture.logits.size()>=unpadded_vocab,
          "draft capture geometry or provenance");
      const auto top=std::max_element(capture.logits.begin(),capture.logits.begin()+unpadded_vocab);
      test_require(uint32_t(top-capture.logits.begin())==uint32_t(drafted[step-1]) &&
          std::ranges::all_of(capture.input,[](float x){return std::isfinite(x);}),"draft capture winner or input");
    }
    const auto profile = brief.profile();
    test_require(std::ranges::count_if(profile.entries, [](const ModelProfileEntry& e) {
                   return e.name == "mtp direct lm head";
                 }) == count, "the Markov head ran past the requested drafts");
    const std::vector<uint32_t> proposals(drafted.begin(), drafted.end());
    for (auto* runner : {&full, &brief}) {
      const auto selected = test_value(verify_selected(*runner, pending, proposals, unpadded_vocab));
      test_require(std::ranges::equal(selected,
          std::span(history).subspan(position+1,selected.size()),{},{},
          [](uint32_t token) { return int32_t(token); }),
          "short MTP verifier diverged from serial target tokens");
      test_ok(runner->rewind(uint32_t(position + selected.size())));
    }
    position = full.position();
    test_require(brief.position() == position, "runners diverged");
  }
  const auto saved=test_value(brief.captured_mtp_head(1));
  test_require(!brief.mtp_draft(UINT32_MAX) && !brief.captured_mtp_head(1),"failed attempt exposed stale capture");
  test_ok(brief.reset());
  test_require(!brief.captured_mtp_head(1),"reset exposed stale draft head capture");
  test_require(!saved.input.empty() && std::isfinite(saved.input[0]),"owned capture lost after reset");
}

void check_rejections(const GgufFile& file, const MtpModel& speculator) {
  const auto make = [&](Speculation mode, uint32_t width, uint32_t vocab, bool expert,
                        const MtpModel* weights) {
    return ModelRunner::create(file, kContext, mode, width, ModelRunner::DraftRouting::top_two, vocab,
                               expert, {}, weights).has_value();
  };
  test_require(!make(Speculation::mtp, 8, unpadded_vocab, false, nullptr) &&
               !make(Speculation::ngram, 8, unpadded_vocab, false, &speculator) &&
               !make(Speculation::mtp, 4, unpadded_vocab, false, &speculator) &&
               !make(Speculation::mtp, 8, 0, false, &speculator) &&
               !make(Speculation::mtp, 8, unpadded_vocab, true, &speculator),
               "invalid speculator settings accepted");
  for (const uint32_t drafts : {0u, 8u})
    test_require(!ModelRunner::create(file, kContext, Speculation::mtp, INKLING_PREFILL_BATCH,
                 ModelRunner::DraftRouting::top_two, unpadded_vocab, false, {}, &speculator, drafts),
                 "invalid draft count accepted");
  for (const uint32_t drafts : {0u,4u,7u})
    test_require(!ModelRunner::create(file,kContext,Speculation::mtp,4,
        ModelRunner::DraftRouting::top_two,unpadded_vocab,false,{},&speculator,drafts),
        "four-row verifier accepted too many or zero drafts");
}

void check_logical_vocabulary_bounds(const GgufFile& file) {
  auto runner=test_value(ModelRunner::create(file,kContext,Speculation::ngram,INKLING_PREFILL_BATCH,
      ModelRunner::DraftRouting::top_two,unpadded_vocab));
  test_require(!runner.captured_mtp_head(1),"non-MTP runner exposed a draft head");
  const auto cfg=test_value(ModelConfig::create(file));
  const size_t invalid_vocab=size_t(cfg.vocab)+1;
  test_require(invalid_vocab<=runner.logits_stride(),"fixture must expose padded head rows");
  test_ok(runner.reset());
  test_require(runner.position()==0 && test_value(runner.state_clear()),"vocabulary test needs a fresh state");
  unsigned submissions=0;
  // Stop a vulnerable implementation before its returned short row reaches
  // first(vocab). Rejection itself must happen before this submission callback.
  runner.on_submit([&]() -> Status {
    ++submissions;
    return failure("invalid speculative vocabulary reached submission",ErrorCode::validation);
  });
  const auto rejected = [&](const auto& result) {
    test_require(!result && result.error().code==ErrorCode::invalid_argument,
                 "speculation accepted a vocabulary larger than the logical model vocabulary");
    test_require(submissions==0 && runner.position()==0 && test_value(runner.state_clear()),
                 "invalid speculative vocabulary changed position or state");
  };
  rejected(verify_selected(runner,7,{},invalid_vocab));
  const std::array<uint32_t,1> proposals{13};
  rejected(verify_selected(runner,7,proposals,invalid_vocab));
  std::mt19937_64 rng(13);
  const auto initial_rng=rng;
  for (const auto top_p : {std::optional<double>{},std::optional<double>{0.8}}) {
    rejected(speculate(runner,7,0,invalid_vocab,top_p,rng));
    rejected(verify_ngram(runner,7,{},invalid_vocab,top_p,rng));
    rejected(verify_ngram(runner,7,proposals,invalid_vocab,top_p,rng));
    test_require(rng==initial_rng,"invalid speculative vocabulary consumed RNG state");
  }
}
}

bool run_model_mtp_tests() {
  const auto file = open_fixture(kContext);
  const mtp_test::SyntheticSpeculator weights({hidden, vocab});
  const auto speculator = test_value(MtpModel::open(weights.path()));
  for (const char* key:{"ZERO_MTP_ADAPTIVE","ZERO_MTP_HEAD_PROXY","ZERO_MTP_SHORT_DRAFTS"})
    test_require(unsetenv(key)==0,"clear MTP defaults");
  for (const bool sampled:{false,true}) {
    const auto sampling=sampled?std::optional<ModelSampling>{{0.7,0.9,42}}:std::nullopt;
    auto defaults=create(file,&speculator,sampling);
    test_require(defaults.mtp_adaptive() && defaults.mtp_head_proxy() && defaults.mtp_short_drafts()==2,
        "MTP must enable adaptive drafting, Q2 screening and the two-draft prefix by default");
    auto ordinary=create(file,nullptr);
    test_require(!ordinary.mtp_adaptive() && !ordinary.mtp_head_proxy(),"MTP defaults leaked into ordinary decode");
    test_require(setenv("ZERO_MTP_ADAPTIVE","1",1)==0 && setenv("ZERO_MTP_HEAD_PROXY","1",1)==0 &&
        setenv("ZERO_MTP_SHORT_DRAFTS","2",1)==0,"select explicit improved MTP control");
    auto explicit_mode=create(file,&speculator,sampling);
    for (const char* key:{"ZERO_MTP_ADAPTIVE","ZERO_MTP_HEAD_PROXY","ZERO_MTP_SHORT_DRAFTS"})
      test_require(unsetenv(key)==0,"restore implicit MTP selection");
    for (unsigned repeat=0;repeat<2;++repeat) {
      test_ok(defaults.reset());test_ok(explicit_mode.reset());
      test_value(defaults.prefill(kPrompt));test_value(explicit_mode.prefill(kPrompt));
      uint32_t pending=last_selected(defaults);
      for (unsigned round=0;round<2;++round) {
        const auto actual=test_value(speculate_mtp(defaults,pending,2,unpadded_vocab));
        const auto expected=test_value(speculate_mtp(explicit_mode,pending,2,unpadded_vocab));
        test_require(actual.tokens==expected.tokens && actual.accepted==expected.accepted &&
            defaults.position()==explicit_mode.position(),"default MTP differs from explicit improved configuration");
        pending=uint32_t(actual.tokens.back());
      }
    }
  }
  {
    const auto bf16=open_fixture(kContext,top,false,true);
    test_require(!ModelRunner::create(bf16,kContext,Speculation::mtp,INKLING_PREFILL_BATCH,
        ModelRunner::DraftRouting::top_two,unpadded_vocab,false,{},&speculator),
        "defaults must not bypass the DSpark original-Q8-head contract");
  }
  test_require(setenv("ZERO_MTP_ADAPTIVE","0",1)==0,"disable adaptive MTP");
  {
    auto legacy=create(file,&speculator);
    test_require(!legacy.mtp_adaptive() && !legacy.mtp_head_proxy(),"legacy override must also disable default screening");
  }
  test_require(unsetenv("ZERO_MTP_ADAPTIVE")==0,"restore adaptive default");
  for (const bool sampled : {false,true}) for (const bool proxy:{false,true}) for (const uint32_t short_count:{2u,3u}) {
    setenv("ZERO_MTP_ADAPTIVE","1",1);
    setenv("ZERO_MTP_HEAD_PROXY",proxy?"1":"0",1);
    setenv("ZERO_MTP_SHORT_DRAFTS",short_count==2?"2":"3",1);
    auto adaptive=create(file,&speculator,sampled ? std::optional<ModelSampling>{{0.7,0.9,42}} : std::nullopt);
    unsetenv("ZERO_MTP_ADAPTIVE");
    unsetenv("ZERO_MTP_HEAD_PROXY");
    unsetenv("ZERO_MTP_SHORT_DRAFTS");
    test_require(adaptive.mtp_adaptive(),"adaptive production graph not selected");
    test_require(adaptive.mtp_head_proxy()==proxy,"Q2 proxy not selected in production graph");
    test_require(adaptive.mtp_short_drafts()==short_count,"short draft configuration ignored");
    std::vector<int32_t> first;
    for (unsigned repeat=0;repeat<2;++repeat) {
      test_ok(adaptive.reset());
      test_value(adaptive.prefill(kPrompt));
      const auto pending=last_selected(adaptive);
      test_require(!adaptive.mtp_round(pending,8,unpadded_vocab),"adaptive accepted eight drafts");
      const auto result=test_value(adaptive.mtp_round(pending,7,unpadded_vocab));
      test_require(!result.tokens.empty() && result.tokens.size()<=result.proposed+1 &&
          result.accepted==result.tokens.size()-1,"adaptive round geometry");
      if (!sampled) {
        auto serial=create(file,nullptr);
        test_value(serial.prefill(kPrompt));
        uint32_t previous=pending;
        for (const auto token:result.tokens) {
          test_value(serial.forward(previous));
          test_require(uint32_t(token)==last_selected(serial),"adaptive greedy output differs from serial target");
          previous=uint32_t(token);
        }
      }
      if (!repeat) first=result.tokens;
      else test_require(first==result.tokens,"adaptive reset did not restart seeded policy and sampling");
    }
    test_ok(adaptive.reset()); test_value(adaptive.prefill(kPrompt));
    uint32_t pending=last_selected(adaptive);
    auto serial=create(file,nullptr); test_value(serial.prefill(kPrompt));
    for (unsigned round=0;round<5;++round) {
      const auto past=adaptive.position();
      const auto result=test_value(speculate_mtp(adaptive,pending,7,unpadded_vocab));
      test_require(adaptive.position()==past+result.tokens.size(),"CLI MTP retained rejected verifier rows");
      test_require(adaptive.last_batch_width()==(result.proposed==0?1:result.proposed<=3?4:8),
          "short adaptive window still launched the M8 target graph");
      for (const auto token:result.tokens) {
        if (!sampled) {
          test_value(serial.forward(pending));
          test_require(uint32_t(token)==last_selected(serial),"multi-round adaptive target divergence");
        }
        pending=uint32_t(token);
      }
    }
  }
  check_logical_vocabulary_bounds(file);
  check_rejections(file, speculator);
  // The following diagnostics intentionally inspect the retained recorded
  // full-head control, including its per-dispatch profiling and captures.
  test_require(setenv("ZERO_MTP_ADAPTIVE","0",1)==0,"select recorded MTP control");
  check_lossless_rounds(file, speculator);
  check_chat_rounds(file, speculator);
  check_sampling(file, speculator);
  check_sampling(file, speculator,4);
  for (uint32_t count : {1u,2u,3u}) check_short_rollout(file, speculator,count);
  // A window longer than the context, as with the released weights and a
  // short prompt: the local caches never wrap.
  mtp_test::SyntheticSpeculator::Shape shape{hidden, vocab};
  shape.window = 1024;
  const mtp_test::SyntheticSpeculator wide(shape);
  check_lossless_rounds(file, test_value(MtpModel::open(wide.path())));
  test_require(unsetenv("ZERO_MTP_ADAPTIVE")==0,"restore MTP default");
  std::cout << "PASS model_mtp lossless rounds, rewinds, chat limits and sampled rows\n";
  return true;
}
}
