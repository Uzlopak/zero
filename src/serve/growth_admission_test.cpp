#include "serve/sequences.hpp"
#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"
#include <atomic>
#include <barrier>
#include <future>
#include <semaphore>

namespace {
using namespace zero;
using namespace zero::serve;
struct Model final:ServeModel {
  GrowthGuard* claim=nullptr;
  std::atomic<size_t>* free=nullptr;
  size_t reclaim=0,backing=0;
  size_t idle=0,trims=0;
  bool fail_trim=false;
  bool impossible=false;
  Status configure(const SamplingParams&) override {return {};}
  Status feed(std::span<const uint32_t>,size_t) override {return {};}
  Result<int32_t> select(std::span<const uint32_t>) override {return 1;}
  Status rewind(uint32_t) override {return {};}
  Result<std::optional<GrowthTrace>> predict_growth(std::span<const uint32_t> p) const override {
    GrowthTrace trace;
    trace.step={p.size()+1,p.front()-std::min<size_t>(backing,p.front())};
    trace.window={p.size()+32,impossible?SIZE_MAX:p.back()};
    return trace;
  }
  void bind_growth(GrowthGuard* guard) override {claim=guard;}
  Result<size_t> trim_idle() override {
    test_require(!claim,"never touch another request's allocation");
    ++trims;
    if (fail_trim) return failure("injected idle trim failure");
    if (idle) *free+=idle;
    return std::exchange(idle,0);
  }
  bool reclaim_growth() override {
    if (!reclaim) return false;
    const size_t n=std::min<size_t>(10,reclaim);
    *free+=n;
    reclaim-=n;
    return true;
  }
};
struct Fixture {
  std::atomic<size_t> free{100};
  Model first;
  std::vector<std::unique_ptr<ServeModel>> peers;
  std::unique_ptr<SequenceSlots> slots;
  explicit Fixture(size_t window=1) {
    first.free=&free;
    for (int i=0;i<2;++i) {
      auto peer=std::make_unique<Model>();
      peer->free=&free;
      peers.push_back(std::move(peer));
    }
    PromptCache cache;
    cache.growth_window=window;
    slots=std::make_unique<SequenceSlots>(first,peers,128,[](int32_t){return false;},cache,MessageStarts{},
      0,ResumePolicy::token_match,std::nullopt,[&]()->Result<size_t>{return free.load();});
  }
  static void never(size_t) { test_require(false,"unexpected waiting"); }
};
void limits() {
  for (uint32_t n:{99u,100u,101u}) {
    Fixture f;
    const uint32_t prompt[]={n,120};
    {
      auto lease=f.slots->acquire(prompt,"limit",Fixture::never);
      if (n>100) {
        test_require(!lease && lease.error().message.contains("1 bytes") && !f.first.claim,"permanent shortfall");
      } else {
        test_require(lease && f.first.claim && f.slots->reserved_growth()==n,"first window claim");
        f.free-=50;
        test_ok(f.first.claim->consume(50));
        test_require(f.slots->reserved_growth()==n-50,"committed bytes leave the live budget");
        test_require(!f.first.claim->resize(51) && f.slots->reserved_growth()==n-50,"failed renewal leaves protection");
      }
    }
    test_require(!f.first.claim && !f.slots->reserved_growth(),"release after owner finishes");
  }
  Fixture f(32);
  const uint32_t prompt[]={40,110};
  f.first.reclaim=20;
  auto lease=test_value(f.slots->acquire(prompt,"reclaim",Fixture::never));
  test_require(f.slots->reserved_growth()==110 && f.first.reclaim==10,"reclaim then recalculate the longer window");
}
void idle_pressure() {
  Fixture f;
  auto active=f.slots->control(0);
  test_require(active.has_value(),"hold another slot");
  auto& idle=static_cast<Model&>(*f.peers.front());
  idle.idle=12;
  const uint32_t prompt[]={110};
  {
    auto lease=test_value(f.slots->acquire(prompt,"pressure",Fixture::never));
    test_require(!f.first.trims && idle.trims==1 && f.slots->reserved_growth()==110,
                 "recompute after pressure releases idle capacity");
  }
  f.free=100;
  idle.fail_trim=true;
  auto result=f.slots->acquire(prompt,"failure",Fixture::never);
  test_require(!result && result.error().message=="injected idle trim failure" &&
               f.slots->control(1).has_value(),"failed trim releases its temporary slot claim");
}
void alternate() {
  Fixture f;
  static_cast<Model&>(*f.peers.front()).backing=20;
  const uint32_t prompt[]={115};
  auto lease=test_value(f.slots->acquire(prompt,"reuse",Fixture::never));
  test_require(!f.first.claim && !f.first.trims && f.slots->reserved_growth()==95,
               "prefer reusable backing before trimming idle slots");
}
void newly_idle() {
  Fixture f;
  const uint32_t first[]={40},next[]={70};
  auto owner=test_value(f.slots->acquire_while(first,"owner",Fixture::never,nullptr,{}));
  auto lease=f.slots->acquire(next,"waiter",[&](size_t) {
    // The owner used its reservation while the head was waiting. After
    // it releases its slot, some old mappings are now safe to trim.
    f.free-=40;
    f.first.idle=12;
    owner.reset();
  });
  test_require(lease && f.first.trims==1 && f.slots->reserved_growth()==70,
               "retry visits a newly idle slot before reporting a shortfall");
}
void competing() {
  GrowthReservations ledger([]()->Result<size_t>{return 100;});
  std::barrier start(3);
  auto race=[&](size_t i) {
    start.arrive_and_wait();
    return test_value(ledger.reserve(i,60));
  };
  auto a=std::async(std::launch::async,race,0);
  auto b=std::async(std::launch::async,race,1);
  start.arrive_and_wait();
  auto first=a.get(),second=b.get();
  auto& blocked=first.claim?second:first;
  test_require(ledger.usage().reserved==60 && !blocked.claim && blocked.shortfall==20 &&
               blocked.availability==GrowthReservations::Availability::temporarily_blocked,
               "two live samples cannot promise the same bytes");
  auto extra=test_value(ledger.reserve(2,40));
  test_require(extra.claim && !extra.claim->resize(41) && ledger.usage().reserved==100,
               "an active renewal respects sibling protection");
}
void http_retry() {
  auto engine=fake_engine(512);
  auto model=std::make_unique<Model>();
  auto& memory=*model;
  memory.impossible=true;
  engine.model=std::move(model);
  engine.cache.growth_window=32;
  engine.encode_text=engine.tokenize;
  ServeApi api(std::move(engine),{});
  auto send=[&] {
    ApiTestResponse response;
    api.handle({"POST","/v1/completions","","application/json","localhost",
                R"({"prompt":"abc","max_tokens":1})"},response);
    return response;
  };
  auto rejected=send();
  test_require(rejected.status==503 && rejected.body.contains("admission short by") && !memory.claim,
               "an impossible request returns an HTTP shortfall without leasing a slot");
  memory.impossible=false;
  test_require(send().status==200 && !memory.claim,"retry succeeds and releases the HTTP claim");
}
void queued() {
  Fixture f;
  const uint32_t active[]={40},head[]={70},next[]={60};
  auto owner=test_value(f.slots->acquire(active,"owner",Fixture::never));
  std::binary_semaphore blocked(0),behind(0);
  std::atomic<bool> wanted=true;
  auto a=std::async(std::launch::async,[&]{
    return test_value(f.slots->acquire_while(head,"head",[&](size_t n){
      test_require(n==1,"queue head");blocked.release();
    },nullptr,[&]{return wanted.load();})).has_value();
  });
  blocked.acquire();
  {
    auto spare=f.slots->control(1);
    test_require(spare.has_value(),"blocked owner leaves the slot free");
    test_ok(spare->model().rewind(0));
  }
  auto b=std::async(std::launch::async,[&]{
    return test_value(f.slots->acquire(next,"next",[&](size_t n){
      test_require(n==2,"no skipping a memory waiter");behind.release();
    }));
  });
  behind.acquire();
  wanted=false;
  test_require(!a.get(),"cancel head");
  {
    auto second=b.get();
    test_require(f.slots->reserved_growth()==100 && f.slots->queue_json()=="[]","next request admitted at exact fit");
  }
  test_require(f.slots->reserved_growth()==40,"release only the second owner");
  std::binary_semaphore wait(0);
  auto c=std::async(std::launch::async,[&]{
    return test_value(f.slots->acquire(head,"retry",[&](size_t){wait.release();}));
  });
  wait.acquire();
  test_ok(f.first.claim->resize(30));
  auto third=c.get();
  test_require(f.slots->reserved_growth()==100,"shrink wakes head while owner still running");
}
}
int main(){ limits();idle_pressure();alternate();newly_idle();competing();http_retry();queued(); }
