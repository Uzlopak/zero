#include "serve/sequences.hpp"
#include "serve/session_trace.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <semaphore>
#include <thread>

namespace {
using namespace zero;
using namespace zero::serve;
using Tokens=std::vector<uint32_t>;
struct Shared {
  Tokens saved;
  std::vector<size_t> captures;
  bool skip=false,fail=false;
};
struct Model final:ServeModel {
  Shared& state;
  Tokens tokens;
  explicit Model(Shared& group):state(group) {}
  const void* prefill_group() const override { return &state; }
  size_t prefill_chunk() const override {return 1024;}
  Status configure(const SamplingParams&) override {return {};}
  Status feed(std::span<const uint32_t> part,size_t) override {
    tokens.insert(tokens.end(),part.begin(),part.end());
    return {};
  }
  Result<int32_t> select(std::span<const uint32_t> part) override {
    ZERO_CHECK(feed(part,0));
    return 7;
  }
  Status rewind(uint32_t n) override {
    if (n && n!=tokens.size()) return failure("cannot rewind");
    tokens.resize(n);
    return {};
  }
  Status checkpoint(bool) override {
    if(state.fail) return failure("capture failed");
    state.captures.push_back(tokens.size());
    if(!state.skip) state.saved=tokens;
    return {};
  }
  Result<size_t> restore_checkpoint(std::span<const uint32_t> input,size_t beyond) override {
    if (state.saved.size()<=beyond || state.saved.size()>=input.size() ||
        !std::ranges::equal(state.saved,input.first(state.saved.size()))) return 0;
    tokens=state.saved;
    return tokens.size();
  }
};
const auto emit=[](int32_t)->Result<bool>{return false;};
struct Group {
  Shared state,other;
  Model first{state};
  std::vector<std::unique_ptr<ServeModel>> peers;
  std::unique_ptr<SequenceSlots> slots;
  explicit Group(bool compatible=true,size_t timeout=120000) {
    for(int i=1;i<4;++i) peers.push_back(std::make_unique<Model>(compatible?state:other));
    PromptCache policy;
    test_require(policy.share_prefill,"eligible server requests share cold prefill by default");
    policy.prefill_wait_ms=timeout;
    slots=std::make_unique<SequenceSlots>(first,peers,32768,[](int32_t){return false;},policy,MessageStarts{});
  }
};

void siblings() {
  Group g;
  Tokens parent(30016,42);
  auto producer=test_value(g.slots->acquire(parent,"first",[](size_t){test_require(false,"lone producer never waits");}));
  std::counting_semaphore<3> queued(0),admitted(0);
  std::vector<std::jthread> followers;
  for(uint32_t i=1;i<=3;++i) {
    followers.emplace_back([&,i]{
      Tokens child(30016,42);
      child[30000]=i;
      auto lease=test_value(g.slots->acquire(child,std::to_string(i),[&](size_t){queued.release();}));
      auto result=test_value(lease.session().run(child,{},emit));
      test_require(result.cached_tokens==30000,"every sibling restores exactly the shared prefix");
      admitted.release();
    });
    queued.acquire();
  }
  test_require(g.slots->control(1).has_value(),"a waiting follower holds no slot");
  const auto status=producer.session().run(parent,{},[&](int32_t)->Result<bool>{
    for (int i=0;i<3;++i) test_require(admitted.try_acquire_for(std::chrono::seconds(3)),
                                      "followers can finish during producer generation");
    return false;
  });
  test_require(bool(status) && g.state.captures==std::vector<size_t>{8192,16384,24576,30000},"one shared capture alongside periodic checkpoints");
}

enum class Outcome { cancel,fail,skip,timeout,abandon };
void fallback(Outcome mode) {
  Group g(true,mode==Outcome::timeout?1:120000);
  Tokens prompt(336,1),child=prompt;
  child[320]=2;
  std::binary_semaphore waiting(0),finished(0);
  std::jthread follower;
  {
    auto parent=test_value(g.slots->acquire(prompt,"producer",[](size_t){}));
    follower=std::jthread([&]{
      auto lease=test_value(g.slots->acquire(child,"child",[&](size_t){waiting.release();}));
      finished.release();
    });
    waiting.acquire();
    if (mode==Outcome::timeout) {
      test_require(finished.try_acquire_for(std::chrono::seconds(3)),"timeout retries while producer is blocked");
      return;
    }
    if (mode!=Outcome::abandon) {
      g.state.fail=mode==Outcome::fail;
      g.state.skip=mode==Outcome::skip;
      auto result=parent.session().run(prompt,{},emit,[&]{return mode!=Outcome::cancel;});
      test_require(bool(result)!=g.state.fail,"capture errors reach the producer");
      test_require(finished.try_acquire_for(std::chrono::seconds(3)),"release immediately on cancellation, skip or failure");
      return;
    }
  }
  test_require(finished.try_acquire_for(std::chrono::seconds(3)),"unused producer lease releases followers");
}

void queued_together() {
  Group g;
  Tokens prompt(336,1),child=prompt;
  child[320]=2;
  auto zero=g.slots->control(0),one=g.slots->control(1),two=g.slots->control(2),three=g.slots->control(3);
  std::binary_semaphore waiting(0),admitted(0),resume(0);
  std::jthread producer([&]{
    auto lease=test_value(g.slots->acquire(prompt,"producer",[&](size_t n){test_require(n==1,"first in line");waiting.release();}));
    admitted.release();
    resume.acquire();
    test_value(lease.session().run(prompt,{},emit));
  });
  waiting.acquire();
  std::jthread follower([&]{
    auto lease=test_value(g.slots->acquire(child,"child",[&](size_t n){test_require(n==2,"second in line");waiting.release();}));
    const auto result=test_value(lease.session().run(child,{},emit));
    test_require(result.cached_tokens==320,"queued sibling joins the first admitted producer");
  });
  waiting.acquire();
  zero.reset();
  admitted.acquire();
  one.reset();
  resume.release();
}

void late_request() {
  Group g;
  Tokens prompt(1400,1),child=prompt;
  child[320]=2;
  auto parent=test_value(g.slots->acquire(prompt,"producer",[](size_t){}));
  bool late=false;
  test_value(parent.session().run(prompt,{},emit,{},[&](const Generation&,uint32_t at) {
    if (at==1024) {
      auto lease=test_value(g.slots->acquire(child,"late",[](size_t){test_require(false,"do not wait for a passed boundary");}));
      late=true;
    }
    return true;
  }));
  test_require(late && g.state.captures==std::vector<size_t>{1399},"no retroactive capture from later state");
}

void exclusions() {
  for (bool compatible:{false,true}) {
    Group g(compatible);
    Tokens prompt(336,1),other=prompt;
    other[compatible?31:320]=2;
    auto first=test_value(g.slots->acquire(prompt,"first",[](size_t){}));
    auto second=test_value(g.slots->acquire(other,"second",[](size_t){test_require(false,"short or incompatible prefixes run independently");}));
  }
  Group g;
  Tokens prompt(336,1);
  auto first=test_value(g.slots->acquire(prompt,"first",[](size_t){}));
  bool cancelled=false;
  auto child=prompt; child[320]=9;
  auto second=test_value(g.slots->acquire_while(child,"second",[&](size_t){cancelled=true;},nullptr,[&]{return !cancelled;}));
  test_require(!second && g.slots->queue_json()=="[]","cancelled follower removes its prompt without admission");
  test_value(first.session().run(prompt,{},emit));
  test_require(g.state.captures==std::vector<size_t>{335},"last cancellation withdraws an unissued split");
}
}
int main() {
  siblings();
  queued_together();
  late_request();
  for(auto mode:{Outcome::cancel,Outcome::fail,Outcome::skip,Outcome::timeout,Outcome::abandon}) fallback(mode);
  exclusions();
}
