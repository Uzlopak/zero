#include "qwen-vl/attn_projection_split.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <fstream>
#include <iostream>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
template<class T> std::vector<T> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  test_require(in && in.tellg()==std::streamoff(count*sizeof(T)),"capture size");
  std::vector<T> v(count);
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(v.data()),std::streamsize(v.size()*sizeof(T)))),"capture read");
  return v;
}
void run(ZeContext& ctx,const ZeKernel& pack,const ZeKernel& kernel,const ZeKernel& epilogue,VisionGrid grid,const std::string& prefix) {
  const size_t count=size_t(grid.width)*grid.height*4*1152;
  const auto input=read<float>(prefix+".kqv_out.f32",count);
  const auto weight=read<uint16_t>(prefix+".projection_weight.f16",1152*1152);
  const auto bias=read<float>(prefix+".projection_bias.f32",1152);
  const auto residual=read<float>(prefix+".input.f32",count);
  const std::string suffix[]{".projection.f32",".attn_out.f32",".ffn_inp.f32"};
  auto x=test_value(ZeBuffer::create(ctx,count*4,ZeMemory::device_unfilled));
  auto w=test_value(ZeBuffer::create(ctx,weight.size()*2,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(ctx,bias.size()*4,ZeMemory::device_unfilled));
  auto r=test_value(ZeBuffer::create(ctx,count*4,ZeMemory::device_unfilled));
  auto scratch=test_value(ZeBuffer::create(ctx,count*2,ZeMemory::device_unfilled));
  auto guard=test_value(ZeBuffer::create(ctx,count*4+128,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::view(guard,64,count*4));
  test_ok(ctx.copy(x.mapped(),input.data(),x.size())); test_ok(ctx.copy(w.mapped(),weight.data(),w.size()));
  test_ok(ctx.copy(b.mapped(),bias.data(),b.size())); test_ok(ctx.copy(r.mapped(),residual.data(),r.size()));
  std::vector<uint32_t> poison(guard.size()/4,0xdeadbeef);
  std::vector<uint32_t> scratch_poison(scratch.size()/4,0xdeadbeef);
  for (uint32_t mode=0;mode<3;++mode) {
    const auto expected=read<float>(prefix+suffix[mode],count);
    test_ok(ctx.copy(guard.mapped(),poison.data(),guard.size()));
    auto batch=test_value(ZeBatch::create(ctx,3));
    test_require(!record_attn_projection_split(ctx,batch,pack,kernel,epilogue,{0,1},x,w,b,r,scratch,out,mode),"reject empty grid");
    test_require(!record_attn_projection_split(ctx,batch,pack,kernel,epilogue,grid,x,w,b,r,scratch,x,mode),"reject alias");
    test_require(!record_attn_projection_split(ctx,batch,pack,kernel,epilogue,grid,x,w,b,r,scratch,out,3),"reject invalid mode");
    test_ok(record_attn_projection_split(ctx,batch,pack,kernel,epilogue,grid,x,w,b,r,scratch,out,mode));
    test_ok(batch.prepare());
    for (int repeat=0;repeat<2;++repeat) {
      test_ok(ctx.copy(scratch.mapped(),scratch_poison.data(),scratch.size()));
      test_ok(batch.run()); std::vector<float> actual(count);
      test_ok(ctx.copy(actual.data(),out.mapped(),out.size()));
      size_t errors=0,first=0;
      for(size_t i=0;i<count;++i) if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])) {if(!errors) first=i;++errors;}
      if(errors) std::cerr << "projection stage " << mode << " mismatches=" << errors << " first=" << first
                           << " actual=0x" << std::hex << std::bit_cast<uint32_t>(actual[first])
                           << " expected=0x" << std::bit_cast<uint32_t>(expected[first]) << std::dec << '\n';
      test_require(errors==0,"projection mismatch");
    }
    if(mode==2) {
      std::vector<float> zero(count,0),actual(count);
      test_ok(ctx.copy(x.mapped(),zero.data(),x.size()));
      test_ok(ctx.copy(scratch.mapped(),scratch_poison.data(),scratch.size()));
      test_ok(batch.run()); test_ok(ctx.copy(actual.data(),out.mapped(),out.size()));
      for(size_t i=0;i<count;++i)
        test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(bias[i%1152]+residual[i]),"changed-input replay");
      test_ok(ctx.copy(x.mapped(),input.data(),x.size()));
    }
    test_ok(ctx.copy(poison.data(),guard.mapped(),guard.size()));
    for(size_t i=0;i<16;++i) test_require(poison[i]==0xdeadbeef && poison[poison.size()-1-i]==0xdeadbeef,"projection guard");
  }
}
}
int main(int argc,char** argv) {
  test_require(argc==5,"usage: attn_projection_test KERNELS PREFIX GRID_W GRID_H");
  auto w=test_value(parse_number<uint32_t>(argv[3],"grid width"));
  auto h=test_value(parse_number<uint32_t>(argv[4],"grid height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid");
  auto ctx=test_value(ZeContext::create());
  auto pack=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attn_projection_pack"));
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attn_projection_packed"));
  auto epilogue=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attn_projection_epilogue"));
  test_require(pack.kernel.info().spill_bytes==0,"pack spills");
  test_require(kernel.kernel.info().spill_bytes==0,"projection spills");
  test_require(epilogue.kernel.info().spill_bytes==0,"epilogue spills");
  run(*ctx,pack.kernel,kernel.kernel,epilogue.kernel,{w,h},argv[2]);
}
