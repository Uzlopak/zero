// Q8_0 weights with two activation bytes per channel, including signed high bytes,
// partial token and output tiles, SiLU * up, and the zero block.
#include "format/q8_codec.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: q8_a16_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name,uint32_t grf) {
    auto kernel=test_value(Qwen4ZeKernel::load(*context,argv[1],name));
    const auto& info=kernel.kernel.info();
    test_require(info.registers==grf && info.subgroup_size==8 && !info.spill_bytes && !info.private_bytes,
        "unexpected Q8/A16 resources");
    return kernel;
  };
  const auto pack=load("q16_pack",128),proj=load("q8_xmx_a16",256);
  const auto u=[](uint32_t x){return ZeArg::u32(x);};
  std::mt19937 rng(1803);
  for (auto [m,k,n,flags]:std::array<std::array<uint32_t,4>,6>{{
      {8,256,8,5},{24,512,136,7},{480,2048,512,5},{512,4096,128,5},{1024,512,128,7},
      {1024,4096,128,5}}}) {
    auto raw=qwen4_test_blocks(rng,n*k/32,34,{0},0.001f);
    // Repeat a tile so we can check every output of a full prompt against the reference.
    const uint32_t distinct=m==480?16:n;
    const size_t tile=size_t(distinct)*k/32*34;
    for (size_t offset=tile;offset<raw.size();offset+=tile)
      std::copy_n(raw.data(),tile,raw.data()+offset);
    const auto p=test_value(pack_q8_rows(raw));
    const auto words=qwen4_test_upload(*context,p.payload),scales=qwen4_test_upload(*context,p.scales);
    auto x=qwen4_test_noise(rng,m*k,1.3f);
    const auto up=qwen4_test_noise(rng,m*k,1.3f);
    std::fill_n(x.data(),k,0.f);
    const auto xb=qwen4_test_upload(*context,x),ub=qwen4_test_upload(*context,up);
    const auto step=qwen4_test_upload(*context,std::vector<uint32_t>{0,m,0,0});
    const auto packed=test_value(ZeBuffer::create(*context,size_t(m)*k/32*68,ZeMemory::device));
    constexpr float guard=321.f;
    auto out=qwen4_test_upload(*context,std::vector<float>((m+1)*n,guard));
    auto batch=test_value(ZeBatch::create(*context,2));
    test_ok(batch.add("pack",pack.kernel,{m*k/512,1,1},{128,1,1},{xb,ub,packed,step,u(m),u(k),u(flags)}));
    test_ok(batch.add("proj",proj.kernel,{(m+15)/16,(n+127)/128,1},{64,1,1},
        {packed,words,scales,out,step,u(m),u(k),u(n)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    if (flags&2) for (size_t j=0;j<x.size();++j) x[j]=x[j]/(1+std::exp(-x[j]))*up[j];
    const auto y=out.data<float>();
    for (size_t j=0;j<(m+1)*n;++j)
      test_require(j>=m*n?y[j]==guard:std::isfinite(y[j]) && y[j]!=guard,"A16 output coverage");
    test_require(std::all_of(y,y+n,[](float v){return v==0.f;}),"zero activation block");
    double error=0,norm=0;
    for (uint32_t t=1;t<m;++t) {
      if (distinct==n && t>16 && t+8<m && t%37) continue;
      const auto expected=qwen4_test_mul(GgufType::Q8_0,std::span(raw).first(tile),std::span(x).subspan(t*k,k),distinct);
      for (uint32_t j=0;j<n;++j) {
        if (j>=distinct) test_require(y[t*n+j]==y[t*n+j%distinct],"repeated Q8_0 row differs");
        const double want=expected[j%distinct],delta=y[t*n+j]-want;
        norm+=want*want;
        error+=delta*delta;
      }
    }
    test_require(norm>0 && std::sqrt(error/norm)<5e-5,"Q8/A16 projection relative RMS error");
  }
}
