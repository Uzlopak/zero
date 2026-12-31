// Tiled activation loads against the existing native Q5_K kernel bit for bit and an independent CPU decode.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <cstring>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_dense_q5k_batch_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(*context,argv[1],name)); };
  const auto pack=load("f16_pack"), tiled_pack=load("f16_pack_tiled");
  const auto original=load("dense_q5k_f16"), candidate=load("dense_q5k_prefill");
  const auto single=load("dense_q5k_row");
  const auto verify=load("dense_q5k_verify");
  const auto& vi=verify.kernel.info();
  test_require(vi.registers==256 && vi.subgroup_size==8 && !vi.spill_bytes && !vi.private_bytes,
               "Q5_K verification needs SIMD8 and 256 GRFs without scratch");
  const auto& info=single.kernel.info();
  test_require(info.registers==128 && info.subgroup_size==8 && !info.spill_bytes && !info.private_bytes,
               "Q5_K row needs SIMD8 and 128 GRFs without scratch");
  test_require(candidate.kernel.info().spill_bytes==0,"tiled Q5_K must not spill registers");
  test_require(candidate.kernel.info().subgroup_size==8,"tiled Q5_K uses SIMD8");
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  std::mt19937 rng(71);
  constexpr uint32_t n=256;
  constexpr size_t offset=128;
  for (const uint32_t m:{8u,70u,512u}) for (const uint32_t k:{256u,2048u}) {
    const uint32_t padded_m=(m+7)/8*8;
    const auto weights=qwen4_test_blocks(rng,size_t(n)*k/256,176,{0,2},0.002f);
    const auto x=qwen4_test_noise(rng,size_t(m)*k,1.f);
    // Nonzero views exercise base offsets; 70 tokens exercises both partial workgroups and partial tiles.
    std::vector<uint8_t> padded(offset+weights.size(),0);
    std::memcpy(padded.data()+offset,weights.data(),weights.size());
    const auto wb=qwen4_test_upload(*context,padded);
    test_ok(qwen4_ze_interleave_q5k(weights,n,k,std::span(padded).subspan(offset)));
    const auto mixed=qwen4_test_upload(*context,padded), xb=qwen4_test_upload(*context,x);
    const auto buffer=[&](size_t bytes) { return test_value(ZeBuffer::create(*context,offset+bytes)); };
    auto high=buffer(size_t(m)*k*2), low=buffer(size_t(m)*k*2);
    auto tiled_high=buffer(size_t(padded_m)*k*2), tiled_low=buffer(size_t(padded_m)*k*2);
    // Rows up to the end of the last group of 64 tokens and beyond: a store for a token past the batch lands here.
    auto expected=buffer(size_t(m+64)*n*4), got=buffer(size_t(m+64)*n*4);
    std::vector<float> sentinel(expected.size()/4,99.f);
    std::memcpy(expected.mapped(),sentinel.data(),expected.size());
    std::memcpy(got.mapped(),sentinel.data(),got.size());
    auto batch=test_value(ZeBatch::create(*context,4));
    test_ok(batch.add("f16_pack",pack.kernel,{m*k/256,1,1},{128,1,1},
        {xb,xb,ZeArg(high,offset),ZeArg(low,offset),u(2)}));
    test_ok(batch.add("f16_pack_tiled",tiled_pack.kernel,{qwen4_pack_groups(padded_m,k),1,1},{128,1,1},
        {xb,ZeArg(tiled_high,offset),ZeArg(tiled_low,offset),u(m),u(k)}));
    test_ok(batch.add("baseline Q5_K",original.kernel,{(m+63)/64,n/128,1},{128,1,1},
        {ZeArg(high,offset),ZeArg(low,offset),ZeArg(wb,offset),ZeArg(expected,offset),u(m),u(k),u(n)}));
    test_ok(batch.add("tiled Q5_K",candidate.kernel,{(m+63)/64,(n+255)/256,1},{128,1,1},
        {ZeArg(tiled_high,offset),ZeArg(tiled_low,offset),ZeArg(mixed,offset),ZeArg(got,offset),u(m),u(k),u(n)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    for (size_t j=offset/4+size_t(m)*n;j<expected.size()/4;++j)
      test_require(expected.data<float>()[j]==99.f,"f16 Q5_K wrote a token past the batch");
    test_require(std::memcmp(got.mapped(),expected.mapped(),got.size())==0,"tiled Q5_K changed output bits");
    if (k==2048) {
      // Start at the last tile, including a nonzero offset and a partial tile for m=70.
      const uint32_t t=padded_m-8;
      auto one=buffer(n*4+32);
      std::memcpy(one.mapped(),sentinel.data(),one.size());
      auto decode=test_value(ZeBatch::create(*context,1));
      test_ok(decode.add("row Q5_K",single.kernel,{n/32,1,1},{32,1,1},
          {ZeArg(tiled_high,offset+t*k*2),ZeArg(tiled_low,offset+t*k*2),ZeArg(mixed,offset),ZeArg(one,offset)}));
      test_ok(decode.prepare());
      test_ok(decode.run());
      test_require(std::memcmp(one.data<float>()+offset/4,got.data<float>()+offset/4+t*n,n*4)==0 &&
                   std::memcmp(one.mapped(),sentinel.data(),offset)==0,"row Q5_K differs from fast prefill");
      test_require(std::memcmp(one.data<float>()+offset/4+n,sentinel.data(),32)==0,"row Q5_K overwrote guard");
      auto partial=buffer(9*n*4);
      for (uint32_t live=2;live<=std::min(8u,m-t);++live) {
        std::fill_n(partial.data<float>(),partial.size()/4,99.f);
        auto check=test_value(ZeBatch::create(*context,1));
        test_ok(check.add("verify Q5_K",verify.kernel,{n/32,1,1},{32,1,1},
            {ZeArg(tiled_high,offset+t*k*2),ZeArg(tiled_low,offset+t*k*2),ZeArg(mixed,offset),
             ZeArg(partial,offset),u(n),u(live)}));
        test_ok(check.prepare());
        test_ok(check.run());
        test_require(!std::memcmp(partial.data<float>()+offset/4,got.data<float>()+offset/4+t*n,live*n*4),
                     "verification Q5_K differs from fast prefill");
        for (size_t j=0;j<partial.size()/4;++j)
          if (j<offset/4 || j>=offset/4+live*n) test_require(partial.data<float>()[j]==99.f,"verification guard");
      }
    }
    for (uint32_t t=0;t<padded_m;++t) for (uint32_t p=0;p<k/2;++p) {
      const size_t from=offset/4+size_t(std::min(t,m-1))*(k/2)+p;
      const size_t to=offset/4+size_t(t/8)*(k*4)+(p/16)*128+(p%16/8)*64+(t%8)*8+p%8;
      test_require(tiled_high.data<uint32_t>()[to]==high.data<uint32_t>()[from],"tiled FP16 value bits differ");
      test_require(tiled_low.data<uint32_t>()[to]==low.data<uint32_t>()[from],"tiled FP16 error bits differ");
    }
    std::vector<float> row(k), want(size_t(m)*n);
    const size_t row_bytes=test_value(gguf_row_bytes(GgufType::Q5_K,k));
    for (uint32_t r=0;r<n;++r) {
      test_ok(gguf_decode_row(GgufType::Q5_K,std::span(weights).subspan(r*row_bytes,row_bytes),row));
      for (uint32_t t=0;t<m;++t) {
        double sum=0;
        for (uint32_t c=0;c<k;++c) sum+=double(x[size_t(t)*k+c])*row[c];
        want[size_t(t)*n+r]=float(sum);
      }
    }
    qwen4_test_close("tiled Q5_K CPU reference",{got.data<float>()+offset/4,want.size()},want);
    for (size_t i=0;i<offset/4;++i) test_require(got.data<float>()[i]==99.f,"Q5_K wrote before the output view");
    for (uint32_t i=0;i<n;++i)
      test_require(got.data<float>()[offset/4+size_t(m)*n+i]==99.f,"Q5_K wrote a token past the batch");
  }
}
