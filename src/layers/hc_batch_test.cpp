// Feed the FP32 packer's norms to HC up and compare the mixed rows with the CPU reference.
#include "reference/ops.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <cstring>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_hc_batch_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(*context,argv[1],name)); };
  const auto pack=load("hc_pack"), up_mix=load("hc_up_mix_8");
  // One token, and prompt pieces from 16 tokens: 32 tokens and 64 channels a group of 64. Both unpacked here.
  const auto single=load("hc_up_mix_1"), fast=load("hc_up_mix_32");
  // The unpacked mix of pieces below 49 tokens: 16 tokens and 32 channels a group of 128.
  const auto brief=load("hc_up_mix_16");
  const auto& info=single.kernel.info();
  test_require(info.registers==128 && info.subgroup_size==8 && info.local_bytes==256 && !info.spill_bytes && !info.private_bytes,"HC row resources");
  test_require(fast.kernel.info().registers==256 && fast.kernel.info().subgroup_size==8 &&
      !fast.kernel.info().spill_bytes && !fast.kernel.info().private_bytes,"HC prompt mix resources");
  test_require(brief.kernel.info().registers==128 && brief.kernel.info().subgroup_size==8 &&
      !brief.kernel.info().spill_bytes && !brief.kernel.info().private_bytes,"HC short mix resources");
  // Thirteen tokens: the up projection's last token tile is partly filled.
  constexpr uint32_t m=13, width=2048, streams=4, rank=256, lows=rank+streams, wide=width*streams;
  constexpr float epsilon=1e-6f;
  std::mt19937 rng(5);
  const auto residual=qwen4_test_noise(rng,size_t(m)*wide,2.f), weight=qwen4_test_noise(rng,wide,1.5f);
  const auto low=qwen4_test_noise(rng,size_t(m)*lows,1.f);
  // hc_up_mix_32 reads the rank rows in tiles: value r of eight tokens side by side.
  std::vector<float> tiles(size_t((m+7)/8)*8*rank);
  for (size_t t=0;t<m;++t)
    for (size_t r=0;r<rank;++r) tiles[t/8*8*rank+r*8+t%8]=low[t*lows+r];
  // Q6_K blocks are 210 bytes; the GPU pads them to 212.
  const auto padded=qwen4_test_blocks(rng,wide,212,{208},0.001f);
  std::vector<uint8_t> blocks(size_t(wide)*210);
  for (uint32_t r=0;r<wide;++r) std::memcpy(blocks.data()+size_t(r)*210,padded.data()+size_t(r)*212,210);
  const auto residual_b=qwen4_test_upload(*context,residual), weight_b=qwen4_test_upload(*context,weight);
  const auto low_b=qwen4_test_upload(*context,low), up_b=qwen4_test_upload(*context,padded);
  const auto tiles_b=qwen4_test_upload(*context,tiles);
  const auto zeros=[&](size_t bytes) {
    auto buffer=test_value(ZeBuffer::create(*context,bytes));
    std::memset(buffer.mapped(),0,bytes);
    return buffer;
  };
  auto products=zeros(size_t(m)*wide*4), norms=zeros(size_t(m)*streams*4);
  auto mixed=zeros(size_t(m+1)*width*4);
  const auto u=ZeArg::u32;
  auto one=zeros((width+8)*4), prefill=zeros(size_t((m+31)/32)*32*width*4);
  auto part=zeros(size_t((m+15)/16)*16*width*4);
  // The planes of `packed`, which these unpacked dispatches leave alone.
  auto plane=zeros(16384), plane_lo=zeros(16384);
  // The prompt mix takes the live token count from the second word of a step header.
  auto count=zeros(16);
  count.data<uint32_t>()[1]=m;
  auto batch=test_value(ZeBatch::create(*context,5));
  test_ok(batch.add("hc_pack",pack.kernel,{streams*m,1,1},{128,1,1},
      {residual_b,weight_b,products,norms,mixed,low_b,ZeArg::f32(epsilon),u(0)}));
  test_ok(batch.add("hc_up_mix_8",up_mix.kernel,{(m+7)/8,width/32,1},{128,1,1},
      {low_b,up_b,residual_b,weight_b,norms,mixed,u(m),u(width),u(lows)}));
  test_ok(batch.add("hc_up_mix_32",fast.kernel,{1,width/64,1},{64,1,1},
      {tiles_b,up_b,residual_b,weight_b,norms,prefill,plane,u(m),u(width),u(rank),u(0),ZeArg(count,4)}));
  test_ok(batch.add("hc_up_mix_16",brief.kernel,{(m+15)/16,width/32,1},{128,1,1},
      {tiles_b,up_b,residual_b,weight_b,norms,part,u(m),u(width),u(rank)}));
  test_ok(batch.add("hc_up_mix_1",single.kernel,{1,width/16,1},{64,1,1},
      {low_b,up_b,residual_b,weight_b,norms,one,u(1),u(width),u(lows),plane,plane_lo,u(0)}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_require(!std::memcmp(mixed.mapped(),prefill.mapped(),m*width*4),"HC prefill variants differ");
  for (size_t j=size_t(m)*width;j<prefill.size()/4;++j) test_require(prefill.data<float>()[j]==0.f,"HC prompt mix overrun");
  test_require(!std::memcmp(part.mapped(),prefill.mapped(),m*width*4),"HC short mix differs from prefill");
  for (size_t j=size_t(m)*width;j<part.size()/4;++j) test_require(part.data<float>()[j]==0.f,"HC short mix overrun");
  for (const auto* p:{&plane,&plane_lo})
    for (size_t j=0;j<p->size()/4;++j) test_require(p->data<uint32_t>()[j]==0,"HC unpacked mix wrote an FP16 plane");
  test_require(!std::memcmp(prefill.mapped(),one.mapped(),width*4),"HC row differs from prefill");
  for (size_t j=width;j<width+8;++j) test_require(one.data<float>()[j]==0.f,"HC row overrun");
  // Every token's mix: its streams normed, the gates from its low-rank values, the mix.
  for (uint32_t t=0;t<m;++t) {
    std::vector<float> n(residual.begin()+size_t(t)*wide,residual.begin()+size_t(t+1)*wide), mix(width);
    test_ok(qwen4_stream_norm(n,weight,streams,epsilon));
    const auto gate=qwen4_test_mul(GgufType::Q6_K,blocks,std::span(low).subspan(size_t(t)*lows,rank),wide);
    test_ok(qwen4_hc_mix(n,gate,mix));
    qwen4_test_close("mixed, token "+std::to_string(t),{mixed.data<float>()+size_t(t)*width,width},mix);
  }
  for (uint32_t i=0;i<width;++i)
    test_require(mixed.data<float>()[size_t(m)*width+i]==0.f,"HC up wrote an inactive token");
}
