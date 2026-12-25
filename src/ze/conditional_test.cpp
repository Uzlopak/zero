#include "core/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <array>
#include <chrono>
#include <thread>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: ze_conditional_test route_log.bin");
  auto ctx=test_value(ZeContext::create());
  auto module=test_value(ZeModule::load(*ctx,argv[1]));
  auto copy=test_value(module.kernel("route_log"));
  auto hit=test_value(ZeBuffer::create(*ctx,4,ZeMemory::device));
  auto input=test_value(ZeBuffer::create(*ctx,16));
  auto reply=test_value(ZeBuffer::create(*ctx,4));
  auto output=test_value(ZeBuffer::create(*ctx,16));
  auto ordinary=test_value(ZeBatch::create(*ctx,1));
  test_require(!ordinary.on_miss(hit,[]{return Status{};}),"ordinary list accepted a jump");
  auto batch=test_value(ZeBatch::create(*ctx,8,true));
  auto short_word=test_value(ZeBuffer::view(hit,0,3));
  test_require(!batch.on_miss(short_word,[]{return Status{};}),"short predicate accepted");
  std::vector<uint32_t> calls;
  bool fail=false;
  for (uint32_t i=0;i<4;i++) {
    test_ok(batch.add("predicate",copy,{1,1,1},{128,1,1},
                      {ZeArg(input,i*4),hit,ZeArg::u32(1),ZeArg::u32(0)}));
    test_require(!batch.on_miss(hit,{}),"empty service accepted");
    test_ok(batch.on_miss(hit,[&,i]()->Status {
      calls.push_back(i);
      if (fail && i==1) return failure("read failed",ErrorCode::io);
      *reply.data<uint32_t>()=i+1;
      return {};
    }));
    if (i==1) test_ok(batch.hold());
    test_ok(batch.add("consume",copy,{1,1,1},{128,1,1},
                      {reply,output,ZeArg::u32(1),ZeArg::u32(i)}));
  }
  test_ok(batch.prepare());
  test_require(!ZeBatch::run_all({&batch,1}),"grouped submission accepted conditional work");
  auto run=[&](std::array<uint32_t,4> pattern,bool profile) {
    std::ranges::copy(pattern,input.data<uint32_t>());
    std::fill_n(output.data<uint32_t>(),4,0u);
    *reply.data<uint32_t>()=0;
    calls.clear();
    return batch.run(profile);
  };
  for (bool profile:{false,true}) {
    test_ok(run({1,1,1,1},profile));
    test_require(calls.empty(),"hit requested service");
    test_ok(run({0,1,0,0},profile));
    test_require(calls==std::vector<uint32_t>{0,2,3},"incorrect service order");
    test_require(std::ranges::equal(std::span(output.data<uint32_t>(),4),std::array{1u,1u,3u,4u}),
                 "consumer skipped or stale response");
    if (profile) test_require(test_value(batch.timings()).dispatch_ms.size()==8,"profile incomplete");
    fail=true;
    auto result=run({0,0,0,0},profile);
    test_require(!result && result.error().code==ErrorCode::io && calls==std::vector<uint32_t>{0,1},
                 "failed service did not abort list");
    test_require(std::ranges::equal(std::span(output.data<uint32_t>(),4),std::array{1u,0u,0u,0u}),
                 "failed service consumed invalid data");
    fail=false;
    test_ok(run({0,0,0,0},profile));
    test_require(calls==std::vector<uint32_t>{0,1,2,3},"failed service prevented replay");
  }
  // A service that changes GPU mappings needs a drained queue. Continue after
  // its request exactly once, including across a hold and several pauses.
  auto growing=test_value(ZeBatch::create(*ctx,8,true));
  bool idle=false;
  for (uint32_t i=0;i<4;i++) {
    test_ok(growing.add("predicate",copy,{1,1,1},{128,1,1},
                        {ZeArg(input,i*4),hit,ZeArg::u32(1),ZeArg::u32(0)}));
    test_ok(growing.on_miss(hit,[&,i]()->Status {
      calls.push_back(i);
      if (fail && i==2) return failure("growth failed");
      *reply.data<uint32_t>()=i+1;
      return {};
    },[&,i]{return idle && i!=1;}));
    if (i==1) test_ok(growing.hold());
    test_ok(growing.add("consume",copy,{1,1,1},{128,1,1},
                        {reply,output,ZeArg::u32(1),ZeArg::u32(i)}));
  }
  test_ok(growing.prepare());
  for (bool profile:{false,true}) for (bool pause:{true,false}) {
    idle=pause;
    std::ranges::copy(std::array{0u,0u,0u,1u},input.data<uint32_t>());
    calls.clear(); fail=true;
    std::fill_n(output.data<uint32_t>(),4,0u);
    test_require(!growing.run(profile) && calls==std::vector<uint32_t>{0,1,2} &&
                 !output.data<uint32_t>()[2],"failed growth ran consumers");
    calls.clear(); fail=false;
    test_ok(growing.run(profile));
    test_require(calls==std::vector<uint32_t>{0,1,2} &&
                 std::ranges::equal(std::span(output.data<uint32_t>(),4),std::array{1u,2u,3u,3u}),
                 "incorrect resume after growth");
    if (profile) test_require(test_value(growing.timings()).dispatch_ms.size()==8,"missing resumed timestamps");
  }
  // A failure in the first segment must also skip later segments in the same submission.
  auto many=test_value(ZeBatch::create(*ctx,4096,true));
  for (uint32_t i=0;i<48;i++) {
    for (uint32_t j=0;j<4;j++)
      test_ok(many.add("predicate",copy,{1,1,1},{128,1,1},{input,hit,ZeArg::u32(1),ZeArg::u32(0)}));
    test_ok(many.on_miss(hit,[&,i]()->Status {
      calls.push_back(i);
      if (fail && i==1) return failure("abort");
      return {};
    }));
  }
  test_ok(many.prepare());
  for (bool profile:{false,true}) {
    calls.clear();
    fail=true;
    test_require(!many.run(profile) && calls==std::vector<uint32_t>{0,1},"abort crossed a list boundary");
    calls.clear();
    fail=false;
    test_ok(many.run(profile));
    test_require(calls.size()==48 && calls.back()==47,"missing request across list boundary");
    calls.clear();
    *input.data<uint32_t>()=1;
    test_ok(many.run(profile));
    test_require(calls.empty(),"hit requested service across list boundary");
    *input.data<uint32_t>()=0;
  }
  // Work recorded between a request and its wait runs while the service does, and work after a miss is
  // jumped over on a hit. The service sleeps, so the GPU's timestamps tell which side of it a dispatch ran.
  auto seven=test_value(ZeBuffer::create(*ctx,4));
  auto progress=test_value(ZeBuffer::create(*ctx,4));
  *seven.data<uint32_t>()=7;
  auto both=test_value(ZeBatch::create(*ctx,8,true));
  test_require(!ordinary.if_missed(hit,[]{return Status{};}),"ordinary list accepted a skip");
  test_ok(both.add("predicate",copy,{1,1,1},{128,1,1},{input,hit,ZeArg::u32(1),ZeArg::u32(0)}));
  bool drain=false;
  constexpr auto read_time=std::chrono::milliseconds(100);
  test_ok(both.on_miss(hit,[&]()->Status {
    calls.push_back(0);
    if (fail) return failure("read failed",ErrorCode::io);
    std::this_thread::sleep_for(read_time);
    *reply.data<uint32_t>()=5;
    return {};
  },[&]{return drain;},[&]{
    return both.add("during",copy,{1,1,1},{128,1,1},{seven,progress,ZeArg::u32(1),ZeArg::u32(0)});
  }));
  test_ok(both.if_missed(hit,[&]{
    return both.add("after",copy,{1,1,1},{128,1,1},{reply,output,ZeArg::u32(1),ZeArg::u32(0)});
  }));
  test_ok(both.add("always",copy,{1,1,1},{128,1,1},{progress,output,ZeArg::u32(1),ZeArg::u32(1)}));
  test_ok(both.prepare());
  for (bool profile:{false,true}) for (bool pause:{false,true}) for (uint32_t cached:{1u,0u,1u}) {
    drain=pause;
    *input.data<uint32_t>()=cached;
    *progress.data<uint32_t>()=0;
    *reply.data<uint32_t>()=0;
    std::fill_n(output.data<uint32_t>(),4,0u);
    calls.clear(); fail=false;
    test_ok(both.run(profile));
    test_require(calls.size()==(cached?0u:1u),"wrong requests around overlapped work");
    test_require(output.data<uint32_t>()[1]==7,"a dispatch around the skip was lost");
    test_require(output.data<uint32_t>()[0]==(cached?0u:5u),"the work after a miss ran on the wrong side");
    if (profile) {
      const auto times=test_value(both.timings());
      test_require(times.dispatch_ms.size()==4 && (times.dispatch_ms[2]>0)==!cached,"wrong timing of skipped work");
      test_require(times.dispatch_start_ms[1]<50,"the dispatch before the wait did not run beside the service");
      // The sleep is timed by the host's clock and the start by the GPU's, which can read some tenths of a
      // millisecond short of it. Work that did not wait starts within a few milliseconds.
      test_require(cached || times.dispatch_start_ms[2]>=0.99*double(read_time.count()),"missed work did not wait");
      test_require(test_value(both.counters()).size()==4,"counters of skipped work failed");
    }
  }
  // A failed service skips the work after the miss, and the next run is whole again.
  drain=false; fail=true;
  *input.data<uint32_t>()=0;
  std::fill_n(output.data<uint32_t>(),4,0u);
  test_require(!both.run() && !output.data<uint32_t>()[0],"failed service ran the work after the miss");
  fail=false;
  *progress.data<uint32_t>()=0;
  test_ok(both.run());
  test_require(output.data<uint32_t>()[0]==5,"failed service prevented the next run");
  // Branches do not nest: the request and its wait are one block.
  auto nested=test_value(ZeBatch::create(*ctx,8,true));
  test_require(!nested.on_miss(hit,[]{return Status{};},{},[&]{return nested.on_miss(hit,[]{return Status{};});}),
               "a request inside a request was accepted");
  *input.data<uint32_t>()=0;
  calls.clear();
  // Destruction must release a pending GPU wait without invoking a callback.
  test_ok(batch.start());
  batch=std::move(ordinary);
  test_require(calls.empty(),"destroying a pending batch invoked a callback");
}
