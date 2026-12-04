#include "model_runner.hpp"
#include "model_runner_test_fixture.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <cmath>

int main() {
  using namespace zero;
  using namespace model_runner_test;
  const auto file=open_fixture(16);
  const auto make=[&](bool enabled){return ModelRunner::create(file,16,ModelRunner::Speculation::disabled,
      INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::top_two,0,false,{},nullptr,
      INKLING_PREFILL_BATCH-1,64,false,{},enabled);};
  auto control=test_value(make(false));
  auto captured=test_value(make(true));
  test_require(!control.captured_head() && !captured.captured_head(),"head capture existed before a submission");
  uint32_t position=0;
  for (uint32_t token:{7u,13u}) {
    const auto expected=test_value(control.forward(token));
    const auto actual=test_value(captured.forward(token));
    const auto row=test_value(captured.captured_head());
    test_require(row.context_begin==position && row.token==token,"head capture changed position/token provenance");
    test_require(row.input.size()==hidden && row.logits.size()==captured.logits_stride() && row.logits.size()>=actual.size(),
        "head capture changed physical matrix extents");
    test_require(std::ranges::equal(expected,actual),"capturing the head input changed model logits");
    // Capture retains padded head rows; the public forward span is unpadded.
    test_require(std::ranges::equal(actual,std::span(row.logits).first(actual.size())),
        "captured visible logits differ from the returned row");
    test_require(std::ranges::all_of(row.input,[](float x){return std::isfinite(x);}),"head input is not finite");
    ++position;
  }
  test_value(captured.forward(4,false));
  test_require(!captured.captured_head(),"a prefix-only submission exposed stale head data");
  test_ok(captured.reset());
  test_require(!captured.captured_head(),"reset exposed a stale head capture");
}
