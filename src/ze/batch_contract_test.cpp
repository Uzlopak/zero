// Gate/argument contracts and independent dispatches using the native add kernel.
#include "ze/batch.hpp"
#include "core/test_support.hpp"
#include <array>
#include <cmath>
#include <cstring>
#include <type_traits>
using namespace zero;
namespace {
constexpr std::array<uint32_t,3> grid{1,1,1},group{8,1,1};
void arguments(ZeContext& ctx,const ZeKernel& add) {
  auto a=test_value(ZeBuffer::create(ctx,64)),b=test_value(ZeBuffer::create(ctx,64)),c=test_value(ZeBuffer::create(ctx,64));
  a.mark_weights();
  auto batch=test_value(ZeBatch::create(ctx,4));
  test_require(!batch.add("oversized",add,grid,group,{ZeArg(a).reads(65),b,c}),"oversized contiguous weight read was accepted");
  test_require(!batch.add("offset+read",add,grid,group,{ZeArg(a,32).reads(33),b,c}),"read extent beyond remaining bytes was accepted");
  test_require(!batch.add("max read",add,grid,group,{ZeArg(a).reads(UINT64_MAX),b,c}),"explicit maximum read bypassed validation");
  test_require(!batch.add("ordinary read",add,grid,group,{a,ZeArg(b).reads(65),c}),"non-weight read extent bypassed validation");
  test_require(ZeArg(a,SIZE_MAX).weight_bytes()==0,"invalid offset underflowed weight accounting");
  test_require(ZeArg(b).reads(32).weight_bytes()==0,"read annotation tagged an ordinary buffer as weights");
  test_require(!batch.add("scalar annotation",add,grid,group,{ZeArg::u32(0).reads(1),b,c}),"scalar read annotation was accepted");
  test_require(!batch.add("traffic overflow",add,grid,group,{ZeArg(a).traffic(UINT64_MAX),a,c}),"weight traffic sum overflowed");
  test_ok(batch.add("partial",add,grid,group,{ZeArg(a,32).reads(32),b,c}));
  test_ok(batch.add("repeated traffic",add,grid,group,{ZeArg(a).traffic(128),b,c}));
  test_ok(batch.add("zero traffic",add,grid,group,{ZeArg(a).reads(0),b,c}));
  test_ok(batch.prepare());test_ok(batch.run(true));
  test_require(test_value(batch.timings()).dispatch_weight_bytes==std::vector<uint64_t>{32,128,0},"weight accounting changed");
}
void gates(ZeContext& ctx,const ZeKernel& add) {
  test_require(!ZeBatch::create(ctx,0),"zero batch capacity was accepted");
  test_require(!ZeGate::create(ctx,false,0)&&!ZeGate::create(ctx,true,32),"invalid gate capacity was accepted");
  const ZeGate empty;
  test_require(!empty.open()&&!empty.close(),"empty gate was host-accessible");
  auto gpu=test_value(ZeGate::create(ctx,true));
  test_require(!gpu.open()&&!gpu.close(),"host operated on a GPU gate");
  std::array<uint32_t,ZeGate::kSlots*4> raw{};
  test_ok(ctx.copy(raw.data(),gpu.args.mapped(),sizeof(raw)));
  for(uint32_t value:raw)test_require(!value,"rejected GPU gate operation changed memory");
  auto gate=test_value(ZeGate::create(ctx,false,3));
  auto a=test_value(ZeBuffer::create(ctx,32)),b=test_value(ZeBuffer::create(ctx,32));
  std::array<ZeBuffer,4> out;
  for(auto& buffer:out)buffer=test_value(ZeBuffer::create(ctx,32));
  for(size_t i=0;i<8;++i){a.data<float>()[i]=float(i);b.data<float>()[i]=10.f;}
  auto one=test_value(ZeBatch::create(ctx,4)),two=test_value(ZeBatch::create(ctx,1));
  one.set_section("gated section");one.set_gate(&gate);
  test_ok(one.add("slot 0",add,grid,group,{a,b,out[0]}));
  test_ok(one.add("slot 1",add,grid,group,{a,b,out[1]}));
  two.set_gate(&gate);test_ok(two.add("slot 2",add,grid,group,{a,b,out[2]}));
  test_require(gate.used==3&&!one.add("full gate",add,grid,group,{a,b,out[3]})&&gate.used==3,"gate slot exhaustion changed accounting");
  for(uint32_t i=0;i<3;++i) {
    const auto* slot=gate.grids.data<uint32_t>()+i*4;
    test_require(slot[0]==1&&slot[1]==1&&slot[2]==1&&!slot[3],"indirect slot stride is wrong");
  }
  one.set_gate(nullptr);one.set_section("ungated section");
  test_ok(one.add("ordinary",add,grid,group,{a,b,out[3]}));
  test_require(one.name(0)=="slot 0"&&one.name(2)=="ordinary","recorded names changed");
  test_ok(one.prepare());test_ok(two.prepare());
  for(bool opened:{false,true}) {
    for(auto& buffer:out)std::memset(buffer.mapped(),0,buffer.size());
    if(opened)test_ok(gate.open());else test_ok(gate.close());
    DispatchTrace trace;test_ok(one.run(true));test_ok(two.run(true));
    for(size_t i=0;i<4;++i)for(size_t lane=0;lane<8;++lane)
      test_require(out[i].data<float>()[lane]==((opened||i==3)?float(lane)+10.f:0.f),"shared multi-slot host gate ran the wrong work");
    const auto graph=trace.mermaid("gates",1,0);
    test_require(graph.contains("[\"gated section\"]")&&graph.contains("[\"ungated section\"]"),"trace lost recorded sections");
  }
  auto moved=std::move(gate);
  test_require(!gate.open()&&!gate.close(),"moved-from gate was host-accessible");test_ok(moved.close());
}
void independent(ZeContext& ctx,const ZeKernel& add) {
  auto a=test_value(ZeBuffer::create(ctx,32)),b=test_value(ZeBuffer::create(ctx,32));
  auto c=test_value(ZeBuffer::create(ctx,32)),d=test_value(ZeBuffer::create(ctx,32)),out=test_value(ZeBuffer::create(ctx,32));
  for(size_t i=0;i<8;++i){a.data<float>()[i]=2;b.data<float>()[i]=3;}
  auto batch=test_value(ZeBatch::create(ctx,3));
  test_ok(batch.add("left",add,grid,group,{a,b,c},false));test_ok(batch.add("right",add,grid,group,{a,a,d}));
  test_ok(batch.add("join",add,grid,group,{c,d,out}));test_ok(batch.prepare());
  test_require(!batch.hold(),"hold after prepare was accepted");
  for(bool profile:{false,true}) {
    test_ok(batch.start(profile));test_require(!batch.hold(),"hold during execution was accepted");test_ok(batch.finish());
    for(size_t i=0;i<8;++i)test_require(out.data<float>()[i]==9,"independent dispatch dependency barrier failed");
    if(profile){const auto times=test_value(batch.timings());for(double start:times.dispatch_start_ms)test_require(std::isfinite(start)&&start>=0,"invalid start timestamp");}
  }
  auto target=test_value(ZeBatch::create(ctx,1));target=std::move(batch);test_ok(target.run());
  test_require(!batch.run(),"move-assigned source remained usable");
  auto held=test_value(ZeBatch::create(ctx,1));test_ok(held.hold());test_ok(held.add("held",add,grid,group,{a,b,out}));
  test_ok(held.prepare());test_ok(held.start());
  // Replacing a running, held batch must release and drain it before freeing its command resources.
  held=std::move(target);for(size_t i=0;i<8;++i)test_require(out.data<float>()[i]==5,"move assignment did not drain pending work");
  test_ok(held.run());
  {auto pending=test_value(ZeBatch::create(ctx,1));test_ok(pending.hold());test_ok(pending.add("pending",add,grid,group,{a,b,out}));test_ok(pending.prepare());test_ok(pending.start());}
  for(size_t i=0;i<8;++i)test_require(out.data<float>()[i]==5,"destructor did not drain pending work");
}
}
int main(int argc,char** argv) {
  static_assert(!std::is_copy_constructible_v<ZeBatch> && !std::is_copy_assignable_v<ZeBatch>);
  test_require(argc==2,"usage: ze_batch_contract_test add.bin");
  auto ctx=test_value(ZeContext::create());auto module=test_value(ZeModule::load(*ctx,argv[1]));auto add=test_value(module.kernel("add"));
  arguments(*ctx,add);gates(*ctx,add);independent(*ctx,add);
}
