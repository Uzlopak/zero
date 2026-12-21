#include "serve/sequences.hpp"
#include "serve/session_trace.hpp"
#include "core/test_support.hpp"
#include <algorithm>

namespace { bool track=false;size_t allocations=0; }
extern "C" void* __real__Znwm(size_t);
extern "C" void* __wrap__Znwm(size_t size) {
  if(track) ++allocations;
  return __real__Znwm(size);
}

namespace {
using namespace zero;
using namespace zero::serve;

struct Recurrent final : ServeModel {
  size_t position=0,local=0,shared=0;
  bool busy=false;
  mutable size_t probes=0;
  mutable size_t forecasts=0;
  GrowthTrace* watch=nullptr;
  Result<std::optional<GrowthTrace>> predict_growth(std::span<const uint32_t> input) const override {
    test_require(!busy && !watch,"only the idle winner can be probed");
    ++forecasts;
    GrowthTrace trace;
    trace.step.bytes=input.size();
    return trace;
  }
  void observe_growth(GrowthTrace* trace) override { watch=trace; }
  Status configure(const SamplingParams&) override {return {};}
  Status feed(std::span<const uint32_t> input,size_t) override {
    if (watch) watch->peak+=input.size();
    position+=input.size();return {};
  }
  Result<int32_t> select(std::span<const uint32_t> input) override {position+=input.size();return 5;}
  Status rewind(uint32_t n) override {
    if(n && n!=position) return failure("recurrent state cannot rewind");
    position=n;return {};
  }
  std::optional<size_t> local_checkpoint(std::span<const uint32_t>) const override {
    test_require(!busy,"admission queried a busy runner");
    ++probes;
    return local;
  }
  size_t shared_checkpoint(SharedCheckpointProbe&) const override {
    test_require(!busy,"admission queried a busy publisher");
    ++probes;
    return shared;
  }
  Result<size_t> restore_routed(std::span<const uint32_t> p,size_t beyond,const RestoreSelector& choose) override {
    if(!choose) return restore_checkpoint(p,beyond);
    ZERO_ASSIGN(n,choose(local>beyond?local:0,shared>std::max(local,beyond)?shared:0));
    if(n) position=n;
    return n;
  }
  Result<size_t> restore_checkpoint(std::span<const uint32_t> p,size_t beyond) override {
    const auto n=std::max(local,shared);
    if(n<=beyond || n>=p.size()) return size_t{0};
    position=n;return n;
  }
};

Generation run(Session& session,std::span<const uint32_t> prompt) {
  SamplingParams params;
  params.max_tokens=1;
  return test_value(session.run(prompt,params,[](int32_t)->Result<bool>{return true;}));
}

void session_hint(ResumePolicy policy) {
  constexpr std::string_view a="98765432-10fe-4dcb-a987-0123456789ab";
  constexpr std::string_view b="98765432-10fe-4dcb-a987-0123456789ac";
  Recurrent first;
  std::vector<std::unique_ptr<ServeModel>> peers;
  peers.push_back(std::make_unique<Recurrent>());
  SequenceSlots slots(first,peers,64,[](int32_t){return false;},{},{},0,policy,ResumeTiming{1,1,1,0});
  const uint32_t prompt[]={1,2,3,4};
  const auto prefix=std::span(prompt).first(2);
  {
    auto one=test_value(slots.acquire(prefix,"first",{},nullptr,a));
    auto two=test_value(slots.acquire(prefix,"second",{},nullptr,b));
    auto finished=run(two.session(),prefix);
    test_ok(two.session().complete_turn(b,finished));
    finished=run(one.session(),prefix);
    test_ok(one.session().complete_turn(a,finished));
  }
  SessionTrace trace;
  SessionTrace::Scope scope(&trace);
  {
    auto lease=test_value(slots.acquire(prompt,"third",{},nullptr,b));
    test_require(trace.slot==1,"verified equal live prefixes prefer the returning conversation");
    const auto finished=run(lease.session(),std::span(prompt).first(3));
    test_ok(lease.session().complete_turn(b,finished));
  }
  {
    auto lease=test_value(slots.acquire(prompt,"fourth",{},nullptr,a));
    test_require(trace.slot==1,"a longer usable prefix wins across IDs");
  }
  const uint32_t edited[]={42,43,44};
  auto lease=test_value(slots.acquire(edited,"fifth",{},nullptr,b));
  test_require(trace.slot==0 && !run(lease.session(),edited).cached_tokens,
               "an unrelated history falls back to ordinary routing");
}

void route(ResumePolicy policy,size_t expected) {
  Recurrent advanced;
  std::vector<std::unique_ptr<ServeModel>> peers;
  peers.push_back(std::make_unique<Recurrent>());
  SequenceSlots slots(advanced,peers,6000,[](int32_t){return false;},{},{},0,policy);
  std::vector<uint32_t> prompt(5000,10),past(4100,10);
  past[4000]=11;
  {
    auto first=slots.control(0),second=slots.control(1);
    run(first->session(),past);
    run(second->session(),std::span(prompt).first(3000));
  }
  SessionTrace trace;
  SessionTrace::Scope scope(&trace);
  auto lease=test_value(slots.acquire(prompt,"return",[](size_t){}));
  test_require(trace.slot==expected,"route by usable extension, not an earlier matching fork");
  auto result=run(lease.session(),prompt);
  test_require(result.cached_tokens==(expected?3000u:0u),"actual reusable state");
}

void observe() {
  Recurrent model;
  SequenceSlots slots(model,{},128,[](int32_t){return false;},{},{});
  std::vector<uint32_t> prompt(12,10);
  { auto lease=test_value(slots.acquire(prompt,"timed",[](size_t){})); }
  test_require(!model.forecasts,"timed admission skips diagnostics");
  SessionTrace trace;
  SessionTrace::Scope scope(&trace);
  auto lease=test_value(slots.acquire(prompt,"probe",[](size_t){}));
  test_require(model.forecasts==1 && trace.growth && trace.growth->step.bytes==12,"forecast before upload");
  run(lease.session(),prompt);
  test_require(!model.watch && trace.growth->peak==11,"detach observers at the end of the request");
  SamplingParams params;
  const auto cancelled=test_value(lease.session().run(prompt,params,[](int32_t)->Result<bool>{return true;},
                                                      []{return false;}));
  test_require(cancelled.interrupted && !model.watch,"cancellation detaches observers");
}

// A compaction's summary request extends its conversation. Another agent with the same system prompt
// in the other slot, used less recently, must not take it: only the appended instruction is read.
void summary_returns(ResumePolicy policy) {
  Recurrent first;
  std::vector<std::unique_ptr<ServeModel>> peers;
  peers.push_back(std::make_unique<Recurrent>());
  SequenceSlots slots(first,peers,6000,[](int32_t){return false;},{},{},0,policy);
  std::vector<uint32_t> conversation(3000,10),other(3500,10);
  conversation[2000]=11;
  other[2000]=12;
  {
    auto one=slots.control(0),two=slots.control(1);
    run(two->session(),other);
    run(one->session(),conversation);
  }
  auto summary=conversation;
  summary.insert(summary.end(),40,13);
  SessionTrace trace;
  SessionTrace::Scope scope(&trace);
  auto lease=test_value(slots.acquire(summary,"summary",[](size_t){}));
  test_require(trace.slot==0,"the summary request returns to its conversation's slot");
  test_require(run(lease.session(),summary).cached_tokens==conversation.size(),"only the instruction is read");
}

void predicted(double transfer,size_t expected) {
  Recurrent advanced;
  std::vector<std::unique_ptr<ServeModel>> peers;
  auto second=std::make_unique<Recurrent>();
  auto* live=second.get();
  peers.push_back(std::move(second));
  ResumeTiming timing{.token_ms=1,.local_ms=transfer,.shared_ms=transfer,.noise_ms=0.1};
  SequenceSlots slots(advanced,peers,6000,[](int32_t){return false;},{},{},0,ResumePolicy::estimated_time,timing);
  std::vector<uint32_t> prompt(5000,10);
  {
    auto lease=slots.control(1);
    run(lease->session(),std::span(prompt).first(3000));
  }
  advanced.local=3001;
  live->shared=3001;
  SessionTrace trace;
  SessionTrace::Scope scope(&trace);
  auto lease=test_value(slots.acquire(prompt,"cost",[](size_t){}));
  test_require(trace.slot==expected && trace.predicted_cached==(expected?3000u:3001u),"route accounts for transfer cost");
  const auto actual=run(lease.session(),prompt);
  test_require(actual.cached_tokens==trace.predicted_cached,"automatic restore must respect a cheaper live route");
}

void allocation_free_selection() {
  Recurrent runner;
  SequenceScheduler scheduler;
  ResumeTiming timing{.token_ms=1,.local_ms=2,.shared_ms=5,.noise_ms=0.1};
  ScheduledModel model(runner,scheduler,timing);
  std::vector<uint32_t> prompt(5000,10);
  track=true;
  const auto miss=model.restore_checkpoint(prompt,0);
  runner.shared=4500;
  const auto hit=model.restore_checkpoint(prompt,3000);
  track=false;
  test_require(test_value(miss)==0 && test_value(hit)==4500,"restore selection on a miss and a shared hit");
  test_require(allocations==0,"restore selection must not allocate while holding the scheduler turn");
}

void single_destination() {
  Recurrent only;
  std::vector<std::unique_ptr<ServeModel>> peers;
  peers.push_back(std::make_unique<Recurrent>());
  ResumeTiming timing{.token_ms=1,.local_ms=2,.shared_ms=5,.noise_ms=0.1};
  SequenceSlots slots(only,peers,6000,[](int32_t){return false;},{},{},0,ResumePolicy::estimated_time,timing);
  std::vector<uint32_t> prompt(5000,10);
  auto busy=slots.control(1);
  {
    auto seed=slots.control(0);
    run(seed->session(),std::span(prompt).first(3000));
  }
  only.shared=3001;
  auto lease=test_value(slots.acquire(prompt,"one",[](size_t){}));
  test_require(only.probes==0,"no speculative scan with only one destination");
  test_require(run(lease.session(),prompt).cached_tokens==3000,"scheduler still compares live and shared cost");
}

void cold_beats_short_live() {
  Recurrent first;
  std::vector<std::unique_ptr<ServeModel>> peers;
  peers.push_back(std::make_unique<Recurrent>());
  ResumeTiming timing{.token_ms=1,.local_ms=1,.shared_ms=1,.noise_ms=0.1,
                      .batch_width=8,.exact_ms=38,.selection_ms=46,.batch_setup_ms=100};
  SequenceSlots slots(first,peers,6000,[](int32_t){return false;},{},{},0,ResumePolicy::estimated_time,timing);
  std::vector<uint32_t> prompt(17,10);
  {
    auto seed=slots.control(0);
    run(seed->session(),std::span(prompt).first(1));
  }
  SessionTrace trace;
  SessionTrace::Scope scope(&trace);
  auto lease=test_value(slots.acquire(prompt,"batched",[](size_t){}));
  test_require(trace.predicted_cached==0 && trace.slot==1,"a cheaper cold destination beats a short live match");
  test_require(run(lease.session(),prompt).cached_tokens==0,"actual cold destination matches prediction");
}

void revalidation() {
  Recurrent first;
  std::vector<std::unique_ptr<ServeModel>> peers;
  auto second=std::make_unique<Recurrent>();
  auto* peer=second.get();
  peers.push_back(std::move(second));
  SequenceSlots slots(first,peers,6000,[](int32_t){return false;},{},{},0,ResumePolicy::longest_usable);
  std::vector<uint32_t> prompt(5000,10);
  {
    auto lease=slots.control(1);
    run(lease->session(),std::span(prompt).first(3000));
  }
  SessionTrace trace;
  SessionTrace::Scope scope(&trace);
  first.local=4200;
  {
    auto lease=test_value(slots.acquire(prompt,"evicted",[](size_t){}));
    test_require(trace.slot==0 && trace.predicted_cached==4200,"longer local checkpoint wins");
    first.local=0;
    test_require(run(lease.session(),prompt).cached_tokens==0,"evicted hint uses normal lookup");
  }
  {
    auto owner=slots.control(0);
    first.busy=true;
    peer->shared=4500;
    auto lease=test_value(slots.acquire(prompt,"shared",[](size_t){}));
    test_require(trace.slot==1 && trace.predicted_cached==4500 && run(lease.session(),prompt).cached_tokens==4500,"busy owner's published state remains usable");
    first.busy=false;
  }
  {
    auto owner=slots.control(0);
    peer->shared=4700;
    auto lease=test_value(slots.acquire(prompt,"expired",[](size_t){}));
    test_require(trace.predicted_cached==4700,"shared checkpoint beats a shorter live prefix");
    peer->shared=0;
    test_require(run(lease.session(),prompt).cached_tokens==0,"expired shared state is rechecked");
  }
  {
    auto lease=slots.control(1);
    test_value(lease->session().erase_slot());
    peer->local=4800;
  }
  first.local=3200;
  auto lease=test_value(slots.acquire(prompt,"erased",[](size_t){}));
  test_require(trace.slot==0,"erase suppresses the next automatic restore");
}
}
int main() {
  for(auto p:{ResumePolicy::token_match,ResumePolicy::longest_usable,ResumePolicy::estimated_time}) session_hint(p);
  observe();
  route(ResumePolicy::token_match,0);
  route(ResumePolicy::longest_usable,1);
  route(ResumePolicy::estimated_time,0);  // Missing calibration preserves the control.
  predicted(4.0,1);
  predicted(0.1,0);
  predicted(0.95,1);
  allocation_free_selection();
  single_destination();
  cold_beats_short_live();
  revalidation();
  for(auto p:{ResumePolicy::token_match,ResumePolicy::longest_usable,ResumePolicy::estimated_time}) summary_returns(p);
}
