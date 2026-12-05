#include "inference_bench_model.hpp"
#include "model_runner_test_fixture.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <cstring>

using namespace zero;
int main() {
  const auto file=model_runner_test::open_fixture(96);
  auto runner=test_value(ModelRunner::create(file,96,ModelRunner::Speculation::disabled,
      INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::full,0,true,{},nullptr,
      INKLING_PREFILL_BATCH-1,64));
  InferenceBenchModel backend(runner);
  std::vector<uint32_t> ids(76);
  for (size_t i=0;i<ids.size();++i) ids[i]=uint32_t(i%model_runner_test::unpadded_vocab);
  std::vector<float> baseline;
  // Two explicit sequences verify the production adapter's state and readback
  // without warmups, wall timers, or benchmark repetition loops in CTest.
  test_ok(backend.reset());
  test_require(test_value(runner.state_clear()) && backend.position()==0,"initial reset retained state");
  runner.enable_profile();
  test_ok(backend.prefill(std::span(ids).first(70),false));
  test_ok(backend.prefill(std::span(ids).subspan(70,5),true));
  const auto profile=runner.profile();
  runner.enable_profile(false);
  test_require(profile.submissions.size()==3 && profile.submissions[0].active_tokens==64 &&
      profile.submissions[1].active_tokens==6 && profile.submissions[2].active_tokens==5,
      "physical microbatch size or partial final batch incorrect");
  test_require(backend.position()==75 && !test_value(runner.state_clear()),"partial batch counts/state incorrect");
  const auto logits=test_value(runner.forward(ids.back()));
  baseline.assign(logits.begin(),logits.end());
  test_ok(backend.synchronize());
  test_require(backend.position()==76,"decode did not retain prompt state");
  test_ok(backend.reset());
  test_require(test_value(runner.state_clear()) && backend.position()==0,"KV/ShortConv/position reset incomplete");
  test_ok(backend.prefill(std::span(ids).first(70),false));
  test_ok(backend.prefill(std::span(ids).subspan(70,5),true));
  const auto repeated=test_value(runner.forward(ids.back()));
  test_ok(backend.synchronize());
  test_require(repeated.size()==baseline.size() &&
      std::memcmp(repeated.data(),baseline.data(),repeated.size_bytes())==0,"reset replay logits changed");
  test_ok(backend.reset());
  test_ok(backend.forward(ids.front()));
  test_require(backend.position()==1,"independent generation retained prompt");
  test_ok(backend.synchronize());
}
