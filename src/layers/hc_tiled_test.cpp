// Compare fused packing and tiled HC down with separate combination and single-token decode.
#include "format/q8_codec.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <array>
#include <bit>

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
  const auto pack=load("hc_pack_f32"),down=load("hc_down_q8_m32");
  const auto& pi=pack.kernel.info();
  const auto& di=down.kernel.info();
  test_require(pi.registers==128 && pi.subgroup_size==8 && pi.local_bytes==64,"unexpected HC pack resources");
  test_require(di.registers==256 && di.subgroup_size==8 && di.local_bytes==2*16*32*8*sizeof(float),
               "unexpected HC down resources");
  const auto combine=load("hc_combine"),scalar=load("hc_down_q8");
  constexpr uint32_t capacity=136,width=2048,streams=4,wide=width*streams,n=260,rank=256;
  constexpr uint32_t sentinel=0x7fc0cd00u;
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
  const auto packed=test_value(pack_q8_rows(raw));
  const auto weights=upload(packed.payload),scales=upload(packed.scales);
  const auto u=[](uint32_t value){ return ZeArg::u32(value); };
  const auto f=[](float value){ return ZeArg::f32(value); };
  auto inject=upload(qwen4_test_noise(rng,size_t(capacity)*n,1.f));
  for (uint32_t m:{8u,16u,24u,32u,40u,48u,56u,64u,72u,128u}) {
    auto x=upload(residual_values),ref=upload(residual_values);
    auto norms=filled(capacity*streams),want_norms=filled(capacity*streams);
    auto low=filled(capacity*n),want_low=filled(capacity*n);
    auto products=filled(capacity*wide),want_products=filled(capacity*wide);
    auto batch=test_value(ZeBatch::create(*context,m+4));
    test_ok(batch.add("combine",combine.kernel,{width/128,m*streams,1},{128,1,1},
        {ref,block,ZeArg(inject,rank*4),u(width),u(streams),u(n)}));
    test_ok(batch.add("pack",pack.kernel,{m*streams,1,1},{128,1,1},
        {ref,weight,want_products,want_norms,block,inject,f(1e-6f),u(0)}));
    for (uint32_t t=0;t<m;t++)
      test_ok(batch.add("scalar",scalar.kernel,{n/2,1,1},{128,1,1},
          {ZeArg(ref,t*wide*4),weight,weights,scales,ZeArg(want_low,t*n*4),ZeArg(want_norms,t*streams*4),
           u(width),u(n),u(rank),f(0.25f),f(1e-6f)}));
    test_ok(batch.add("combine_pack",pack.kernel,{m*streams,1,1},{128,1,1},
        {x,weight,products,norms,block,inject,f(1e-6f),u(1)}));
    test_ok(batch.add("down",down.kernel,{(n+7)/8,(m+31)/32,1},{128,1,1},
        {products,norms,weights,scales,low,u(m)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const auto at=" for "+std::to_string(m)+" tokens";
    const auto combined=read(x),packed_bits=read(products);
    test_require(combined==read(ref),"combined residual changed"+at);
    test_require(packed_bits==read(want_products),"packed products changed"+at);
    for (uint32_t i=0;i<m*wide;++i) {
      const uint32_t slot=(i/128)*128+(i%16)*8+(i/16)%8;
      const float weighted=std::bit_cast<float>(combined[i])*scale[i%wide];
      test_require(packed_bits[slot]==std::bit_cast<uint32_t>(weighted),"HC pack changed an FP32 product");
    }
    test_require(packed_bits[m*wide]==sentinel,"HC pack wrote an inactive token"+at);
    test_require(read(norms)==read(want_norms),"norms changed"+at);
    const auto got=read(low),expected=read(want_low);
    for (uint32_t t=0;t<m;++t)
      for (uint32_t r=rank;r<n;++r)
        test_require(got[t*n+r]==expected[t*n+r],"partial gate tile changed"+at);
    test_require(got==expected,"down projection or guard changed"+at);
  }
}
