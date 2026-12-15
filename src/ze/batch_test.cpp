// Native modules and recorded dispatch batches, run against shaders/common/add (c = a + b).
// argv[1] is the assembled module.
#include "ze/batch.hpp"
#include "ze/buffer.hpp"
#include "ze/context.hpp"
#include "ze/module.hpp"
#include "core/dispatch_trace.hpp"
#include "core/test_support.hpp"
#include <cmath>
#include <cstring>

namespace {
using namespace zero;
constexpr uint32_t kCount=64;
float* floats(ZeBuffer& buffer) { return buffer.data<float>(); }
void fill(ZeBuffer& buffer, float first, float step) {
  for (uint32_t i=0;i<kCount;++i) floats(buffer)[i]=first+step*float(i);
}
}

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: ze_batch_test add.bin");
  auto ctx=test_value(ZeContext::create());

  const auto missing=ZeModule::load(*ctx,"/nonexistent/module.bin");
  test_require(!missing && missing.error().code==ErrorCode::io,"a missing module file must be an I/O error");
  auto module=test_value(ZeModule::load(*ctx,argv[1]));
  const auto unknown=module.kernel("no_such_kernel");
  test_require(!unknown && unknown.error().code==ErrorCode::invalid_argument,"unknown kernel was found");
  auto add=test_value(module.kernel("add"));
  test_require(add.info().name=="add" && add.info().spill_bytes==0,"kernel metadata is wrong or the kernel spills");
  test_require(add.info().required_subgroup_size==8,"add must be pinned to subgroup size 8");

  auto a=test_value(ZeBuffer::create(*ctx,kCount*4)), b=test_value(ZeBuffer::create(*ctx,kCount*4)),
       c=test_value(ZeBuffer::create(*ctx,kCount*4)), d=test_value(ZeBuffer::create(*ctx,kCount*4)),
       e=test_value(ZeBuffer::create(*ctx,kCount*4));
  fill(a,0.f,1.f); fill(b,10.f,0.f);
  for (uint32_t i=0;i<kCount;++i) floats(e)[i]=-1.f;

  auto batch=test_value(ZeBatch::create(*ctx,8));
  const std::array<uint32_t,3> grid{kCount/8,1,1}, group{8,1,1};
  test_ok(batch.add("c=a+b",add,grid,group,{a,b,c}));
  test_ok(batch.add("d=c+b",add,grid,group,{c,b,d}));  // reads what the first dispatch wrote
  const auto few=batch.add("bad",add,grid,group,{a,b});
  test_require(!few && few.error().code==ErrorCode::invalid_argument,"too few kernel arguments were accepted");
  const auto early=batch.run();
  test_require(!early,"run() before prepare() must fail");

  // The third dispatch is gated, so the host decides between submissions whether it runs.
  auto gate=test_value(ZeGate::create(*ctx));
  batch.set_gate(&gate);
  test_ok(batch.add("e=a+b gated",add,grid,group,{a,b,e}));
  batch.set_gate(nullptr);
  test_ok(batch.prepare());
  const auto late=batch.add("late",add,grid,group,{a,b,c});
  test_require(!late,"add() after prepare() must fail");

  test_ok(gate.close());
  test_ok(batch.run(true));
  for (uint32_t i=0;i<kCount;++i) {
    test_require(floats(c)[i]==float(i)+10.f,"c=a+b is wrong");
    test_require(floats(d)[i]==float(i)+20.f,"d=c+b is wrong: the barrier between dispatches did not order them");
    test_require(floats(e)[i]==-1.f,"a closed gate must skip the gated dispatch");
  }
  {
    // A traced submission carries each dispatch's launch configuration.
    DispatchTrace trace;
    test_ok(batch.run(true));
    const auto graph=trace.mermaid("test",1,0.0);
    test_require(graph.find("grid=(8,1,1) block=(8,1,1) threads=8<br/>smem=0B | regs=128 | sg=8 | occ=")!=std::string::npos,graph);
  }
  const auto times=test_value(batch.timings());
  test_require(times.dispatch_ms.size()==3,"one timing per dispatch");
  test_require(times.dispatch_ms[0]>=0.0 && times.dispatch_ms[1]>=0.0 && times.total_ms>0.0,"timings are not positive");

  // Weight bytes per dispatch: the sizes of the tagged buffers among its arguments, or what reads() says;
  // none for a dispatch that was skipped.
  test_require(times.dispatch_weight_bytes.size()==3 && !times.dispatch_weight_bytes[0],"untagged buffers count");
  auto weights=test_value(ZeBuffer::create(*ctx,kCount*4));
  weights.mark_weights();
  {
    auto invalid=test_value(ZeBatch::create(*ctx,1));
    test_require(!invalid.add("oversized read",add,grid,group,{ZeArg(weights).reads(weights.size()+1),b,c}),
                 "a contiguous read past the weight buffer was accepted");
  }
  auto counted=test_value(ZeBatch::create(*ctx,3));
  test_ok(counted.add("whole",add,grid,group,{weights,b,c}));
  test_ok(counted.add("part",add,grid,group,{ZeArg(weights).reads(16),b,c}));
  counted.set_gate(&gate);
  test_ok(counted.add("skipped",add,grid,group,{weights,b,e}));
  counted.set_gate(nullptr);
  test_ok(counted.prepare());
  test_ok(gate.close());
  test_ok(counted.run(true));
  const auto bytes=test_value(counted.timings()).dispatch_weight_bytes;
  test_require(bytes==std::vector<uint64_t>{kCount*4,16,0},"weight bytes per dispatch are wrong");

  // The timestamp counter wraps (every 223 s at 32 bits, 52 ns a tick): a batch across a wrap times like any
  // other. 1 us ticks, so 1000 ticks are 1 ms. The second dispatch started before the first recorded one.
  {
    constexpr uint64_t top=0xFFFFFFFFu;
    const std::vector<std::pair<uint64_t,uint64_t>> spans{{top-99,100},{top-199,top-150},{150,250},{7,7}};
    const auto wrapped=ZeBatch::times_from(spans,32,1000.0);
    const auto near=[](double got, double want) { return std::abs(got-want)<1e-9; };
    test_require(near(wrapped.dispatch_ms[0],0.2) && near(wrapped.dispatch_ms[1],0.049) &&
                 near(wrapped.dispatch_ms[2],0.1) && wrapped.dispatch_ms[3]==0.0,"a wrapped dispatch is mistimed");
    test_require(near(wrapped.dispatch_start_ms[0],0.1) && wrapped.dispatch_start_ms[1]==0.0 &&
                 near(wrapped.dispatch_start_ms[2],0.35) && wrapped.dispatch_start_ms[3]==0.0,
                 "starts across a wrap are wrong");
    test_require(near(wrapped.total_ms,0.45),"the span of a batch across a wrap is wrong");
  }

  // Runs without profiling execute a copy of the batch without timestamps: the same work in the same order.
  test_ok(gate.open());
  fill(a,100.f,2.f);  // a batch can be run again after its inputs change
  test_ok(batch.run());
  test_require(!batch.timings(),"an unprofiled run keeps no timings");
  for (uint32_t i=0;i<kCount;++i) {
    test_require(floats(c)[i]==100.f+2.f*float(i)+10.f,"re-run did not see new inputs");
    test_require(floats(d)[i]==100.f+2.f*float(i)+20.f,"an unprofiled run did not order its dispatches");
    test_require(floats(e)[i]==100.f+2.f*float(i)+10.f,"an open gate must run the gated dispatch");
  }

  // Events are made in blocks as dispatches are added: a batch longer than a block times every dispatch, and
  // its capacity still ends it.
  constexpr uint32_t many=600;
  auto longer=test_value(ZeBatch::create(*ctx,many));
  for (uint32_t i=0;i+1<many;++i) test_ok(longer.add("c=a+b",add,grid,group,{a,b,c}));
  test_ok(longer.add("d=c+b",add,grid,group,{c,b,d}));
  const auto over=longer.add("over",add,grid,group,{a,b,c});
  test_require(!over,"a batch took more than its capacity");
  test_ok(longer.prepare());
  fill(a,3.f,1.f);
  for (uint32_t round=0;round<2;++round) {
    test_ok(longer.run(true));
    const auto all=test_value(longer.timings());
    test_require(all.dispatch_ms.size()==many,"one timing per dispatch of a long batch");
    for (const double ms:all.dispatch_ms) test_require(ms>0.0,"a dispatch of a long batch has no timing");
  }
  for (uint32_t i=0;i<kCount;++i) test_require(floats(d)[i]==float(i)+23.f,"a long batch is wrong");
  fill(a,100.f,2.f);

  // A held batch runs up to its hold, then waits for release(): what the host writes in between is read.
  auto held=test_value(ZeBatch::create(*ctx,4));
  test_require(!held.release(),"release() before start() must fail");
  test_ok(held.add("c=a+b",add,grid,group,{a,b,c}));
  test_ok(held.hold());
  test_require(!held.hold(),"a batch holds once");
  test_ok(held.add("d=c+e",add,grid,group,{c,e,d}));
  test_ok(held.prepare());
  for (uint32_t round=1;round<=2;++round) {
    fill(e,-1.f,0.f);
    test_ok(held.start());
    fill(e,1000.f*float(round),0.f);
    test_ok(held.release());
    test_ok(held.finish());
    for (uint32_t i=0;i<kCount;++i)
      test_require(floats(d)[i]==floats(c)[i]+1000.f*float(round),"the held dispatch ran before release()");
  }
  fill(e,7.f,0.f);
  test_ok(held.run());  // run() releases by itself
  for (uint32_t i=0;i<kCount;++i) test_require(floats(d)[i]==floats(c)[i]+7.f,"run() of a held batch is wrong");
  // Profiled, the held batch waits the same way and times both dispatches.
  fill(e,-1.f,0.f);
  test_ok(held.start(true));
  fill(e,9.f,0.f);
  test_ok(held.release());
  test_ok(held.finish());
  for (uint32_t i=0;i<kCount;++i) test_require(floats(d)[i]==floats(c)[i]+9.f,"a profiled held run is wrong");
  test_require(test_value(held.timings()).dispatch_ms.size()==2,"a profiled held run times its dispatches");

  // A buffer argument must point into its buffer.
  {
    auto checked=test_value(ZeBatch::create(*ctx,1));
    const ZeBuffer empty;
    test_require(!checked.add("end",add,grid,group,{ZeArg(a,a.size()),b,c}),"an offset at the end was accepted");
    test_require(!checked.add("past",add,grid,group,{ZeArg(a,a.size()+4),b,c}),"an offset past the end was accepted");
    test_require(!checked.add("empty",add,grid,group,{empty,b,c}),"an empty buffer was accepted");
    test_require(checked.size()==0,"a refused dispatch was recorded");
  }

  // Calls out of order, and a gate in device memory: its arguments start as zeros, so the dispatch behind it
  // runs only once something has written them.
  {
    auto gpu=test_value(ZeGate::create(*ctx,true));
    auto gated=test_value(ZeBatch::create(*ctx,1));
    gated.set_gate(&gpu);
    test_ok(gated.add("e=a+b gpu gated",add,grid,group,{a,b,e}));
    test_ok(gated.prepare());
    test_require(!gated.finish(),"finish() before start() must fail");
    fill(e,-1.f,0.f);
    test_ok(gated.run());
    test_require(floats(e)[0]==-1.f,"an unwritten GPU gate launched work");
    test_ok(ctx->copy(gpu.args.mapped(),gpu.grids.mapped(),gpu.args.size()));
    test_ok(gated.start(true));
    test_require(!gated.start(),"a running batch was started again");
    test_require(!gated.timings(),"a running batch has no timings");
    test_ok(gated.finish());
    test_require(floats(e)[1]==floats(a)[1]+floats(b)[1],"a written GPU gate did not launch");

    // A moved-from batch reports errors.
    auto taken=std::move(gated);
    test_require(!gated.add("x",add,grid,group,{a,b,c}) && !gated.prepare() && !gated.hold() && !gated.run() &&
                 !gated.release() && !gated.finish() && !gated.timings(),"a moved-from batch was usable");
    test_ok(taken.run());
  }
}
