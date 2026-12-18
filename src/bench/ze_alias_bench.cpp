// Device-only experiment. Time through the same GPU consumer, including retirement.
#include "bench/ze_alias.hpp"
#include <chrono>
#include <cstdio>
#include <iostream>
#include <optional>

namespace zero::alias {
namespace {
using Clock=std::chrono::steady_clock;
double us(Clock::time_point begin,Clock::time_point end) {
  return std::chrono::duration<double,std::micro>(end-begin).count();
}

Status measure(ZeContext& ctx,const ZeKernel& add,size_t pages,Mode mode) {
  const bool dma=mode==Mode::dma;
  ZERO_ASSIGN(a,Range::create(ctx,pages,mode));
  ZERO_ASSIGN(b,Range::create(ctx,pages,mode));
  ZERO_ASSIGN(shared,Range::create(ctx,pages,mode));
  ZERO_ASSIGN(copy,Range::create(ctx,pages,mode));
  ZERO_CHECK(a->allocate());
  ZERO_CHECK(b->allocate());
  ZERO_CHECK(copy->allocate());
  ZERO_CHECK(write_pattern(ctx,*a,1));
  ZERO_CHECK(write_pattern(ctx,*b,2));
  ZERO_CHECK(a->protect());
  ZERO_CHECK(b->protect());
  const size_t bytes=a->buffer().size();
  ZERO_ASSIGN(out,ZeBuffer::create(ctx,bytes,ZeMemory::device));
  // Two fixed source addresses model the read-only part of a segmented prefix.
  ZERO_ASSIGN(a_read,record(ctx,add,*a,out));
  ZERO_ASSIGN(b_read,record(ctx,add,*b,out));
  ZERO_ASSIGN(copy_read,record(ctx,add,*copy,out));
  // Only test remapped replay on the direct path. Both physical allocations outlive the list.
  std::optional<ZeBatch> replay;
  if(!dma) {
    ZERO_CHECK(shared->attach(*a));
    ZERO_ASSIGN(list,record(ctx,add,*shared,out));
    replay.emplace(std::move(list));
    ZERO_CHECK(shared->detach());
  }
  const unsigned methods=dma?3:4;
  const char* names[]={dma?"dma-buf":"direct","copy","fixed","replay"};
  for(unsigned i=0;i<36;++i) {
    const auto& src=(i%2)?*b:*a;
    for(unsigned j=0;j<methods;++j) {
      const auto method=(i+j)%methods;
      const bool alias=method==0 || method==3;
      ZERO_CHECK(ctx.fill_zero(out.mapped(),bytes));
      const auto begin=Clock::now();
      if(alias) { ZERO_CHECK(shared->attach(src)); }
      else if(method==1) { ZERO_CHECK(ctx.copy(copy->buffer().mapped(),src.buffer().mapped(),bytes)); }
      const auto attached=Clock::now();
      Clock::time_point ready,read;
      if(method==0) {
        ZERO_ASSIGN(batch,record(ctx,add,*shared,out));
        ready=Clock::now();
        ZERO_CHECK(batch.run());
        read=Clock::now();
      } else {
        ready=Clock::now();
        auto& batch=method==3?*replay:(method==1?copy_read:((i%2)?b_read:a_read));
        ZERO_CHECK(batch.run());
        read=Clock::now();
      }
      if(alias) { ZERO_CHECK(shared->detach()); }
      const auto done=Clock::now();
      ZERO_CHECK(validate(ctx,out,i%2?2:1));
      if(i>=6) std::printf("%zu,%u,%s,%.3f,%.3f,%.3f,%.3f,%.3f\n",bytes,i-6,names[method],
                          us(begin,attached),us(attached,ready),us(ready,read),us(read,done),us(begin,done));
    }
  }
  return {};
}
Status run(const char* path,Mode mode) {
  ZERO_ASSIGN(ctx,ZeContext::create(false));
  ZERO_ASSIGN(module,ZeModule::load(*ctx,path));
  ZERO_ASSIGN(add,module.kernel("add"));
  std::puts("bytes,repeat,method,setup_us,record_us,read_us,retire_us,total_us");
  for(size_t pages:{1u,4u,16u,32u}) { ZERO_CHECK(measure(*ctx,add,pages,mode)); }
  return {};
}
}
}
int main(int argc,char** argv) {
  auto mode=zero::alias::parse_mode(argc,argv);
  if(!mode) {std::cerr<<mode.error().message<<'\n';return 2;}
  const auto status=zero::alias::run(argv[1],*mode);
  if(!status) {std::cerr<<status.error().message<<'\n';return 1;}
}
