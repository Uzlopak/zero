#include "qwen-vl/attention_interleaved.hpp"
#include "qwen-vl/attn_projection_packed.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <bit>
#include <chrono>
#include <fstream>
#include <iostream>
#include <vector>
namespace {
using namespace zero;
using namespace zero::vl;
template<class T> [[nodiscard]] Result<std::vector<T>> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  if(!in || in.tellg()!=std::streamoff(count*sizeof(T))) return failure("invalid capture "+path);
  std::vector<T> v(count);
  if(!in.seekg(0).read(reinterpret_cast<char*>(v.data()),std::streamsize(v.size()*sizeof(T)))) return failure("capture read failed");
  return v;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=7) return failure("usage: vision_attention_chain KERNELS ROW5_PREFIX ROW6_PREFIX GRID_W GRID_H SAMPLES");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[4],"width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[5],"height"));
  ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[6],"samples"));
  if(!w || !h || uint64_t(w)*h>1024 || !samples || samples>10000) return failure("invalid arguments");
  const size_t count=size_t(w)*h*4*1152; const std::string row5(argv[2]),row6(argv[3]);
  ZERO_ASSIGN(qkv,read<float>(row5+".qkv.f32",count*3)); ZERO_ASSIGN(q,read<float>(row5+".rope_q.f32",count));
  ZERO_ASSIGN(k,read<float>(row5+".rope_k.f32",count));
  for(size_t row=0;row<count/1152;++row) {
    std::copy_n(q.data()+row*1152,1152,qkv.data()+row*3456);
    std::copy_n(k.data()+row*1152,1152,qkv.data()+row*3456+1152);
  }
  ZERO_ASSIGN(weight,read<uint16_t>(row6+".projection_weight.f16",1152*1152));
  ZERO_ASSIGN(bias,read<float>(row6+".projection_bias.f32",1152));
  ZERO_ASSIGN(residual,read<float>(row6+".input.f32",count)); ZERO_ASSIGN(expected,read<float>(row6+".ffn_inp.f32",count));
  ZERO_ASSIGN(ctx,ZeContext::create()); ZERO_ASSIGN(attention_pack,Qwen4ZeKernel::load(*ctx,argv[1],"vl_attention_interleave_nr"));
  ZERO_ASSIGN(attention,Qwen4ZeKernel::load(*ctx,argv[1],"vl_attention_interleaved_nr128"));
  ZERO_ASSIGN(pack,Qwen4ZeKernel::load(*ctx,argv[1],"vl_attn_projection_pack"));
  ZERO_ASSIGN(project,Qwen4ZeKernel::load(*ctx,argv[1],"vl_attn_projection_packed"));
  if(attention_pack.kernel.info().spill_bytes || attention.kernel.info().spill_bytes || pack.kernel.info().spill_bytes || project.kernel.info().spill_bytes) return failure("kernel spills");
  ZERO_ASSIGN(qkvbuf,ZeBuffer::create(*ctx,count*3*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(wt,ZeBuffer::create(*ctx,weight.size()*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(bt,ZeBuffer::create(*ctx,bias.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(rt,ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(attnout,ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  const size_t padded=(count/1152+127)/128;
  ZERO_ASSIGN(kvscratch,ZeBuffer::create(*ctx,(16*padded*16*320+16*padded*8*576)*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(scratch,ZeBuffer::create(*ctx,count*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(out,ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(qkvbuf.mapped(),qkv.data(),qkvbuf.size())); ZERO_CHECK(ctx->copy(wt.mapped(),weight.data(),wt.size()));
  ZERO_CHECK(ctx->copy(bt.mapped(),bias.data(),bt.size())); ZERO_CHECK(ctx->copy(rt.mapped(),residual.data(),rt.size()));
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx,4));
  ZERO_CHECK(record_attention_interleaved(*ctx,batch,attention_pack.kernel,attention.kernel,{w,h},qkvbuf,kvscratch,attnout));
  ZERO_CHECK(record_attn_projection_packed(*ctx,batch,pack.kernel,project.kernel,{w,h},attnout,wt,bt,rt,scratch,out,2));
  ZERO_CHECK(batch.prepare()); std::vector<float> actual(count); std::cout << "sample,patches,microseconds\n";
  for(uint32_t i=0;i<samples+2;++i) {
    auto start=std::chrono::steady_clock::now(); ZERO_CHECK(batch.run()); auto end=std::chrono::steady_clock::now();
    ZERO_CHECK(ctx->copy(actual.data(),out.mapped(),out.size()));
    for(size_t j=0;j<count;++j) if(std::bit_cast<uint32_t>(actual[j])!=std::bit_cast<uint32_t>(expected[j]))
      return failure("output mismatch at "+std::to_string(j));
    if(i>=2) std::cout << i-2 << ',' << count/1152 << ',' << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
