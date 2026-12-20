#include "qwen-vl/layer_norm_pack.hpp"
#include "qwen-vl/layer_norm.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <fstream>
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
  test_require(argc==5,"usage: layer_norm_pack_test KERNELS PREFIX GRID_W GRID_H");
  auto w=test_value(parse_number<uint32_t>(argv[3],"grid width")); auto h=test_value(parse_number<uint32_t>(argv[4],"grid height"));
  const VisionGrid grid{w,h}; const size_t count=size_t(w)*h*4*1152;
  auto input=read(std::string(argv[2])+".input.f32",count),scale=read(std::string(argv[2])+".norm_weight.f32",1152),bias=read(std::string(argv[2])+".norm_bias.f32",1152);
  auto ctx=test_value(ZeContext::create()); auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_pack"));
  auto norm=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_simd8")); auto pack=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_qkv_pack"));
  auto x=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled)); auto s=test_value(ZeBuffer::create(*ctx,1152*4,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(*ctx,1152*4,ZeMemory::device_unfilled)); auto tmp=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  auto reference=test_value(ZeBuffer::create(*ctx,count*2,ZeMemory::device_unfilled));
  auto guard=test_value(ZeBuffer::create(*ctx,count*2+128,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::view(guard,64,count*2));
  std::vector<uint32_t> sentinel(guard.size()/4,0xdeadbeef); test_ok(ctx->copy(guard.mapped(),sentinel.data(),guard.size()));
  test_ok(ctx->copy(x.mapped(),input.data(),x.size())); test_ok(ctx->copy(s.mapped(),scale.data(),s.size())); test_ok(ctx->copy(b.mapped(),bias.data(),b.size()));
  auto baseline=test_value(ZeBatch::create(*ctx,2)); test_ok(record_layer_norm(*ctx,baseline,norm.kernel,grid,x,s,b,tmp));
  test_ok(baseline.add("pack",pack.kernel,{uint32_t((count/2+127)/128),1,1},{128,1,1},{tmp,reference,ZeArg::u32(uint32_t(count/2))}));
  test_ok(baseline.prepare()); test_ok(baseline.run()); std::vector<uint16_t> expected(count); test_ok(ctx->copy(expected.data(),reference.mapped(),reference.size()));
  auto batch=test_value(ZeBatch::create(*ctx,1));
  test_require(!record_layer_norm_pack(*ctx,batch,kernel.kernel,{0,1},x,s,b,out),"reject empty grid");
  auto short_scale=test_value(ZeBuffer::view(s,0,s.size()-4));
  test_require(!record_layer_norm_pack(*ctx,batch,kernel.kernel,grid,x,short_scale,b,out),"reject short scale");
  auto overlap=test_value(ZeBuffer::view(x,0,count*2));
  test_require(!record_layer_norm_pack(*ctx,batch,kernel.kernel,grid,x,s,b,overlap),"reject output alias");
  test_ok(record_layer_norm_pack(*ctx,batch,kernel.kernel,grid,x,s,b,out)); test_ok(batch.prepare());
  for(int repeat=0;repeat<2;++repeat) {
    if(repeat) {
      for(float& value:bias) value+=0.125f;
      test_ok(ctx->copy(b.mapped(),bias.data(),b.size())); test_ok(baseline.run());
      test_ok(ctx->copy(expected.data(),reference.mapped(),reference.size()));
    }
    test_ok(batch.run()); std::vector<uint16_t> actual(count); test_ok(ctx->copy(actual.data(),out.mapped(),out.size())); test_require(actual==expected,"fused norm packing mismatch");
  }
  test_ok(ctx->copy(sentinel.data(),guard.mapped(),guard.size()));
  for(size_t i=0;i<16;++i) test_require(sentinel[i]==0xdeadbeef && sentinel[sentinel.size()-1-i]==0xdeadbeef,"norm pack guard");
}
