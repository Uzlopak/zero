#include "qwen-vl/projection_cache.hpp"
#include "qwen-vl/projection_batch.hpp"
#include "qwen-vl/merger_finite.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <limits>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
ProjectionKey key(uint8_t v) { return std::make_shared<const ImageBytes>(ImageBytes{v}); }
}
int main(int argc,char** argv) {
  test_require(argc==2,"usage: projection_cache_gpu_test KERNELS");
  auto ctx=test_value(ZeContext::create());
  auto finite=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_finite"));
  auto embed=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vision_embed"));
  constexpr size_t bytes=2048*4,entry=bytes+1;
  auto cache=test_value(ProjectionCache::create(ctx.get(),entry,4*entry,1)); auto memory=cache.memory();
  std::vector<float> input(2048,2.0f);
  auto flag=test_value(ZeBuffer::create(*ctx,4,ZeMemory::shared));
  auto pending=test_value(cache.make_device(key(1),{1,1}));
  test_require(pending.buffer()!=nullptr,"device allocation"); test_ok(ctx->copy(pending.buffer()->mapped(),input.data(),bytes));
  {
    auto batch=test_value(ZeBatch::create(*ctx,1)); test_ok(pending.retain(*ctx,batch));
    test_ok(record_merger_finite(*ctx,batch,finite.kernel,{1,1},*pending.buffer(),flag));
    test_ok(batch.prepare()); test_ok(batch.run());
  }
  auto a=test_value(std::move(pending).seal(*flag.data<uint32_t>())); test_ok(cache.publish({a}));
  {
    auto other=test_value(ZeContext::create()); auto batch=test_value(ZeBatch::create(*other,1));
    test_require(!a.retain(*other,batch),"reject lease from another context");
  }
  auto queued=cache.lookup(*key(1)); test_require(queued.device_rows()!=nullptr && queued.host_rows().empty(),"queued device lease");
  auto pending2=test_value(cache.make_device(key(2),{1,1})); test_ok(ctx->copy(pending2.buffer()->mapped(),input.data(),bytes));
  auto b=test_value(std::move(pending2).seal(1)); test_ok(cache.publish({b}));
  test_require(!cache.lookup(*key(1)) && memory->live_bytes()==entry*2,"evicted device allocation remains charged");
  auto output=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device_unfilled));
  auto positions=test_value(ZeBuffer::create(*ctx,sizeof(VisionPosition),ZeMemory::device_unfilled));
  auto step=test_value(ZeBuffer::create(*ctx,4,ZeMemory::device_unfilled));
  const VisionPosition position{0,0,0,1}; const uint32_t zero=0;
  test_ok(ctx->copy(positions.mapped(),&position,sizeof(position))); test_ok(ctx->copy(step.mapped(),&zero,4));
  {
    auto batch=test_value(ZeBatch::create(*ctx,1)); test_ok(queued.retain(*ctx,batch));
    test_ok(batch.add("vision_embed",embed.kernel,{16,1,1},{128,1,1},{output,*queued.device_rows(),positions,step,ZeArg::u32(2048),ZeArg::u32(1)}));
    test_ok(batch.prepare()); a={}; queued={}; cache.clear(); b={};
    test_require(memory->live_bytes()==entry,"submitted batch owns evicted row");
    test_ok(batch.run()); std::vector<float> actual(2048); test_ok(ctx->copy(actual.data(),output.mapped(),bytes));
    for(float value:actual) test_require(std::bit_cast<uint32_t>(value)==std::bit_cast<uint32_t>(2.0f),"device overlay survives eviction");
  }
  test_require(memory->live_bytes()==0,"batch destruction releases last pin");
  {
    auto canceled=test_value(cache.make_device(key(3),{1,1})); test_ok(ctx->copy(canceled.buffer()->mapped(),input.data(),bytes));
    auto batch=test_value(ZeBatch::create(*ctx,1)); test_ok(canceled.retain(*ctx,batch));
    test_ok(record_merger_finite(*ctx,batch,finite.kernel,{1,1},*canceled.buffer(),flag)); test_ok(batch.prepare());
    test_ok(batch.start()); canceled={}; test_require(memory->live_bytes()==entry,"canceled submission remains pinned"); test_ok(batch.finish());
  }
  test_require(memory->live_bytes()==0,"completed canceled submission releases memory");
  {
    auto invalid=test_value(cache.make_device(key(4),{1,1})); input.back()=std::numeric_limits<float>::infinity();
    test_ok(ctx->copy(invalid.buffer()->mapped(),input.data(),bytes)); auto batch=test_value(ZeBatch::create(*ctx,1));
    test_ok(invalid.retain(*ctx,batch)); test_ok(record_merger_finite(*ctx,batch,finite.kernel,{1,1},*invalid.buffer(),flag));
    test_ok(batch.prepare()); test_ok(batch.run()); test_require(!std::move(invalid).seal(*flag.data<uint32_t>()),"GPU nonfinite rejects publication");
  }
  test_require(memory->live_bytes()==0 && cache.stats().resident_entries==0,"failed GPU projection is released");
  {
    auto mixed=test_value(ProjectionCache::create(ctx.get(),entry*4,entry*8,4));
    auto hit=test_value(mixed.make_host(key(11),{1,1},std::vector<float>(2048,11.0f)));
    test_ok(mixed.publish({hit}));
    std::vector<ProjectionKey> images{key(11),key(12),key(13)};
    const std::vector<int32_t> tokens{90,91,92,90,91,92,90,91,92};
    unsigned calls=0; bool bad=true;
    auto decode=[](size_t)->Result<VisionGrid>{return VisionGrid{1,1};};
    auto project=[&](size_t i,VisionGrid grid)->Result<ProjectionLease> {
      ++calls; ZERO_ASSIGN(write,mixed.make_device(images[i],grid));
      std::vector<float> data(2048,float(i));
      if(bad && i==2) data.back()=std::numeric_limits<float>::quiet_NaN();
      ZERO_CHECK(ctx->copy(write.buffer()->mapped(),data.data(),bytes));
      ZERO_ASSIGN(batch,ZeBatch::create(*ctx,1)); ZERO_CHECK(write.retain(*ctx,batch));
      ZERO_CHECK(record_merger_finite(*ctx,batch,finite.kernel,grid,*write.buffer(),flag));
      ZERO_CHECK(batch.prepare()); ZERO_CHECK(batch.run());
      return std::move(write).seal(*flag.data<uint32_t>());
    };
    test_require(!project_image_ranges(mixed,tokens,{90,91,92},images,32,true,decode,project),"last GPU miss fails");
    test_require(calls==2 && mixed.lookup(*images[0]) && !mixed.lookup(*images[1]) && !mixed.lookup(*images[2]),"failed GPU batch publishes nothing");
    bad=false; calls=0;
    auto retry=test_value(project_image_ranges(mixed,tokens,{90,91,92},images,32,true,decode,project));
    test_require(calls==2 && retry.ranges.size()==3 && retry.ranges[1].lease.device_rows() && retry.ranges[2].lease.device_rows(),"retry recomputes both GPU misses");
  }
}
