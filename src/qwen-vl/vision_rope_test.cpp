#include "qwen-vl/vision_rope.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <cstdlib>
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
  test_require(argc==5,"usage: vision_rope_test KERNELS PREFIX GRID_W GRID_H");
  auto w=test_value(parse_number<uint32_t>(argv[3],"grid width")),h=test_value(parse_number<uint32_t>(argv[4],"grid height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid"); const VisionGrid grid{w,h}; const size_t rows=size_t(w)*h*4;
  auto input=read(std::string(argv[2])+".qkv.f32",rows*3456);
  auto q=read(std::string(argv[2])+".rope_q.f32",rows*1152),k=read(std::string(argv[2])+".rope_k.f32",rows*1152);
  auto ctx=test_value(ZeContext::create()); const char* name=std::getenv("ZERO_VL_ROPE_KERNEL");
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],name?name:"vl_vision_rope_joint"));
  test_require(kernel.kernel.info().spill_bytes==0,"rope spills");
  auto guard=test_value(ZeBuffer::create(*ctx,input.size()*4+128,ZeMemory::device_unfilled)); auto data=test_value(ZeBuffer::view(guard,64,input.size()*4));
  std::vector<uint32_t> sentinel(guard.size()/4,0xdeadbeef); test_ok(ctx->copy(guard.mapped(),sentinel.data(),guard.size()));
  auto batch=test_value(ZeBatch::create(*ctx,1)); test_require(!record_vision_rope(*ctx,batch,kernel.kernel,{0,1},data),"reject empty grid");
  test_ok(record_vision_rope(*ctx,batch,kernel.kernel,grid,data)); test_ok(batch.prepare());
  for(int repeat=0;repeat<2;++repeat) {
    std::vector<float> changed=input;
    if(repeat) for(size_t row=0;row<rows;++row) for(size_t c=0;c<3456;++c) {
      size_t i=row*3456+c;
      if(c<2304) changed[i]=std::bit_cast<float>(std::bit_cast<uint32_t>(changed[i])^0x80000000u);
      else changed[i]+=1.0f;
    }
    test_ok(ctx->copy(data.mapped(),changed.data(),data.size())); test_ok(batch.run());
    std::vector<float> actual(input.size()); test_ok(ctx->copy(actual.data(),data.mapped(),data.size()));
    size_t errors=0,first=0; for(size_t row=0;row<rows;++row) for(size_t c=0;c<3456;++c) {
      float e=c<1152?q[row*1152+c]:c<2304?k[row*1152+c-1152]:changed[row*3456+c]; size_t i=row*3456+c;
      if(repeat && c<2304) e=std::bit_cast<float>(std::bit_cast<uint32_t>(e)^0x80000000u);
      if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(e)) { if(!errors) first=i; ++errors; }
    }
    if(errors) std::cerr << "rope mismatches=" << errors << " first=" << first << '\n';
    test_require(errors==0,"rope mismatch");
  }
  test_ok(ctx->copy(sentinel.data(),guard.mapped(),guard.size()));
  for(size_t i=0;i<16;++i) test_require(sentinel[i]==0xdeadbeef && sentinel[sentinel.size()-1-i]==0xdeadbeef,"rope guard");
}
