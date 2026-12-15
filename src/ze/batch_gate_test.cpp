// GPU-written gates are refreshed at producer boundaries, never by the host.
#include "ze/batch.hpp"
#include "core/test_support.hpp"
#include <array>
#include <bit>
#include <cstring>
using namespace zero;
namespace {
void scalars(ZeContext& ctx,const ZeKernel& low) {
  auto data=test_value(ZeBuffer::create(ctx,128*4));
  const std::array<float,4> input{4,8,-12,99};std::memcpy(data.mapped(),input.data(),sizeof(input));
  auto batch=test_value(ZeBatch::create(ctx,1));
  test_ok(batch.add("scale",low,{1,1,1},{128,1,1},{data,ZeArg::u32(3),ZeArg::u32(0),ZeArg::f32(0.25f)}));
  test_ok(batch.prepare());test_ok(batch.run());
  const std::array<float,4> expected{1,2,-3,99};
  test_require(std::memcmp(data.mapped(),expected.data(),sizeof(expected))==0,"scalar arguments were not captured with their exact types");
  const uint32_t nan=0x7fc00123;
  test_require(ZeArg::f32(std::bit_cast<float>(nan)).word()==nan&&ZeArg::u32(UINT32_MAX).word()==UINT32_MAX,
               "scalar helper changed the argument bits");
}
void producer(ZeContext& ctx,const ZeKernel& add,const ZeKernel& copy) {
  auto gate=test_value(ZeGate::create(ctx,true));
  auto zeros=test_value(ZeBuffer::create(ctx,gate.args.size(),ZeMemory::device));
  auto position=test_value(ZeBuffer::create(ctx,4));
  auto ones=test_value(ZeBuffer::create(ctx,32));for(size_t i=0;i<8;++i)ones.data<float>()[i]=1;
  std::array<ZeBuffer,4> out;for(auto& b:out)b=test_value(ZeBuffer::create(ctx,32,ZeMemory::device));
  auto batch=test_value(ZeBatch::create(ctx,7));
  batch.set_gate(&gate);
  test_require(!batch.add("self-gated producer",copy,{2,1,1},{128,1,1},
      {gate.grids,gate.args,position,ZeArg::u32(256),ZeArg::u32(1),ZeArg::u32(1),ZeArg::u32(0)})&&
      !batch.size()&&!gate.used,"a gate producer was allowed behind its own gate");
  const auto write=[&](const ZeBuffer& source) {
    batch.set_gate(nullptr);
    test_ok(batch.add("write gate",copy,{2,1,1},{128,1,1},
        {source,gate.args,position,ZeArg::u32(256),ZeArg::u32(1),ZeArg::u32(1),ZeArg::u32(0)}));
    batch.set_gate(&gate);
  };
  const auto consume=[&](size_t index) {test_ok(batch.add("gated",add,{1,1,1},{8,1,1},{ones,ones,out[index]}));};
  write(gate.grids);consume(0);consume(1);
  write(zeros);consume(2);
  write(gate.grids);consume(3);
  batch.set_gate(nullptr);test_require(gate.used==4,"GPU gate slots changed across producer boundaries");
  test_ok(batch.prepare());
  for(bool profile:{false,true}) {
    for(auto& b:out)test_ok(ctx.fill_zero(b.mapped(),b.size()));
    test_ok(batch.run(profile));
    for(size_t i=0;i<4;++i) {
      std::array<float,8> got{};test_ok(ctx.copy(got.data(),out[i].mapped(),sizeof(got)));
      for(float value:got)test_require(value==(i==2?0.f:2.f),"GPU gate used stale launch arguments after a producer update");
    }
  }
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"usage: ze_batch_gate_test KERNEL_DIR");const std::string directory=argv[1];
  auto ctx=test_value(ZeContext::create());
  auto a=test_value(ZeModule::load(*ctx,directory+"/add.bin"));auto add=test_value(a.kernel("add"));
  auto t=test_value(ZeModule::load(*ctx,directory+"/tap_copy.bin"));auto copy=test_value(t.kernel("tap_copy"));
  auto h=test_value(ZeModule::load(*ctx,directory+"/hc_low.bin"));auto low=test_value(h.kernel("hc_low"));
  scalars(*ctx,low);producer(*ctx,add,copy);
}
