#include "bench/agent_prefill.hpp"
#include "core/test_support.hpp"

namespace {
using namespace zero;
using namespace zero::agent;
struct Model : serve::ServeModel {
  size_t prefill_chunk() const override { return 64; }
  Status configure(const serve::SamplingParams&) override {return {};}
  Result<bool> feed_layers(std::span<const uint32_t> input,size_t,const std::function<void()>& yield) override {
    if (input.empty()) return false;
    yield();
    return true;
  }
  Status feed(std::span<const uint32_t> input,size_t following) override {
    if (input.empty()) return failure("empty feed");
    seen+=input.size();
    left=following;
    return {};
  }
  Result<int32_t> select(std::span<const uint32_t>) override {return 1;}
  Status rewind(uint32_t) override {return {};}
  size_t seen=0,left=0;
};
}
int main() {
  std::vector<PrefillSpan> events;
  PrefillProbe<Model> probe(Model{},32,&events);
  const uint32_t tokens[]={1,2,3};
  test_require(probe.prefill_chunk()==32,"limit the session's scheduling unit");
  test_require(probe.prefill_piece(100)==32 && probe.prefill_piece(9)==9,"limit each piece too");
  test_ok(probe.feed(tokens,12));
  test_require(events.size()==1 && events[0].tokens==3 && events[0].end>=events[0].begin &&
               probe.seen==3 && probe.left==12,"record the completed call and preserve lookahead");
  test_ok(probe.feed(tokens,0));
  test_require(!probe.feed({},1) && events.size()==1,"exclude selection and unsuccessful calls");
  unsigned yields=0;
  test_require(!test_value(probe.feed_layers({},12,[&]{++yields;})) && events.size()==1,"exclude declined calls");
  test_require(test_value(probe.feed_layers(tokens,12,[&]{++yields;})) && yields==1 && events.size()==2 &&
               events.back().begin<=events.back().pause && events.back().pause<=events.back().resume &&
               events.back().resume<=events.back().end,"measure one logical call with a separate decoder interval");
  PrefillProbe<Model> timed(Model{},128,nullptr);
  PrefillProbe<Model> control(Model{},128,nullptr,true);
  test_require(!test_value(control.feed_layers(tokens,12,[&]{++yields;})) && yields==1,"force the token slice control");
  test_ok(timed.feed(tokens,1));
  test_require(timed.prefill_chunk()==64 && timed.seen==3,"never widen a backend's native chunk");
}
