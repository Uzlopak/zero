#include "qwen-vl/layer_norm.hpp"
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
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  test_require(in && in.tellg()==std::streamoff(count*4),"capture size");
  std::vector<float> result(count);
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(result.data()),std::streamsize(count*4))),"capture read");
  return result;
}
void run(ZeContext& ctx,const ZeKernel& kernel,VisionGrid grid,const std::vector<float>& input,
         const std::vector<float>& scale,const std::vector<float>& bias,const std::vector<float>& expected) {
  auto x=test_value(ZeBuffer::create(ctx,input.size()*4,ZeMemory::device_unfilled));
  auto s=test_value(ZeBuffer::create(ctx,scale.size()*4,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(ctx,bias.size()*4,ZeMemory::device_unfilled));
  auto guard=test_value(ZeBuffer::create(ctx,expected.size()*4+128,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::view(guard,64,expected.size()*4));
  test_ok(ctx.copy(x.mapped(),input.data(),x.size())); test_ok(ctx.copy(s.mapped(),scale.data(),s.size()));
  test_ok(ctx.copy(b.mapped(),bias.data(),b.size()));
  std::vector<uint32_t> sentinel(guard.size()/4,0xdeadbeef);
  test_ok(ctx.copy(guard.mapped(),sentinel.data(),guard.size()));
  auto batch=test_value(ZeBatch::create(ctx,1));
  test_require(!record_layer_norm(ctx,batch,kernel,{0,1},x,s,b,out),"reject empty grid");
  auto short_scale=test_value(ZeBuffer::view(s,0,s.size()-4));
  test_require(!record_layer_norm(ctx,batch,kernel,grid,x,short_scale,b,out),"reject short scale");
  test_require(!record_layer_norm(ctx,batch,kernel,grid,x,s,b,x),"reject output alias");
  test_ok(record_layer_norm(ctx,batch,kernel,grid,x,s,b,out));
  test_ok(batch.prepare());
  for (int repeat=0;repeat<2;++repeat) {
    test_ok(batch.run()); std::vector<float> actual(expected.size());
    test_ok(ctx.copy(actual.data(),out.mapped(),out.size()));
    size_t errors=0,first=0;
    for (size_t i=0;i<actual.size();++i) if (std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])) {if (!errors) first=i; ++errors;}
    if (errors) std::cerr << "layer norm mismatches=" << errors << " first=" << first << " actual=0x" << std::hex << std::bit_cast<uint32_t>(actual[first]) << " expected=0x" << std::bit_cast<uint32_t>(expected[first]) << '\n';
    test_require(errors==0,"layer norm mismatch");
  }
  if (grid.width==1 && grid.height==1) {
    std::vector<float> changed(bias.size(),1.0f), actual(expected.size());
    test_ok(ctx.copy(b.mapped(),changed.data(),b.size()));
    test_ok(batch.run()); test_ok(ctx.copy(actual.data(),out.mapped(),out.size()));
    for (float value : actual) test_require(value==1.0f,"changed bias replay mismatch");
  }
  test_ok(ctx.copy(sentinel.data(),guard.mapped(),guard.size()));
  for (size_t i=0;i<16;++i) test_require(sentinel[i]==0xdeadbeef && sentinel[sentinel.size()-1-i]==0xdeadbeef,"layer norm guard");
}
}
int main(int argc,char** argv) {
  test_require(argc==2 || argc==5,"usage: layer_norm_test KERNELS [PREFIX GRID_W GRID_H]");
  auto ctx=test_value(ZeContext::create());
  const char* kernel_name=std::getenv("ZERO_VL_NORM_KERNEL");
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],kernel_name?kernel_name:"vl_layer_norm_simd8"));
  test_require(kernel.kernel.info().spill_bytes==0,"layer norm spills");
  std::vector<float> x(4*1152,0.0f),s(1152,1.0f),b(1152,0.5f),expected(x.size(),0.5f);
  if (!std::getenv("ZERO_VL_NORM_SKIP_SYNTHETIC")) run(*ctx,kernel.kernel,{1,1},x,s,b,expected);
  if (argc==5) {
    auto w=test_value(parse_number<uint32_t>(argv[3],"grid width")); auto h=test_value(parse_number<uint32_t>(argv[4],"grid height"));
    size_t count=size_t(w)*h*4*1152;
    const bool raw=std::getenv("ZERO_VL_NORM_RAW")!=nullptr;
    run(*ctx,kernel.kernel,{w,h},read(std::string(argv[2])+".input.f32",count),
        raw?std::vector<float>(1152,1.0f):read(std::string(argv[2])+".norm_weight.f32",1152),
        raw?std::vector<float>(1152,0.0f):read(std::string(argv[2])+".norm_bias.f32",1152),
        read(std::string(argv[2])+(raw?".norm.f32":".ln1.f32"),count));
  }
}
