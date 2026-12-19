#include "serve/model_trace.hpp"
#include "core/test_support.hpp"
#include <thread>

using namespace zero;
using namespace zero::serve;
namespace {
struct Model:ServeModel {
  bool profiled=false,fail=false;unsigned calls=0;
  Status configure(const SamplingParams&) override{return {};}
  Status rewind(uint32_t) override{return {};}
  void enable_profile(bool on) override{profiled=on;}
  void dispatch() {
    ++calls;test_require(profiled&&DispatchTrace::current(),"model work is profiled on the executing worker");
    const DispatchInfo info[]{ {"test_kernel","layer 0",true} };
    const double ms[]{1};const uint64_t bytes[]{0};DispatchTrace::current()->add(this,info,ms,bytes);
  }
  Status feed(std::span<const uint32_t>,size_t) override{dispatch();return fail?Status{failure("test failure")}:Status{};}
  Result<size_t> feed_piece(std::span<const uint32_t> p,size_t following,size_t limit) override {
    // Simulate a backend retaining an unsplittable attention range.
    return ServeModel::feed_piece(p,following,limit==1?2:limit);
  }
  Result<int32_t> select(std::span<const uint32_t>) override{dispatch();return 5;}
  const void* batch_group() const override{static const int group=0;return &group;}
  Result<DecodeBatch> batch(std::span<const ModelStep> inputs) override {
    dispatch();std::vector<std::vector<uint32_t>> out;
    for(const auto& step:inputs) {
      auto* peer=dynamic_cast<Model*>(step.model);test_require(peer&&peer->profiled,"unwrap and profile every peer");
      out.push_back({step.token+1});
    }
    return DecodeBatch{std::move(out),true};
  }
};
}
int main() {
  ModelTrace trace;auto left=std::make_unique<Model>(),right=std::make_unique<Model>();auto* a=left.get();auto* b=right.get();
  auto x=test_value(trace_model(std::move(left),trace,0)),y=test_value(trace_model(std::move(right),trace,1));
  const uint32_t token=3;test_ok(x->configure({}));test_ok(y->configure({}));
  const uint32_t prompt[]={3,4,5};
  test_require(test_value(x->feed_piece(prompt,1,1))==2,"tracing preserves the backend's safe slice");
  std::thread first([&]{test_ok(x->feed({&token,1},1));test_value(x->select({&token,1}));});first.join();
  std::thread second([&]{
    const ModelStep pair[]{ {x.get(),3,0,false},{y.get(),4,0,false} };
    test_require(test_value(x->batch(pair)).tokens==std::vector<std::vector<uint32_t>>{{4},{5}},"joint output order survives tracing");
    test_value(y->select({&token,1}));
  });second.join();
  a->fail=true;test_require(!x->feed({&token,1},0),"errors propagate");
  test_require(!a->profiled&&!b->profiled,"success and failure disable instrumentation for every peer");
  const auto prefill=trace.graph(ModelTrace::Phase::prefill),decode=trace.graph(ModelTrace::Phase::decode),mixed=trace.graph(ModelTrace::Phase::mixed);
  test_require(prefill.find("slot 0")!=prefill.npos&&prefill.find("test_kernel")!=prefill.npos,"prefill kernel graph carries its slot");
  test_require(mixed.find("joint slots 0+1")!=mixed.npos,"first-token/decode mixture is explicit");
  test_require(decode.find("slot 1")!=decode.npos&&decode.find("test_kernel")!=decode.npos,"subsequent decode is separate from prompt processing");
  test_require(trace.schedule().find("FAILED")!=std::string::npos,"the measured schedule retains failed calls");
  test_require(!trace_model(nullptr,trace,2),"reject an absent model");
}
