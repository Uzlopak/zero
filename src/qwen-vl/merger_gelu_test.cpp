#include "qwen-vl/merger_gelu.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <fstream>
#include <iostream>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
std::vector<float> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); test_require(in && in.tellg()==std::streamoff(count*4),"capture size");
  std::vector<float> data(count); test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*4))),"capture read"); return data;
}
}
int main(int argc,char** argv) {
  test_require(argc==5,"usage: merger_gelu_test KERNELS PREFIX GRID_W GRID_H");
  auto w=test_value(parse_number<uint32_t>(argv[3],"grid width")),h=test_value(parse_number<uint32_t>(argv[4],"grid height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid"); const size_t count=size_t(w)*h*4608;
  auto input=read(std::string(argv[2])+".up_bias.f32",count),expected=read(std::string(argv[2])+".gelu.f32",count);
  auto ctx=test_value(ZeContext::create()); auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_gelu_mad"));
  test_require(kernel.kernel.info().spill_bytes==0,"gelu spills");
  auto x=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  auto guard=test_value(ZeBuffer::create(*ctx,count*4+128,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::view(guard,64,count*4)); auto short_input=test_value(ZeBuffer::view(x,0,x.size()-4));
  test_ok(ctx->copy(x.mapped(),input.data(),x.size())); std::vector<uint32_t> sentinels(guard.size()/4,0xdeadbeef);
  test_ok(ctx->copy(guard.mapped(),sentinels.data(),guard.size())); auto batch=test_value(ZeBatch::create(*ctx,1));
  test_require(!record_merger_gelu(*ctx,batch,kernel.kernel,{0,1},x,out),"reject empty grid");
  test_require(!record_merger_gelu(*ctx,batch,kernel.kernel,{w,h},short_input,out),"reject short input");
  test_ok(record_merger_gelu(*ctx,batch,kernel.kernel,{w,h},x,out)); test_ok(batch.prepare());
  for(int repeat=0;repeat<2;++repeat) {
    test_ok(batch.run()); std::vector<float> actual(count); test_ok(ctx->copy(actual.data(),out.mapped(),out.size()));
    size_t errors=0,first=0; for(size_t i=0;i<count;++i) if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])) {if(!errors) first=i; ++errors;}
    if(errors) std::cerr << "gelu mismatches=" << errors << " first=" << first << '\n';
    test_require(errors==0,"exact captured merger GELU");
  }
  std::fill(input.begin(),input.end(),0.0f); test_ok(ctx->copy(x.mapped(),input.data(),x.size())); test_ok(batch.run());
  test_ok(ctx->copy(sentinels.data(),guard.mapped(),guard.size()));
  for(size_t i=0;i<16;++i) test_require(sentinels[i]==0xdeadbeef && sentinels[sentinels.size()-1-i]==0xdeadbeef,"gelu guards");
  for(size_t i=16;i<sentinels.size()-16;++i) test_require(sentinels[i]==0,"changed input replay");
}
