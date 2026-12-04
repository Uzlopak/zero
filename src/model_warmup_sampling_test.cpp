#include "model_runner.hpp"
#include "model_runner_test_fixture.hpp"
#include "test_support.hpp"
#include "dispatch_graph.hpp"
#include <algorithm>
#include <array>
#include <iostream>

namespace {
using namespace zero;
using namespace model_runner_test;

void check(bool packed) {
  const auto file=open_fixture(32);
  const ModelSampling sampling{1000.0,1.0,7};
  auto make=[&] {
    return test_value(ModelRunner::create(file,32,ModelRunner::Speculation::ngram,
        INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::top_two,unpadded_vocab,packed,sampling,
        nullptr,INKLING_PREFILL_BATCH-1,64));
  };
  auto baseline=make(),warmed=make();
  for (const auto* graph:{test_value(baseline.recorded_graph()),test_value(baseline.prefill_graph()),
                         test_value(baseline.verification_graph())}) {
    test_require(std::ranges::count(graph->dispatches,"sample token",&RecordedDispatch::name)>0,
        "production graph omitted sampling entirely");
    test_require(std::ranges::count(graph->dispatches,"sample histogram",&RecordedDispatch::name)==0 &&
        std::ranges::count(graph->dispatches,"sample narrow",&RecordedDispatch::name)==0,
        "production top-p one graph still records nucleus search");
  }
  const auto compare=[&](uint32_t token) {
    const auto expected=test_value(baseline.forward(token));
    const auto actual=test_value(warmed.forward(token));
    test_require(std::ranges::equal(expected,actual),"warmup changed model logits");
    const auto cold=baseline.greedy_tokens(unpadded_vocab),hot=warmed.greedy_tokens(unpadded_vocab);
    test_require(cold.size()==1 && hot.size()==1,"sampling returned no token");
    std::cout<<"packed="<<packed<<" position="<<baseline.position()<<" baseline="<<cold[0]<<" warmed="<<hot[0]<<'\n';
    test_require(cold[0]==hot[0],"warmup consumed a sampling draw despite the same seed and logits");
  };
  // warmup() is the operation under test; no performance warmup or timing loop.
  test_ok(warmed.warmup(27));test_ok(warmed.warmup(11));
  test_require(warmed.position()==0,"warmup committed a token position");
  for (uint32_t token:{7u,13u,4u,19u,2u,23u,7u,28u}) compare(token);

  // A tentative verification followed by rewind leaves a noninitial RNG state.
  // Preserving that state is stronger than merely reseeding after warmup.
  test_ok(baseline.reset());test_ok(warmed.reset());
  const std::array<uint32_t,2> proposal{7,13};
  const auto expected=test_value(baseline.verify(proposal));
  const auto actual=test_value(warmed.verify(proposal));
  test_require(std::ranges::equal(expected,actual),"identical verifier inputs changed logits");
  test_ok(baseline.rewind(0));test_ok(warmed.rewind(0));
  test_ok(warmed.warmup(5));
  for (uint32_t token:{7u,13u,4u,19u}) compare(token);
  test_ok(baseline.reset());test_ok(warmed.reset());
  test_ok(warmed.warmup(27));compare(7);
}
}

int main() {
  check(false);check(true);
}
