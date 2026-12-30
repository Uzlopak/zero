// Q8_0 weights with two activation bytes per channel, including signed high bytes,
// partial token and output tiles, SiLU * up, and the zero block.
#include "format/q8_codec.hpp"
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <bit>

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
  const auto row=load("q8_xmx_row",128),verify=load("q8_xmx_verify",256);
  const auto u=[](uint32_t x){return ZeArg::u32(x);};
  std::mt19937 rng(1803);
  for (auto [m,k,n,flags]:std::array<std::array<uint32_t,4>,14>{{
      {8,512,40,5},{8,256,8,5},{16,256,40,5},{16,4096,2048,5},{24,512,136,7},{24,256,520,5},{24,256,528,7},{24,768,536,5},
      {40,256,1032,5},
      {480,2048,512,5},{512,4096,128,5},{1024,512,128,7},
      // Exercise shared-expert down with the independent 24-token arithmetic check.
      {1024,4096,128,5},{24,512,2048,7}}}) {
    auto raw=qwen4_test_blocks(rng,n*k/32,34,{0},0.001f);
    // Repeat a tile so we can check every output of a full prompt against the reference.
    const uint32_t distinct=m==480?16:n;
    const size_t tile=size_t(distinct)*k/32*34;
    for (size_t offset=tile;offset<raw.size();offset+=tile)
      std::copy_n(raw.data(),tile,raw.data()+offset);
    const auto p=test_value(pack_q8_tiles(raw,k));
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
    test_ok(batch.add("pack",pack.kernel,{qwen4_pack_groups(m,k),1,1},{128,1,1},{xb,ub,packed,step,u(m),u(k),u(flags)}));
    // As the engine records it: more than 512 tokens go in passes of 512 on the third axis.
    const std::array<uint32_t,3> passes{(std::min<uint32_t>(m,512)+15)/16,(n+511)/512,(m+511)/512};
    test_ok(batch.add("proj",proj.kernel,passes,{128,1,1},{packed,words,scales,out,step,u(m),u(k),u(n)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    // A recording made for m tokens also serves fewer: only the live tokens are written.
    if (m>512) for (const uint32_t live:{24u,600u}) {
      const auto fewer=qwen4_test_upload(*context,std::vector<uint32_t>{0,live,0,0});
      auto partial=qwen4_test_upload(*context,std::vector<float>((m+1)*n,guard));
      auto part=test_value(ZeBatch::create(*context,2));
      test_ok(part.add("pack",pack.kernel,{qwen4_pack_groups(m,k),1,1},{128,1,1},{xb,ub,packed,step,u(m),u(k),u(flags)}));
      test_ok(part.add("proj",proj.kernel,passes,{128,1,1},{packed,words,scales,partial,fewer,u(m),u(k),u(n)}));
      test_ok(part.prepare());
      test_ok(part.run());
      test_require(!std::memcmp(partial.mapped(),out.mapped(),size_t(live)*n*4),"fewer live tokens differ");
      for (size_t j=size_t(live)*n;j<size_t(m+1)*n;++j) test_require(partial.data<float>()[j]==guard,"live overrun");
    }
    // Verification packs eight rows but only the live prefix may reach the output.
    for (uint32_t live=2;live<=8;++live) {
      auto partial=qwen4_test_upload(*context,std::vector<float>(9*n,guard));
      auto check=test_value(ZeBatch::create(*context,2));
      test_ok(check.add("pack",pack.kernel,{qwen4_pack_groups(8,k),1,1},{128,1,1},
          {xb,ub,packed,step,u(8),u(k),u(flags)}));
      test_ok(check.add("verify",verify.kernel,{(n+31)/32,1,1},{32,1,1},
          {packed,words,scales,partial,step,u(live),u(k),u(n)}));
      test_ok(check.prepare());
      test_ok(check.run());
      test_require(!std::memcmp(partial.mapped(),out.mapped(),live*n*4),"verification differs from fast prefill");
      for (uint32_t j=live*n;j<9*n;++j) test_require(partial.data<float>()[j]==guard,"verification overrun");
    }
    test_ok(batch.run());
    // Compare a nonzero row with exactly the same activation and scale packing.
    if (m>8) {
      auto single=qwen4_test_upload(*context,std::vector<float>(n+8,guard));
      auto one=test_value(ZeBatch::create(*context,2));
      // Start from empty scratch so a skipped block cannot reuse an earlier pack.
      test_ok(context->fill_zero(packed.mapped(),packed.size()));
      const auto groups=qwen4_pack_groups(1,k);
      test_require(groups*512>=k && groups*512<k+512,"decode should pack just the first row");
      test_ok(one.add("pack",pack.kernel,{groups,1,1},{128,1,1},
          {ZeArg(xb,k*4),ZeArg(ub,k*4),packed,step,u(8),u(k),u(flags)}));
      test_ok(one.add("row",row.kernel,{(n+3)/4,1,1},{32,1,1},
          {packed,words,scales,single,step,u(8),u(k),u(n)}));
      test_ok(one.prepare());
      test_ok(one.run());
      test_require(!std::memcmp(single.mapped(),out.data<float>()+n,n*4),"single row differs from packed projection");
      for (uint32_t j=n;j<n+8;++j) test_require(single.data<float>()[j]==guard,"row overrun");
      test_ok(batch.run());
    }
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
    if (m==24) {
      // Check the exact dot against the original Q8_0 bytes and the packed
      // activation bits, independently of the projection's register layout.
      std::vector<uint32_t> a(packed.size()/4);
      test_ok(context->copy(a.data(),packed.mapped(),packed.size()));
      const uint32_t blocks=k/32;
      for (uint32_t t=0;t<m;++t) for (uint32_t r=0;r<n;++r) {
        float sum=0;
        for (uint32_t b=0;b<blocks;++b) {
          const auto* w=raw.data()+(r*blocks+b)*34;
          _Float16 scale;
          std::memcpy(&scale,w,2);
          const auto at=m*blocks+((t/8)*blocks+b)*128+(t%8)*8;
          int dot=0;
          for (uint32_t i=0;i<32;++i) {
            const auto shift=(i%4)*8;
            const auto hi=int8_t(a[at+i/4]>>shift);
            const auto lo=uint8_t(a[at+64+i/4]>>shift);
            dot+=(256*hi+lo)*int8_t(w[2+i]);
          }
          sum=std::fma(float(dot),float(scale)*std::bit_cast<float>(a[b*m+t]),sum);
        }
        test_require(std::bit_cast<uint32_t>(sum)==std::bit_cast<uint32_t>(y[t*n+r]),"A16 block arithmetic changed");
      }
      const std::vector<float> full(y,y+m*n);
      for (uint32_t live:{0u,1u,7u,8u,9u,15u,16u,17u,23u}) {
        step.data<uint32_t>()[1]=live;
        std::fill_n(out.data<float>(),(m+1)*n,guard);
        test_ok(batch.run());
        for (uint32_t j=0;j<(m+1)*n;++j)
          test_require(y[j]==(j<live*n?full[j]:guard),"A16 live token mask");
      }
    }
  }
}
