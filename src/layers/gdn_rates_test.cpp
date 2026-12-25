// The DeltaNet gate projections consume the Q5_K activation tiles, including their rounding errors.
#include "format/q8_codec.hpp"
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <cstring>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: gdn_rates_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto pack=test_value(Qwen4ZeKernel::load(*context,argv[1],"f16_pack_tiled"));
  const auto rates=test_value(Qwen4ZeKernel::load(*context,argv[1],"gdn_rates"));
  const auto decode=test_value(Qwen4ZeKernel::load(*context,argv[1],"gdn_rates_decode"));
  for (const auto* kernel:{&rates,&decode}) {
    const auto info=kernel->kernel.info();
    test_require(info.subgroup_size==8 && info.registers==128 && info.local_bytes==4096 &&
        !info.spill_bytes && !info.private_bytes,"unexpected GDN rates resources");
  }
  std::mt19937 rng(1803);
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  constexpr uint32_t heads=32,k=2048;
  auto raw=qwen4_test_blocks(rng,2*heads*k/32,34,{0},0.001f);
  // Two weights of opposite sign cancel the rounded halves exactly. Only the
  // rounding error survives, in opposite halves of the beta and alpha tiles.
  constexpr size_t row_bytes=k/32*34;
  for (const size_t row:{0u,2*heads-1}) {
    auto* w=raw.data()+row*row_bytes;
    std::fill_n(w,row_bytes,uint8_t{0});
    w[1]=0x3c;
    w[2]=1;
    w[3]=0xff;
  }
  const auto packed=test_value(pack_q8_tiles(raw,k));
  const auto weights=qwen4_test_upload(*context,packed.payload),scales=qwen4_test_upload(*context,packed.scales);
  for (const uint32_t m:{8u,24u,480u,1024u}) {
    auto x=qwen4_test_noise(rng,size_t(m)*k,1.3f);
    test_require(x.size()>=2,"missing cancellation pair");
    x[0]=1.f+0x1p-12f;
    x[1]=1.f;
    const auto input=qwen4_test_upload(*context,x);
    const auto high=test_value(ZeBuffer::create(*context,size_t(m)*k*2,ZeMemory::device));
    const auto low=test_value(ZeBuffer::create(*context,size_t(m)*k*2,ZeMemory::device));
    constexpr float guard=321.f;
    const std::vector<float> filled(size_t(m+1)*heads,guard);
    auto beta=qwen4_test_upload(*context,filled),alpha=qwen4_test_upload(*context,filled);
    auto batch=test_value(ZeBatch::create(*context,2));
    test_ok(batch.add("pack",pack.kernel,{qwen4_pack_groups(m,k),1,1},{128,1,1},{input,high,low,u(m),u(k)}));
    test_ok(batch.add("rates",rates.kernel,{4,m/8,1},{64,1,1},{high,low,weights,scales,beta,alpha}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    if (m==8) {
      // Decode writes only the first row of each eight-row tile. Stale
      // padding must not contribute to either recurrent gate.
      auto b=qwen4_test_upload(*context,filled),a=qwen4_test_upload(*context,filled);
      test_ok(context->fill_zero(high.mapped(),high.size()));
      test_ok(context->fill_zero(low.mapped(),low.size()));
      auto one=test_value(ZeBatch::create(*context,2));
      test_ok(one.add("pack row",pack.kernel,{qwen4_pack_groups(1,k),1,1},{128,1,1},{input,high,low,u(m),u(k)}));
      test_ok(one.add("rates",rates.kernel,{4,1,1},{64,1,1},{high,low,weights,scales,b,a}));
      test_ok(one.prepare());
      test_ok(one.run());
      test_require(!std::memcmp(b.mapped(),beta.mapped(),heads*4) && !std::memcmp(a.mapped(),alpha.mapped(),heads*4),
          "single-row packing changed the recurrent gates");
      // Plain decoding runs gdn_rates_decode on the same tiles: every row, the same bits.
      auto wantb=qwen4_test_upload(*context,filled),wanta=qwen4_test_upload(*context,filled);
      auto gotb=qwen4_test_upload(*context,filled),gota=qwen4_test_upload(*context,filled);
      auto both=test_value(ZeBatch::create(*context,2));
      test_ok(both.add("rates",rates.kernel,{4,1,1},{64,1,1},{high,low,weights,scales,wantb,wanta}));
      test_ok(both.add("rates decode",decode.kernel,{4,1,1},{64,1,1},{high,low,weights,scales,gotb,gota}));
      test_ok(both.prepare());
      test_ok(both.run());
      test_require(!std::memcmp(gotb.mapped(),wantb.mapped(),filled.size()*4) &&
          !std::memcmp(gota.mapped(),wanta.mapped(),filled.size()*4),"gdn_rates_decode differs from gdn_rates");
    }
    test_require(beta.data<float>()[0]==0x1p-12f && alpha.data<float>()[heads-1]==0x1p-12f,
        "lost the low activation plane");
    for (uint32_t t=0;t<m;++t) {
      // Sample all tile lanes and both boundaries, without doing a full model-sized CPU projection.
      if (t>=16 && t+8<m && t%71) continue;
      const auto expected=qwen4_test_mul(GgufType::Q8_0,raw,std::span(x).subspan(size_t(t)*k,k),2*heads);
      qwen4_test_close("beta",{beta.data<float>()+t*heads,heads},std::span(expected).first(heads));
      qwen4_test_close("alpha",{alpha.data<float>()+t*heads,heads},std::span(expected).last(heads));
    }
    for (size_t i=0;i<filled.size();++i) for (const float v:{beta.data<float>()[i],alpha.data<float>()[i]})
      test_require(i>=size_t(m)*heads?v==guard:std::isfinite(v) && v!=guard,"rates output coverage");
  }
}
