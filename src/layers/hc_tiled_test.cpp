// Compare fused packing and tiled HC down with separate combination and single-token decode. The one-token, short and
// long down kernels give the same bits.
#include "format/q8_codec.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: hc_tiled_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name) {
    auto loaded=test_value(Qwen4ZeKernel::load(*context,argv[1],name));
    test_require(!loaded.kernel.info().spill_bytes && !loaded.kernel.info().private_bytes,
        std::string(name)+" uses scratch");
    return loaded;
  };
  const auto pack=load("hc_pack"),down=load("hc_down_prefill"),wide_down=load("hc_down_prefill_long");
  const auto& pi=pack.kernel.info();
  const auto& di=down.kernel.info();
  test_require(pi.registers==128 && pi.subgroup_size==8 && pi.local_bytes==64,"unexpected HC pack resources");
  test_require(di.registers==256 && di.subgroup_size==8 && di.local_bytes==8192,"unexpected HC down resources");
  const auto combine=load("hc_combine"),scalar=load("hc_down_decode");
  constexpr uint32_t capacity=136,width=2048,streams=4,wide=width*streams,n=260,rank=256;
  constexpr uint32_t sentinel=0x7fc0cd00u;
  // hc_pack and moe_hc_pack write the product x*w below this many tokens. The down kernels read the residual.
  constexpr uint32_t copy_below=128;
  std::mt19937 rng(193);
  const auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(*context,bytes,ZeMemory::device)); };
  const auto upload=[&]<class T>(const std::vector<T>& values) {
    auto buffer=device(values.size()*sizeof(T));
    test_ok(context->copy(buffer.mapped(),values.data(),buffer.size()));
    return buffer;
  };
  const auto read=[&](const ZeBuffer& buffer) {
    auto shared=test_value(ZeBuffer::create(*context,buffer.size()));
    test_ok(context->copy(shared.mapped(),buffer.mapped(),buffer.size()));
    std::vector<uint32_t> bits(buffer.size()/4);
    std::memcpy(bits.data(),shared.mapped(),buffer.size());
    return bits;
  };
  const auto filled=[&](size_t words) { return upload(std::vector<uint32_t>(words,sentinel)); };
  const auto residual_values=qwen4_test_noise(rng,size_t(capacity)*wide,2.f);
  const auto scale=qwen4_test_noise(rng,wide,1.5f);
  const auto weight=upload(scale);
  const auto block=upload(qwen4_test_noise(rng,size_t(capacity)*width,0.2f));
  const auto raw=qwen4_test_blocks(rng,size_t(n)*wide/32,34,{0},0.001f);
  const auto packed=test_value(pack_q8_interleaved(raw,wide));
  const auto weights=upload(packed.payload),scales=upload(packed.scales);
  const auto u=[](uint32_t value){ return ZeArg::u32(value); };
  const auto f=[](float value){ return ZeArg::f32(value); };
  auto inject=upload(qwen4_test_noise(rng,size_t(capacity)*n,1.f));
  const auto sum=load("moe_sum"),fused=load("moe_hc_pack");
  const auto& fi=fused.kernel.info();
  test_require(fi.registers==128 && fi.subgroup_size==8 && fi.local_bytes==256,"unexpected MoE pack resources");
  auto shared_values=qwen4_test_noise(rng,size_t(capacity)*width,1.f);
  const auto experts=upload(qwen4_test_noise(rng,size_t(capacity)*8*width,2.f));
  auto slots=qwen4_test_noise(rng,size_t(capacity)*16,0.3f);
  auto gates=qwen4_test_noise(rng,size_t(capacity)*16,5.f);
  gates[16]=120.f;
  gates[32]=-120.f;
  gates[48]=-65.f;
  // A numerator equal to the gate denominator must divide to exactly one.
  // Cover adjacent FP32 values around the GPU exponential and suppress routed terms.
  auto initial=residual_values;
  for (uint32_t t=4;t<capacity;t+=2) {
    std::fill_n(initial.begin()+t*wide,wide,0.f);
    std::fill_n(slots.begin()+t*16+8,8,0.f);
    const uint32_t bits=std::bit_cast<uint32_t>(1.f+std::exp(-gates[t*16]));
    for (uint32_t j=0;j<9;++j) shared_values[t*width+j]=std::bit_cast<float>(bits+j-4);
  }
  const auto shared=upload(shared_values),routes=upload(slots),gate=upload(gates);
  for (uint32_t m:{1u,8u,17u,127u,128u}) {
    auto x=upload(initial),ref=upload(initial);
    auto norms=filled(capacity*streams),want_norms=filled(capacity*streams);
    auto products=filled(capacity*wide),want_products=filled(capacity*wide);
    auto intermediate=filled(capacity*width);
    auto batch=test_value(ZeBatch::create(*context,3));
    test_ok(batch.add("sum",sum.kernel,{width/128,m,1},{128,1,1},
        {shared,gate,experts,routes,intermediate,u(width),u(8)}));
    test_ok(batch.add("pack",pack.kernel,{m*streams,1,1},{128,1,1},
        {ref,weight,want_products,want_norms,intermediate,inject,f(1e-6f),u(1)}));
    test_ok(batch.add("fused",fused.kernel,{m,1,1},{128,1,1},
        {x,weight,products,norms,shared,inject,gate,experts,routes,f(1e-6f)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const auto at=" for "+std::to_string(m)+" tokens";
    test_require(read(x)==read(ref),"MoE residual or guard changed"+at);
    const auto copy=read(products);
    test_require(copy==read(want_products),"MoE products or guard changed"+at);
    test_require((copy==std::vector<uint32_t>(capacity*wide,sentinel))==(m>=copy_below),"MoE packed copy"+at);
    test_require(read(norms)==read(want_norms),"MoE norms or guard changed"+at);
  }
  for (uint32_t m:{8u,16u,24u,32u,40u,48u,56u,64u,72u,120u,128u,136u}) {
    const bool copies=m<copy_below;
    auto x=upload(residual_values),ref=upload(residual_values);
    auto norms=filled(capacity*streams),want_norms=filled(capacity*streams);
    auto low=filled(capacity*n),want_low=filled(capacity*n),gate_rows=filled(capacity*n),tiles=filled(capacity*rank);
    auto products=filled(capacity*wide),want_products=filled(capacity*wide);
    auto batch=test_value(ZeBatch::create(*context,m+5));
    test_ok(batch.add("combine",combine.kernel,{width/128,m*streams,1},{128,1,1},
        {ref,block,ZeArg(inject,rank*4),u(width),u(streams),u(n)}));
    test_ok(batch.add("pack",pack.kernel,{m*streams,1,1},{128,1,1},
        {ref,weight,want_products,want_norms,block,inject,f(1e-6f),u(0)}));
    for (uint32_t t=0;t<m;t++)
      test_ok(batch.add("scalar",scalar.kernel,{(n+7)/8,1,1},{64,1,1},
          {ZeArg(ref,t*wide*4),weight,weights,scales,ZeArg(want_low,t*n*4),ZeArg(want_norms,t*streams*4),
           u(width),u(n),u(rank),f(0.25f),f(1e-6f)}));
    test_ok(batch.add("combine_pack",pack.kernel,{m*streams,1,1},{128,1,1},
        {x,weight,products,norms,block,inject,f(1e-6f),u(1)}));
    // The short down reads the residual and the norm weights itself.
    test_ok(batch.add("down",down.kernel,{(n+15)/16,(m+7)/8,1},{128,1,1},
        {x,norms,weights,scales,low,u(m),low,u(0),weight}));
    test_ok(batch.add("tiled",down.kernel,{(n+15)/16,(m+7)/8,1},{128,1,1},
        {x,norms,weights,scales,gate_rows,u(m),tiles,u(1),weight}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const auto at=" for "+std::to_string(m)+" tokens";
    const auto combined=read(x),packed_bits=read(products);
    test_require(combined==read(ref),"combined residual changed"+at);
    test_require(packed_bits==read(want_products),"packed products changed"+at);
    test_require(read(norms)==read(want_norms),"norms changed"+at);
    if (!copies) {
      test_require(packed_bits==std::vector<uint32_t>(capacity*wide,sentinel),"HC pack wrote a packed copy"+at);
    } else {
      for (uint32_t i=0;i<m*wide;++i) {
        const uint32_t slot=(i/128)*128+(i%16)*8+(i/16)%8;
        const float weighted=std::bit_cast<float>(combined[i])*scale[i%wide];
        test_require(packed_bits[slot]==std::bit_cast<uint32_t>(weighted),"HC pack changed an FP32 product");
      }
      test_require(packed_bits[m*wide]==sentinel,"HC pack wrote an inactive token"+at);
    }
    const auto got=read(low),expected=read(want_low);
    for (uint32_t t=0;t<m;++t)
      for (uint32_t r=rank;r<n;++r)
        test_require(got[t*n+r]==expected[t*n+r],"partial gate tile changed"+at);
    test_require(got==expected,"down projection or guard changed"+at);
    // Tiles hold value r of eight tokens side by side. Only the gates stay in the row-major buffer.
    std::vector<uint32_t> want_gates(capacity*n,sentinel),want_tiles(capacity*rank,sentinel);
    for (uint32_t t=0;t<m;++t)
      for (uint32_t r=0;r<n;++r)
        (r<rank?want_tiles[t/8*8*rank+r*8+t%8]:want_gates[t*n+r])=expected[t*n+r];
    test_require(read(tiles)==want_tiles,"tiled down projection or guard changed"+at);
    test_require(read(gate_rows)==want_gates,"gates beside the tiles changed"+at);
  }
  // The long kernel adds in the same order, so the two give the same bits, with any output order and any size of the
  // recording. An NVFP4 cache rests on this: a prompt of any length gives the bits of generation.
  const auto& li=wide_down.kernel.info();
  test_require(li.registers==256 && li.subgroup_size==8 && li.local_bytes==65536,"unexpected long HC down resources");
  for (uint32_t m:{1u,8u,12u,40u,72u,128u}) {
    const auto residual=upload(qwen4_test_noise(rng,size_t(capacity)*wide,1.f));
    const auto norms=upload(qwen4_test_noise(rng,size_t(capacity)*streams,1.f));
    const auto want=filled(capacity*n),low=filled(capacity*n),again=filled(capacity*n),tiles=filled(capacity*rank),recorded=filled(capacity*n),gate_only=filled(capacity*n);
    const auto fewer=filled(capacity*n),fewer_tiles=filled(capacity*rank),fewer_gates=filled(capacity*n);
    auto batch=test_value(ZeBatch::create(*context,7));
    const auto add_long=[&](const ZeBuffer& y,uint32_t tokens,uint32_t groups,const ZeBuffer& ranks,uint32_t tiled) {
      test_ok(batch.add("long",wide_down.kernel,{1,groups,1},{256,1,1},
          {residual,norms,weights,scales,y,u(tokens),ranks,u(tiled),weight}));
    };
    const auto add_short=[&](const ZeBuffer& y,uint32_t tokens,const ZeBuffer& ranks,uint32_t tiled) {
      test_ok(batch.add("short",down.kernel,{(n+15)/16,(m+7)/8,1},{128,1,1},
          {residual,norms,weights,scales,y,u(tokens),ranks,u(tiled),weight}));
    };
    add_short(want,m,want,0);
    // The engine records 1,024 tokens for the short one too. It only ever gives it multiples of eight.
    if (m%8==0) {
      add_short(fewer,128,fewer,0);
      add_short(fewer_gates,128,fewer_tiles,1);
    }
    add_long(low,m,(m+31)/32,low,0);
    add_long(again,m,4,again,0);  // surplus groups do nothing
    add_long(gate_only,m,(m+31)/32,tiles,1);
    add_long(recorded,128,(m+31)/32,recorded,0);  // the engine records 1,024 tokens and starts fewer groups
    test_ok(batch.prepare());
    test_ok(batch.run());
    const auto at=" for "+std::to_string(m)+" tokens";
    const auto expected=read(want),got=read(low),side=read(gate_only),tile=read(tiles),more=read(recorded);
    test_require(got==read(again),"surplus groups changed the long HC down"+at);
    double squares=0;
    for (uint32_t i=0;i<m*n;++i) squares+=std::pow(double(std::bit_cast<float>(expected[i])),2);
    const double limit=4e-6*std::sqrt(squares/(m*n));
    for (uint32_t t=0;t<m;++t)
      for (uint32_t r=0;r<n;++r) {
        const uint32_t bits=got[t*n+r];
        test_require(more[t*n+r]==expected[t*n+r],"the short and the long HC down differ"+at);
        test_require((r<rank?tile[t/8*8*rank+r*8+t%8]:side[t*n+r])==bits,"tiled long HC down changed"+at);
        // The long kernel adds its partial sums only in groups of whole tiles, so another count it is given may round
        // differently. The engine gives it multiples of eight.
        if (m%8==0) test_require(bits==expected[t*n+r],"long HC down depends on the recorded size"+at);
        else test_require(std::fabs(double(std::bit_cast<float>(bits))-std::bit_cast<float>(expected[t*n+r]))<=limit,
                          "long HC down is off"+at);
      }
    for (uint32_t i=m*n;i<capacity*n;++i)
      test_require(expected[i]==sentinel && got[i]==sentinel && side[i]==sentinel,"HC down wrote past the end"+at);
    for (uint32_t i=(m+7)/8*8*rank;i<capacity*rank;++i) test_require(tile[i]==sentinel,"long HC down wrote past the tiles"+at);
    if (m%8) continue;
    const auto few=read(fewer),few_tile=read(fewer_tiles),few_gates=read(fewer_gates);
    test_require(few==expected,"short HC down depends on the recorded size"+at);
    for (uint32_t t=0;t<m;++t)
      for (uint32_t r=0;r<n;++r)
        test_require((r<rank?few_tile[t/8*8*rank+r*8+t%8]:few_gates[t*n+r])==expected[t*n+r],"tiled short HC down changed"+at);
    for (uint32_t i=m*rank;i<capacity*rank;++i) test_require(few_tile[i]==sentinel,"short HC down wrote past the tiles"+at);
    for (uint32_t i=m*n;i<capacity*n;++i) test_require(few_gates[i]==sentinel,"short HC down wrote past the gates"+at);
  }
  // Groups past the last token, and a call without tokens, must return without a write.
  const auto residual=upload(qwen4_test_noise(rng,size_t(capacity)*wide,1.f));
  const auto norms=upload(qwen4_test_noise(rng,size_t(capacity)*streams,1.f));
  for (uint32_t m:{0u,3u,8u,32u,40u}) {
    const auto low=filled(capacity*n),want=filled(capacity*n);
    auto batch=test_value(ZeBatch::create(*context,2));
    if (m) test_ok(batch.add("exact",down.kernel,{(n+15)/16,(m+7)/8,1},{128,1,1},
        {residual,norms,weights,scales,want,u(m),want,u(0),weight}));
    test_ok(batch.add("surplus",down.kernel,{(n+15)/16,6,1},{128,1,1},
        {residual,norms,weights,scales,low,u(m),low,u(0),weight}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const auto got=read(low);
    test_require(got==read(want),"HC down wrote past "+std::to_string(m)+" tokens");
    for (uint32_t i=m*n;i<capacity*n;++i) test_require(got[i]==sentinel,"HC down wrote past "+std::to_string(m)+" tokens");
  }
}
