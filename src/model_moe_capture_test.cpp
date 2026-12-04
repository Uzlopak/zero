#include "model_moe_capture.hpp"
#include "model_runner.hpp"
#include "model_runner_test_fixture.hpp"
#include "model_weights.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <cmath>
#include <iostream>

int main() {
  using namespace zero;
  using namespace model_runner_test;
  const auto file=open_fixture(16);
  auto make=[&](std::optional<uint32_t> layer)->Result<ModelRunner> {
    return ModelRunner::create(file,16,ModelRunner::Speculation::disabled,
        INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::top_two,0,false,{},nullptr,
        INKLING_PREFILL_BATCH-1,64,false,layer);
  };
  test_require(!make(slots),"invalid capture layer reached model construction");
  auto control=test_value(make({}));
  test_require(!control.captured_moe(),"capture was available without an explicit request");
  std::vector<std::vector<float>> expected;
  for (uint32_t token:{7u,13u}) {
    const auto row=test_value(control.forward(token));
    expected.emplace_back(row.begin(),row.end());
  }
  for (uint32_t layer:{0u,18u}) {
    auto runner=test_value(make(layer));
    test_require(!runner.captured_moe(),"capture existed before any submission");
    uint32_t position=0;
    for (uint32_t token:{7u,13u}) {
      const auto actual=test_value(runner.forward(token));
      test_require(std::ranges::equal(actual,expected[position]),"capturing an input changed model logits");
      const auto capture=test_value(runner.captured_moe());
      test_require(capture.context_begin==position && capture.token==token &&
          capture.logical_layer==layer && capture.physical_layer==(layer==18?6u:0u),
          "capture mixed token position, logical layer or physical weight layer");
      test_require(capture.experts==experts && capture.input.size()==hidden && capture.routes.size()==top &&
          std::ranges::all_of(capture.input,[](float x){return std::isfinite(x);}),
          "captured activation row or routing shape is invalid");
      for (uint32_t slot=0;slot<top;++slot) {
        test_require(capture.routes[slot].expert<experts && std::isfinite(capture.routes[slot].weight),
            "capture has an out-of-range expert or nonfinite route weight");
        for (uint32_t previous=0;previous<slot;++previous)
          test_require(capture.routes[slot].expert!=capture.routes[previous].expert,"capture repeats an expert");
      }
      ++position;
    }
    test_ok(runner.reset());
    test_require(!runner.captured_moe(),"reset exposed a stale capture");
  }
  std::cout<<"capture_layers=0,18 logits=unchanged positions=0,1\n";
}
