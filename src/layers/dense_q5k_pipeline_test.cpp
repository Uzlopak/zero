// Native Q5_K pipeline variants must preserve every FP32 output bit, including
// short token tiles, multiple K blocks, arena offsets and repeated buffer use.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==4,"usage: dense_q5k_pipeline_test BASE_DIR CANDIDATE_DIR NAME");
  auto context=test_value(ZeContext::create());
  auto pack=test_value(Qwen4ZeKernel::load(*context,argv[1],"f16_pack_tiled"));
  auto linear_pack=test_value(Qwen4ZeKernel::load(*context,argv[1],"f16_pack"));
  auto original=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_q5k_f16"));
  auto candidate=test_value(Qwen4ZeKernel::load(*context,argv[2],argv[3]));
  test_require(candidate.kernel.info().registers==256,"tiled Q5_K must use the 256-GRF allocation");
  test_require(candidate.kernel.info().subgroup_size==8 && !candidate.kernel.info().spill_bytes &&
      !candidate.kernel.info().private_bytes,"pipeline requires native SIMD8 without scratch");
  constexpr size_t offset=128;
  constexpr uint32_t guard=0x5ac0de00u;
  std::mt19937 rng(71);
  const auto upload=[&]<class T>(const std::vector<T>& values) {
    auto b=test_value(ZeBuffer::create(*context,values.size()*sizeof(T),ZeMemory::device));
    test_ok(context->copy(b.mapped(),values.data(),b.size()));
    return b;
  };
  const auto read=[&](const ZeBuffer& b) {
    std::vector<uint32_t> result(b.size()/4);
    test_ok(context->copy(result.data(),b.mapped(),b.size()));
    return result;
  };
  const auto filled=[&](size_t words) { return upload(std::vector<uint32_t>(offset/4+words+32,guard)); };
  const auto u=ZeArg::u32;
  for(const uint32_t m:{0u,1u,7u,8u,13u,47u,48u,49u,63u,64u,65u,70u,95u,96u,97u,127u,128u,129u,512u})
  for(const uint32_t k:{256u,768u,2048u})for(const uint32_t n:{128u,256u,384u,4096u,8192u}) {
    // Prefetch hazards can surface only with both the full K loop and many row groups.
    if(n>384 && (m!=512 || k!=2048))continue;
    const uint32_t capacity=std::max(64u,(m+7)/8*8);
    const auto raw=qwen4_test_blocks(rng,size_t(n)*k/256,176,{0,2},0.002f);
    std::vector<uint8_t> padded(offset+raw.size()+128,0);
    std::copy(raw.begin(),raw.end(),padded.begin()+offset);
    const auto weights=upload(padded);
    auto mixed=padded;
    const auto interleave=[&] {
      const std::span<uint8_t> to(mixed.data()+offset,raw.size());
      test_ok(qwen4_ze_interleave_q5k({padded.data()+offset,raw.size()},n,k,to));
    };
    interleave();
    const auto interleaved=upload(mixed),x=upload(qwen4_test_noise(rng,size_t(capacity)*k,3.f));
    auto high=filled(size_t(capacity)*k/2),low=filled(size_t(capacity)*k/2);
    auto linear_high=filled(size_t(capacity)*k/2),linear_low=filled(size_t(capacity)*k/2);
    auto want=filled(size_t(capacity)*n),got=filled(size_t(capacity)*n);
    auto prepare=test_value(ZeBatch::create(*context,2));
    // The full capacity is packed so an inactive short-tile copy never leaves the allocation.
    test_ok(prepare.add("pack",pack.kernel,{qwen4_pack_groups(capacity,k),1,1},{128,1,1},
        {x,ZeArg(high,offset),ZeArg(low,offset),u(capacity),u(k)}));
    test_ok(prepare.add("linear pack",linear_pack.kernel,{capacity*k/256,1,1},{128,1,1},
        {x,x,ZeArg(linear_high,offset),ZeArg(linear_low,offset),u(2)}));
    test_ok(prepare.prepare());test_ok(prepare.run());
    auto batch=test_value(ZeBatch::create(*context,2));
    const auto record=[&](const ZeKernel& kernel,const ZeBuffer& out,bool tiled) {
      test_ok(batch.add("Q5_K",kernel,{std::max(1u,(m+63)/64),tiled?(n+255)/256:n/128,1},{128,1,1},
          {ZeArg(tiled?high:linear_high,offset),ZeArg(tiled?low:linear_low,offset),ZeArg(tiled?interleaved:weights,offset),
           ZeArg(out,offset),u(m),u(k),u(n)}));
    };
    record(original.kernel,want,false);record(candidate.kernel,got,true);
    test_ok(batch.prepare());
    const bool isolate_errors=m==65 && k==768 && n==384;
    const bool alternate_tiles=m==127 && k==2048 && n==384;
    const int runs=2+int(isolate_errors)+2*int(alternate_tiles);
    for(int reuse=0;reuse<runs;++reuse) {
      if (reuse==1) {
        // Force different low and high nibbles and alternate fifth bits across
        // adjacent K blocks so a stale panel changes the next projection.
        for (size_t block=0;block<raw.size()/176;++block) {
          auto* p=padded.data()+offset+176*block;
          std::fill_n(p+16,32,block%2?0x55:0xaa);
          for (size_t j=0;j<128;++j) p[48+j]=uint8_t(((j+j/32)%16)*17u ^ (block%2?0xf0u:0x0fu));
        }
        test_ok(context->copy(weights.mapped(),padded.data(),padded.size()));
        interleave();
        test_ok(context->copy(interleaved.mapped(),mixed.data(),mixed.size()));
      } else if (reuse>=2 && alternate_tiles) {
        // Swap active and zero eight-token tiles on replay. A product reused
        // too soon can leak into either row group, including the short tail.
        auto inputs=qwen4_test_noise(rng,size_t(capacity)*k,3.f);
        for(size_t token=8*size_t(reuse-2);token<capacity;token+=16)
          std::fill_n(inputs.data()+token*k,8*k,0.f);
        test_ok(context->copy(x.mapped(),inputs.data(),x.size()));
        test_ok(prepare.run());
      } else if (reuse==2) {
        // Only the rounding-error plane contributes, including the last token
        // and the half-full row group. Leave the prior output in place.
        test_ok(context->fill_zero(high.mapped(),high.size()));
        test_ok(context->fill_zero(linear_high.mapped(),linear_high.size()));
      }
      test_ok(batch.run());
      const auto a=read(want),b=read(got);
      test_require(a==b,"pipeline differs: m="+std::to_string(m)+" k="+std::to_string(k)+" n="+std::to_string(n)+
                       " reuse="+std::to_string(reuse));
      for(size_t i=0;i<offset/4;++i)test_require(b[i]==guard,"output prefix overwritten");
      for(size_t i=offset/4+size_t(m)*n;i<b.size();++i)
        test_require(b[i]==guard,"inactive output overwritten");
      for(size_t i=offset/4;i<offset/4+size_t(m)*n;++i)
        test_require(std::isfinite(std::bit_cast<float>(b[i])),"nonfinite projection output");
    }
  }
}
