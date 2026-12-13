// Level Zero device discovery and USM buffers. Needs the GPU, not any kernel.
#include "ze/buffer.hpp"
#include "ze/context.hpp"
#include "core/test_support.hpp"
#include <algorithm>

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

  const auto empty=ZeBuffer::create(*ctx,0);
  test_require(!empty && empty.error().code==ErrorCode::invalid_argument,"zero-size buffer was accepted");
  const auto huge=ZeBuffer::create(*ctx,uint64_t(1)<<50);
  test_require(!huge && huge.error().code==ErrorCode::level_zero,"an impossible allocation must fail with a Level Zero error");
}
