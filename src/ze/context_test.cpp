// Level Zero device discovery and USM buffers. Needs the GPU, not any kernel.
#include "ze/buffer.hpp"
#include "ze/context.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <string>
#include <thread>

int main() {
  using namespace zero;
  auto ctx=test_value(ZeContext::create());
  test_require(!ctx->name().empty(),"device has no name");
  test_require(ctx->device_id()==0x7d51,"the context is not on an Arc 140T");
  // Arc 140T runs SIMD8 natively; subgroup 16 and 32 are logical sizes run in 8-wide passes.
  test_require(ctx->physical_simd_width()==8,"expected a SIMD8 execution unit");
  const auto sizes=ctx->subgroup_sizes();
  test_require(std::ranges::find(sizes,8u)!=sizes.end(),"subgroup size 8 is missing");
  test_require(ctx->max_workgroup_size()>=512 && ctx->shared_local_memory_bytes()>=32768,"device limits are implausible");
  test_require(ctx->timer_resolution_ns()>0.0 && ctx->timestamp_valid_bits()>=32,"timestamp parameters are missing");

  // Profiled times are device ticks times that resolution, so it must agree with the host's clock. A device
  // sample is placed midway between two host reads; of eight, the one with the closest reads is kept.
  struct Sample { double host_ns; uint64_t ticks; };
  const auto sample=[&] {
    Sample best{}; double width=1e18;
    for (int i=0;i<8;++i) {
      uint64_t host=0, ticks=0;
      const auto before=std::chrono::steady_clock::now();
      test_require(zeDeviceGetGlobalTimestamps(ctx->device(),&host,&ticks)==ZE_RESULT_SUCCESS,"no global timestamps");
      const auto after=std::chrono::steady_clock::now();
      const double took=std::chrono::duration<double,std::nano>(after-before).count();
      if (took<width) { width=took; best={std::chrono::duration<double,std::nano>(before.time_since_epoch()).count()+took/2,ticks}; }
    }
    return best;
  };
  const Sample start=sample();
  std::this_thread::sleep_for(std::chrono::milliseconds(500));
  const Sample end=sample();
  const double tick_ns=(end.host_ns-start.host_ns)/double((end.ticks-start.ticks)&0xffffffffu);
  test_require(std::abs(ctx->timer_resolution_ns()/tick_ns-1.0)<0.0005,"timer resolution "
      +std::to_string(ctx->timer_resolution_ns())+" ns, the device clock ticks every "+std::to_string(tick_ns)+" ns");

  auto buffer=test_value(ZeBuffer::create(*ctx,4096));
  test_require(buffer.size()==4096 && buffer.mapped()!=nullptr,"buffer is not mapped");
  test_require(std::ranges::all_of(std::span(buffer.data<uint32_t>(),1024),[](uint32_t word){ return word==0; }),
               "a new buffer must be zero-filled");
  buffer.data<uint32_t>()[7]=0xdeadbeefu;
  auto moved=std::move(buffer);
  test_require(buffer.mapped()==nullptr && buffer.size()==0,"moved-from buffer still owns memory");
  test_require(moved.data<uint32_t>()[7]==0xdeadbeefu,"contents did not survive the move");
  test_require(reinterpret_cast<uintptr_t>(moved.mapped())%64==0,"buffers are 64-byte aligned");

  // Fills and copies of device memory go through the context; nothing to do is not an error.
  auto device=test_value(ZeBuffer::create(*ctx,64,ZeMemory::device));
  const uint32_t word=0x01020304u;
  uint32_t back=0;
  test_ok(ctx->copy(device.mapped(),&word,4));
  test_ok(ctx->copy(device.mapped(),&back,0));
  test_ok(ctx->fill_zero(device.mapped(),0));
  test_ok(ctx->copy(&back,device.mapped(),4));
  test_require(back==word,"a copy to device memory did not come back");
  test_ok(ctx->fill_zero(device.mapped(),64));
  test_ok(ctx->copy(&back,device.mapped(),4));
  test_require(back==0,"fill_zero left data behind");
  // The same through the copy engine.
  test_ok(ctx->copy_beside(device.mapped(),&word,4));
  test_ok(ctx->copy_beside(device.mapped(),&back,0));
  test_ok(ctx->fill_zero_beside(device.mapped(),0));
  back=0;
  test_ok(ctx->copy_beside(&back,device.mapped(),4));
  test_require(back==word,"a copy through the copy engine did not come back");
  test_ok(ctx->fill_zero_beside(device.mapped(),64));
  test_ok(ctx->copy(&back,device.mapped(),4));
  test_require(back==0,"fill_zero_beside left data behind");
  auto rows=test_value(ZeBuffer::create(*ctx,64,ZeMemory::device));
  const uint32_t source[]={1,2,3,4,5,6};
  test_ok(ctx->copy(device.mapped(),source,sizeof(source)));
  test_ok(ctx->copy_rows(rows.data<uint32_t>()+1,16,device.mapped(),12,8,2));
  uint32_t copied[8]{};
  test_ok(ctx->copy(copied,rows.mapped(),sizeof(copied)));
  const uint32_t expected[]={0,1,2,0,0,4,5,0};
  test_require(std::ranges::equal(copied,expected),"pitched device copy corrupted row padding");
  test_require(!ctx->copy_rows(rows.mapped(),4,device.mapped(),12,8,2),"short destination pitch");
  test_require(!ctx->copy_rows(rows.mapped(),16,device.mapped(),SIZE_MAX,8,2),"pitch overflow");

  const auto empty=ZeBuffer::create(*ctx,0);
  test_require(!empty && empty.error().code==ErrorCode::invalid_argument,"zero-size buffer was accepted");
  const auto huge=ZeBuffer::create(*ctx,uint64_t(1)<<50);
  test_require(!huge && huge.error().code==ErrorCode::level_zero,"an impossible allocation must fail with a Level Zero error");
}
