#include "model_runner.hpp"
#include "model_runner_test_fixture.hpp"
#include "gpu_submission_diagnostics.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <iostream>
#include <vector>

using namespace zero;
namespace {
ModelRunner make_runner(const GgufFile& file,uint32_t width,
    ModelRunner::Speculation mode=ModelRunner::Speculation::disabled,
    std::optional<ModelSampling> sampling={}) {
  return test_value(ModelRunner::create(file,320,mode,
      8,ModelRunner::DraftRouting::top_two,model_runner_test::unpadded_vocab,true,
      sampling,nullptr,7,width));
}
std::vector<uint32_t> input(uint32_t count) {
  std::vector<uint32_t> ids(count);
  for (uint32_t i=0;i<count;++i) ids[i]=(i*7u+3u)%model_runner_test::unpadded_vocab;
  return ids;
}
void same(std::span<const float> a,std::span<const float> b) {
  test_require(a.size()==b.size() && std::memcmp(a.data(),b.data(),a.size_bytes())==0,
      "recreated prefill changed exact logits");
}
int32_t selection(ModelRunner& runner) {
  const auto ids=runner.greedy_tokens(model_runner_test::unpadded_vocab);
  test_require(!ids.empty(),"recovery published no selected token");
  return ids.back();
}
void replayed(std::span<const float> actual,std::span<const float> expected) {
  test_require(actual.size()==expected.size(),"replayed logit shape changed");
  float maximum=0;
  // Replaying a retained verifier prefix changes its chunk boundaries. Use the
  // model's existing cross-batch logit bound, with exact sampled IDs below.
  for (size_t i=0;i<actual.size();++i) {
    const float error=std::abs(actual[i]-expected[i]);
    maximum=std::max(maximum,error);
    test_require(std::isfinite(actual[i]) && error<=2e-4f+2e-5f*std::abs(expected[i]),
        "replayed verifier history exceeds the existing model logit bound");
  }
  std::cout<<"rewound_history_max_abs="<<maximum<<'\n';
}
void sampling_and_rewind(const GgufFile& file) {
  const ModelSampling sampling{0.7,0.9,121u};
  auto control=make_runner(file,64,ModelRunner::Speculation::ngram,sampling);
  auto runner=make_runner(file,128,ModelRunner::Speculation::ngram,sampling);
  const auto prefix=input(12),tail=input(70);
  for (auto* model:{&control,&runner}) {
    test_value(model->prefill(std::span(prefix).first(7),false));
    test_value(model->verify(std::span(prefix).subspan(7,4)));
    test_ok(model->rewind(9));
  }
  const auto expected=test_value(control.prefill(tail));
  const std::vector<float> logits(expected.begin(),expected.end());
  const int32_t expected_id=selection(control);
  uint32_t submissions=0;
  runner.allow_prefill_fallback();
  runner.on_submit([&]()->Status {
    if (++submissions==1) return submission_status("injected sampled prefill loss",VK_ERROR_DEVICE_LOST,10000);
    return {};
  });
  replayed(test_value(runner.prefill(tail)),logits);
  test_require(runner.position()==79 &&
      selection(runner)==expected_id,
      "recovery lost rewound history or changed the seeded sample stream");
  test_ok(runner.reset()); test_ok(control.reset());
  same(test_value(runner.prefill(tail)),test_value(control.prefill(tail)));
}
void draft_replay(const GgufFile& file) {
  auto control=make_runner(file,64,ModelRunner::Speculation::batched);
  auto runner=make_runner(file,128,ModelRunner::Speculation::batched);
  const auto prefix=input(7),tail=input(70);
  for (auto* model:{&control,&runner}) {
    test_value(model->prefill(prefix,false));
    test_ok(model->draft_prefill(prefix));
  }
  uint32_t submissions=0;
  runner.allow_prefill_fallback();
  runner.on_submit([&]()->Status {
    if (++submissions==1) return submission_status("injected target loss with draft history",VK_ERROR_DEVICE_LOST,10000);
    return {};
  });
  same(test_value(runner.prefill(tail)),test_value(control.prefill(tail)));
  same(test_value(runner.draft_forward(3)),test_value(control.draft_forward(3)));
}
void failed_recreation() {
  auto file=model_runner_test::open_fixture(320);
  auto runner=make_runner(file,128);
  runner.allow_prefill_fallback(true,[&](uint32_t,uint32_t)->Status {
    // Replace the source after the submitted attempt failed. Recreating the
    // original context against this smaller model must return a checked error.
    file=model_runner_test::open_fixture(8);
    return {};
  });
  runner.on_submit([]()->Status { return submission_status("injected loss",VK_ERROR_DEVICE_LOST,10000); });
  const auto failed=runner.prefill(input(70));
  test_require(!failed && failed.error().code!=ErrorCode::invalid_argument &&
      failed.error().message.contains("recreating with prefill batch 64 failed"),
      "failed recreation masqueraded as an unchanged input rejection");
  test_require(!runner.forward(3) && !runner.prefill(input(8)) && !runner.reset() &&
      !runner.synchronize() && !runner.state_clear() && !runner.prefill_graph() && runner.greedy_tokens(29).empty(),
      "failed recreation allowed reuse of a missing context");
}
}
int main() {
  const auto file=model_runner_test::open_fixture(320);
  const auto ids=input(137);
  auto control=make_runner(file,64);
  auto expected=test_value(control.prefill(ids));
  std::vector<float> logits(expected.begin(),expected.end());
  auto runner=make_runner(file,128);
  uint32_t submissions=0,notices=0;
  runner.allow_prefill_fallback(true,[&](uint32_t from,uint32_t to)->Status {
    test_require(from==128 && to==64,"wrong fallback notice"); ++notices; return {};
  });
  runner.on_submit([&]()->Status {
    if (++submissions==2) return submission_status("injected device loss",VK_ERROR_DEVICE_LOST,10000);
    return {};
  });
  same(test_value(runner.prefill(ids)),logits);
  test_require(notices==1 && submissions==6 && runner.prefill_batch()==64 && runner.position()==137,
      "partial prefill was not replayed exactly once at the smaller batch");
  const auto continuation=input(70);
  test_ok(control.reset());
  test_value(control.prefill(std::span(ids).first(7),false));
  expected=test_value(control.prefill(continuation));
  logits.assign(expected.begin(),expected.end());
  auto later=make_runner(file,128);
  test_value(later.prefill(std::span(ids).first(7),false));
  submissions=0;
  later.allow_prefill_fallback();
  later.on_submit([&]()->Status {
    if (++submissions==1) return submission_status("injected later-turn loss",VK_ERROR_DEVICE_LOST,10000);
    return {};
  });
  same(test_value(later.prefill(continuation)),logits);
  test_require(later.position()==77 && later.prefill_batch()==64,"conversation prefix was lost during recovery");
  auto exhausted=make_runner(file,128);
  exhausted.allow_prefill_fallback();
  submissions=0;
  exhausted.on_submit([&]()->Status {
    ++submissions; return submission_status("persistent injected loss",VK_ERROR_DEVICE_LOST,10000);
  });
  auto failed=exhausted.prefill(continuation);
  test_require(!failed && submissions==2 && exhausted.prefill_batch()==64,
      "persistent device loss exceeded the bounded retry limit");
  auto strict=make_runner(file,128);
  strict.on_submit([]()->Status { return submission_status("strict check",VK_ERROR_DEVICE_LOST,10000); });
  test_require(!strict.prefill(continuation) && strict.prefill_batch()==128,"strict validation silently changed batch");
  sampling_and_rewind(file);
  draft_replay(file);
  failed_recreation();
}
