#include "serve/scheduler.hpp"
#include "core/test_support.hpp"
#include <future>
#include <atomic>
#include <latch>

namespace zero::serve {
// Wait only for enqueueing, without sleeps or GPU/timing workloads.
struct SequenceSchedulerTest {
  static unsigned allowance(SequenceScheduler& scheduler) {return scheduler.burst_limit_;}
  static void queued(SequenceScheduler& scheduler,size_t count) {
    std::unique_lock lock(scheduler.mutex_);
    scheduler.ready_.wait(lock,[&]{return scheduler.pending_.size()==count;});
  }
};
}
using namespace zero;
using namespace zero::serve;
struct BatchModel:ServeModel {
  const void* group;unsigned& batches;bool fail=false,bad_count=false,shared=true;uint32_t last_cap=UINT32_MAX;
  BatchModel(const void* g,unsigned& count):group(g),batches(count) {}
  Status configure(const SamplingParams&) override{return {};}
  Status feed(std::span<const uint32_t>,size_t) override{return {};}
  Result<int32_t> select(std::span<const uint32_t> in) override{return int32_t(in[0]+100);}
  Status rewind(uint32_t) override{return {};}
  uint32_t draft_width() const override{return 7;}
  Result<std::vector<uint32_t>> draft(uint32_t token) override{return draft(token,7);}
  Result<std::vector<uint32_t>> draft(uint32_t token,uint32_t cap) override{last_cap=cap;return std::vector<uint32_t>(cap+1,token+100);}
  const void* batch_group() const override{return group;}
  Result<DecodeBatch> batch(std::span<const ModelStep> steps) override {
    ++batches;
    if(fail)return failure("batch failed",ErrorCode::validation,42);
    if(bad_count)return DecodeBatch{{},true};
    std::vector<std::vector<uint32_t>> out;
    for(const auto& step:steps) {
      test_require(step.maximum==3&&step.model->batch_group()==group,"share eight rows among compatible sequences");
      out.push_back({step.token+100});
    }
    return DecodeBatch{std::move(out),shared};
  }
};
void joint_calls() {
  for(unsigned failure:{0u,1u,2u,3u}) {
    SequenceScheduler scheduler;int group=0;unsigned batches=0;
    BatchModel a(&group,batches),b(&group,batches);a.fail=failure==1;a.bad_count=failure==2;a.shared=failure!=3;
    std::promise<void> release,entered;
    auto hold=std::async(std::launch::async,[&]{auto turn=scheduler.turn();entered.set_value();release.get_future().wait();});
    entered.get_future().wait();
    auto first=std::async(std::launch::async,[&]{return scheduler.execute({&a,1,7,true});});
    SequenceSchedulerTest::queued(scheduler,1);
    auto second=std::async(std::launch::async,[&]{return scheduler.execute({&b,2,7,true});});
    SequenceSchedulerTest::queued(scheduler,2);release.set_value();hold.get();
    auto left=first.get(),right=second.get();
    if(failure==1)test_require(!left&&!right&&left.error().native_code==42&&right.error().native_code==42,"wake all peers on a batch error");
    else if(failure==2)test_require(!left&&!right&&left.error().code==ErrorCode::internal&&right.error().code==ErrorCode::internal,"wake all peers when the backend returns the wrong count");
    else test_require(test_value(std::move(left))==std::vector<uint32_t>{101}&&test_value(std::move(right))==std::vector<uint32_t>{102},"deliver each peer its own output");
    const auto stats=scheduler.joint_stats();
    test_require(batches==1 && stats.batches==(failure?0u:1u) && stats.sequences==(failure?0u:2u),
                 "count only completed shared passes with valid results");
    scheduler.inactive(&a);scheduler.inactive(&b);
    test_require(test_value(scheduler.execute({&a,3,0,false}))==std::vector<uint32_t>{103},"a following scalar call recovers");
  }
}
void cancel_joint() {
  SequenceScheduler scheduler;
  unsigned batches=0;
  std::atomic<bool> wanted=true;
  struct Peer final : BatchModel {
    std::atomic<bool>& wanted;
    Peer(std::atomic<bool>& w,unsigned& calls):BatchModel(&w,calls),wanted(w) {}
    Result<DecodeBatch> batch(std::span<const ModelStep> steps) override {
      test_require(steps.size()==2,"both agents reached the joint pass");
      ++batches;
      wanted=false;
      return DecodeBatch{{{101},{102}},true};
    }
  } a(wanted,batches),b(wanted,batches);
  ScheduledModel left(a,scheduler),right(b,scheduler);
  auto stop=[](int32_t){return false;};
  Session first(left,16,stop),second(right,16,stop);
  std::latch ready(2),admit(1);
  const auto rendezvous=[&](bool cancellable) {
    return [&,cancellable,first_check=true]() mutable {
      if (first_check) {first_check=false;ready.count_down();admit.wait();}
      return !cancellable || wanted.load();
    };
  };
  SamplingParams params;
  params.max_tokens=1;
  const uint32_t token=1;
  std::vector<int32_t> out;
  auto request=std::async(std::launch::async,[&]{
    return first.run({&token,1},params,[](int32_t)->Result<bool>{return true;},rendezvous(false));
  });
  auto cancelled=std::async(std::launch::async,[&]{
    return second.run({&token,1},params,[&](int32_t id)->Result<bool>{out.push_back(id);return true;},
                      rendezvous(true));
  });
  ready.wait();
  {
    auto hold=scheduler.turn();
    admit.count_down();
    SequenceSchedulerTest::queued(scheduler,2);
  }
  auto kept=test_value(request.get());
  auto aborted=test_value(cancelled.get());
  test_require(batches==1 && kept.completion_tokens==1 && !kept.interrupted &&
               aborted.interrupted && !aborted.completion_tokens && out.empty(),"isolate cancellation after a joint pass");
  test_require(test_value(second.erase_slot())==1,"cancelled slot can be erased after draining");
}
void separate_groups_and_limits() {
  SequenceScheduler scheduler;unsigned batches=0;int ga=0,gb=0;
  BatchModel a(&ga,batches),b(&gb,batches);
  test_require(!scheduler.execute({nullptr,0,0,false}),"reject a null task before enqueueing");
  std::promise<void> release,entered;
  auto hold=std::async(std::launch::async,[&]{auto turn=scheduler.turn();entered.set_value();release.get_future().wait();});
  entered.get_future().wait();
  auto first=std::async(std::launch::async,[&]{return scheduler.execute({&a,1,0,false});});
  SequenceSchedulerTest::queued(scheduler,1);
  auto second=std::async(std::launch::async,[&]{return scheduler.execute({&b,2,0,false});});
  SequenceSchedulerTest::queued(scheduler,2);release.set_value();hold.get();
  test_require(test_value(first.get())==std::vector<uint32_t>{101}&&test_value(second.get())==std::vector<uint32_t>{102}&&batches==0,"incompatible groups take individual turns");
  for(uint32_t budget:{0u,1u,4u,8u}) {
    SequenceScheduler limited(budget);
    test_value(limited.execute({&a,1,7,true}));
    test_require(a.last_cap==(budget?budget-1:7),"an explicit row budget also limits a lone drafter");
    test_value(limited.execute({&a,1,0,true}));
    test_require(a.last_cap==0,"an explicit per-call zero draft cap is honored");
  }
}
void adaptive_prefill() {
  struct Reader:BatchModel {
    using BatchModel::BatchModel;
    std::vector<std::pair<size_t,size_t>> calls;
    size_t prefill_chunk() const override { return 1024; }
    uint32_t draft_width() const override {return 0;}
    Status feed(std::span<const uint32_t> input,size_t following) override {
      calls.emplace_back(input.size(),following);
      return {};
    }
  };
  unsigned batches=0;
  for (size_t cap:{0u,256u,512u}) {
    SequenceScheduler scheduler(0,cap);
    Reader a(&batches,batches),b(&batches,batches);
    ScheduledModel reader(a,scheduler),peer(b,scheduler);
    std::vector<uint32_t> input(2049,1);
    test_require(test_value(reader.feed_piece({input.data(),1024},1))==1024,"native turn without decode");
    a.calls.clear();
    const uint32_t token=1;
    test_value(peer.select({&token,1}));
    const auto width=cap?cap:1024;
    Session session(reader,4096,[](int32_t){return false;});
    SamplingParams params;
    params.max_tokens=1;
    auto generated=test_value(session.run(input,params,[](int32_t)->Result<bool>{return true;},[&] {
      if (a.calls.size()==1) {
        test_require(SequenceSchedulerTest::allowance(scheduler)==width/128,"decode budget scales with chunk");
        peer.inactive();
      }
      return true;
    }));
    test_require(generated.completion_tokens==1 && a.calls.size()==(cap?3u:2u) &&
                 a.calls.front()==std::pair{width,input.size()-width} && a.calls.back()==std::pair<size_t,size_t>{1024,1},
                 "finish the logical boundary and restore full width as the peer leaves");
    if (cap) test_require(a.calls[1]==std::pair<size_t,size_t>{1024-cap,1025},"preserve checkpoint spacing");
    test_require(SequenceSchedulerTest::allowance(scheduler)==8,"reset ordinary decode allowance");
    reader.inactive();
    test_value(peer.select({&token,1}));
    a.calls.clear();
    auto cancelled=test_value(session.erase_slot());
    (void)cancelled;
    auto aborted=test_value(session.run(input,params,[](int32_t)->Result<bool>{return true;},[&]{return a.calls.empty();}));
    test_require(aborted.interrupted && a.calls.size()==1 && a.calls.front().first==width,
                 "cancellation is visible at each scheduled slice");
    test_require(test_value(reader.feed_piece({input.data(),1024},SIZE_MAX))==width && a.calls.back().second==SIZE_MAX,
                 "keep the pre-message lookahead sentinel");
    peer.inactive();
  }
}
void interleave_layers() {
  struct Reader:BatchModel {
    using BatchModel::BatchModel;
    std::function<void()> pending;
    unsigned completed=0;
    size_t prefill_chunk() const override { return 1024; }
    Result<bool> feed_layers(std::span<const uint32_t> input,size_t following,
                             const std::function<void()>& yield) override {
      test_require(input.size()==1024 && following==1,"only complete intermediate graphs can yield");
      pending();
      yield();
      test_require(batches==1,"waiting siblings ran before the second half");
      ++completed;
      return true;
    }
  };
  for(bool fail:{false,true}) {
    unsigned batches=0;
    Reader a(&batches,batches);
    BatchModel b(&batches,batches),c(&batches,batches);
    b.fail=fail;
    SequenceScheduler scheduler(0,512);
    ScheduledModel reader(a,scheduler),peer(b,scheduler);
    std::vector<uint32_t> ids(1024,1);
    test_require(test_value(reader.feed_piece(ids,1))==1024 && !a.completed,"no midpoint for solo prefill");
    test_value(peer.select({ids.data(),1}));
    test_require(test_value(reader.feed_piece(std::span(ids).first(900),1))==512,"partial tail keeps slices");
    std::future<Result<std::vector<uint32_t>>> first,second;
    std::future<void> control;
    a.pending=[&] {
      control=std::async(std::launch::async,[&]{
        auto turn=scheduler.turn();
        test_require(a.completed==1,"control cannot see partially advanced state");
      });
      SequenceSchedulerTest::queued(scheduler,1);
      first=std::async(std::launch::async,[&]{return scheduler.execute({&b,1,7,true});});
      SequenceSchedulerTest::queued(scheduler,2);
      second=std::async(std::launch::async,[&]{return scheduler.execute({&c,2,7,true});});
      SequenceSchedulerTest::queued(scheduler,3);
    };
    test_require(test_value(reader.feed_piece(ids,1))==1024 && a.completed==1,"commit the whole graph once");
    auto left=first.get(),right=second.get();
    test_require(bool(left)==!fail && bool(right)==!fail,"return each peer's result independently of prefill");
    control.get();
    scheduler.inactive(&b);
    scheduler.inactive(&c);
    test_require(test_value(reader.feed_piece(ids,1))==1024 && a.completed==1,"restore ordinary solo submission");
    test_value(peer.select({ids.data(),1}));
    bool wanted=true;
    a.pending=[&]{wanted=false;};
    ids.push_back(1);
    Session session(reader,2048,[](int32_t){return false;});
    auto aborted=test_value(session.run(ids,{},[](int32_t)->Result<bool>{return true;},[&]{return wanted;}));
    test_require(aborted.interrupted && !aborted.completion_tokens && a.completed==2,
                 "drain the second half before reporting cancellation without emitting a token");
    test_require(test_value(session.erase_slot())==1024,"cancelled graph can be reset after it drains");
  }
}
void independent_prefill() {
  for (unsigned mode:{0u,1u,2u,3u,4u,5u}) {
    SequenceScheduler scheduler(0,512);
    unsigned calls=0;
    struct Prompt final:BatchModel {
      using BatchModel::BatchModel;
      size_t solo=0;
      Status feed(std::span<const uint32_t> p,size_t) override {solo+=p.size();return {};}
      Result<bool> feed_pair(ServeModel& peer,std::span<const uint32_t> a,std::span<const uint32_t> b) override {
        test_require(&peer!=this && a.size()==64 && b.size()==32 && a.front()==19 && b.front()==42,
                     "independent prompt boundaries and order");
        ++batches;
        if (fail) return failure("prefill failed",ErrorCode::validation,42);
        return shared;
      }
    } a(&scheduler,calls),b(mode==3?static_cast<void*>(&calls):&scheduler,calls);
    a.shared=mode!=1;a.fail=mode==2;
    ScheduledModel first(a,scheduler),second(b,scheduler);
    std::vector<uint32_t> x(64,19),y(32,42);
    BatchModel decoder(&scheduler,calls);
    if (mode==4) test_require(bool(scheduler.execute({&decoder,1,0,false})),"activate sibling decoder");
    std::future<Result<size_t>> left,right;
    {
      auto hold=scheduler.turn();
      left=std::async(std::launch::async,[&]{return first.feed_piece(x,1);});
      SequenceSchedulerTest::queued(scheduler,1);
      right=std::async(std::launch::async,[&]{return second.feed_piece(y,mode==5?0:1);});
      SequenceSchedulerTest::queued(scheduler,2);
    }
    auto l=left.get(),r=right.get();
    if (mode==2) test_require(!l && !r && l.error().native_code==42 && r.error().native_code==42,
                              "a failed shared prefill wakes both requests without replay");
    else test_require(test_value(std::move(l))==64 && test_value(std::move(r))==32,"return private progress");
    const auto stats=scheduler.joint_stats();
    test_require(calls==(mode<3) && stats.prefill_batches==(mode==0) && stats.prefill_rows==(mode==0?96:0),
                 "only eligible prompts share a pass and only successes count");
    test_require(a.solo+b.solo==((mode==0 || mode==2)?0:96),"each declined prompt runs once");
    test_require(test_value(first.feed_piece(x,1))==64,"single prefill still makes progress");
  }
}
int main() {
  interleave_layers();
  adaptive_prefill();
  joint_calls();
  independent_prefill();
  cancel_joint();
  separate_groups_and_limits();
  using Work=SequenceScheduler::Work;
  for (bool exhausted:{false,true}) {
    SequenceScheduler scheduler;
    if (exhausted) for(unsigned i=0;i<7;++i) {auto turn=scheduler.turn();}
    std::promise<void> release,entered;
    auto held=std::async(std::launch::async,[&]{
      auto turn=scheduler.turn();entered.set_value();release.get_future().wait();
    });
    entered.get_future().wait();
    std::vector<char> order;
    auto prefill=std::async(std::launch::async,[&]{auto turn=scheduler.turn(Work::prefill);order.push_back('p');});
    SequenceSchedulerTest::queued(scheduler,1);
    auto decode=std::async(std::launch::async,[&]{auto turn=scheduler.turn();order.push_back('d');});
    SequenceSchedulerTest::queued(scheduler,2);
    release.set_value();held.get();prefill.get();decode.get();
    test_require(order==(exhausted?std::vector<char>{'p','d'}:std::vector<char>{'d','p'}),
        "decode priority must yield to prefill when its bounded budget is exhausted");
  }
}
