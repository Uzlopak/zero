// A single real dispatch checks streaming without adding a timestamp event to that dispatch.
#include "ze/metric_stream.hpp"
#include "ze/batch.hpp"
#include "core/test_support.hpp"
#include <cstdlib>
#include <algorithm>
#include <iostream>
#include <sstream>
using namespace zero;
int main(int argc,char**argv){
  test_require(argc==2,"usage: ze_metric_stream_test add.bin");
  test_require(!ZeMetricStream::create(0),"accepted zero sampling period");
  setenv("ZET_ENABLE_METRICS","1",1);
  auto opened=ZeMetricStream::create(250000);
  if(!opened){std::cout<<opened.error().message<<'\n';return 77;}
  auto stream=std::move(*opened);
  auto ctx=test_value(ZeContext::create(false));
  test_require(!ctx->metrics(),"streaming context activated event queries");
  auto module=test_value(ZeModule::load(*ctx,argv[1]));auto kernel=test_value(module.kernel("add"));
  constexpr size_t bytes=size_t(64)<<20;
  auto a=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device)),b=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device)),
       c=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device));
  test_ok(ctx->fill_zero(a.mapped(),bytes));test_ok(ctx->fill_zero(b.mapped(),bytes));
  auto batch=test_value(ZeBatch::create(*ctx,1));
  test_ok(batch.add("add",kernel,{uint32_t(bytes/4/8),1,1},{8,1,1},{a,b,c}));test_ok(batch.prepare());
  std::ostringstream csv;
  test_require(!stream->finish(csv),"finished unopened stream");
  test_ok(stream->start());test_require(!stream->start(),"started a live stream twice");test_ok(batch.run());test_ok(stream->finish(csv));
  test_require(csv.str().starts_with("# device_hz=") && csv.str().find("GtiReadThroughput")!=std::string::npos &&
      csv.str().find("# average_rw_gbs=")!=std::string::npos && std::ranges::count(csv.str(),'\n')>2,"stream has no metadata or samples");
  test_require(!stream->finish(csv),"finished stream twice");
  auto host=test_value(ZeBuffer::create(*ctx,bytes));test_ok(ctx->copy(host.mapped(),c.mapped(),bytes));
  for(size_t i=0;i<bytes/4;++i)test_require(host.data<float>()[i]==0.f,"stream changed GPU result");
}
