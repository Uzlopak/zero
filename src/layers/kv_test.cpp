#include "layers/attn.hpp"
// attn_prep_nvfp4 against attn_prep and the CPU store of kv_nvfp4.hpp: the same nine tokens at position 5.
// Its queries equal attn_prep's bit for bit; each key and value row it stores is, byte for byte, attn_prep's FP32
// row rounded to BF16 and stored on the CPU. The values carry the edge cases (code midpoints, BF16 ties, NaN,
// infinity, zeros, clamped and tied scales) and random magnitudes from 2^-14 to 2^10; positions before 5 stay 0.
#include "reference/kv_nvfp4.hpp"
#include "layers/split_kv.hpp"
#include "runner/kernel.hpp"
#include "core/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <random>
#include <vector>

namespace {
using namespace zero;
constexpr uint32_t kv=2, heads=16, width=256, rope=64, position=5, tokens=9, rows=(position+tokens)*kv;
constexpr size_t row_bytes=qwen4_nvfp4_bytes(width);

template<class T> ZeBuffer upload(ZeContext& context, const std::vector<T>& values) {
  auto buffer=test_value(ZeBuffer::create(context,values.size()*sizeof(T)));
  std::memcpy(buffer.mapped(),values.data(),values.size()*sizeof(T));
  return buffer;
}
ZeBuffer zeros(ZeContext& context, size_t bytes) {
  auto buffer=test_value(ZeBuffer::create(context,bytes));
  std::memset(buffer.mapped(),0,bytes);
  return buffer;
}

// The leading value groups are edge cases, then every rounding boundary of the format: for each pair of neighbouring
// E4M3 scales a largest magnitude on their tie, and for each scale the seven code midpoints under a largest
// magnitude of 6 times it, both as BF16 holds them. Every other value has a random sign and magnitude.
std::vector<float> values(std::mt19937& rng) {
  std::uniform_real_distribution<float> exponent(-14.f,10.f), mantissa(1.f,2.f);
  std::vector<float> v(size_t(tokens)*kv*width);
  for (float& x:v) x=(rng()&1 ? -1.f : 1.f)*mantissa(rng)*std::exp2(std::floor(exponent(rng)));
  const auto up=[](float x) { return std::nextafter(x,INFINITY); };
  std::vector<std::vector<float>> edges{
      {0,.5f,1,1.5f,2,3,4,6,-0.f,-.5f,-1,-1.5f,-2,-3,-4,-6},
      {.25f,.75f,1.25f,1.75f,2.5f,3.5f,5,6,up(.25f),up(.75f),up(1.25f),up(1.75f),up(2.5f),up(3.5f),up(5),-.25f},
      {NAN,1,-3000,1000},
      {-INFINITY,2},
      {},
      std::vector<float>(16,-0.f),
      {1e-6f,-2e-6f},
      {18*0x1p-9f,0x1p-9f},
      {6000,-.1f,500},
      {6.375f,1},
      {7.125f,-1},
      {6,1.f+0x1p-8f,.25f+0x1p-20f,1.f+3*0x1p-8f,-(.75f-0x1p-20f)}};
  for (uint32_t byte=1;byte<0x7E;++byte) {
    const float s=qwen4_e4m3(uint8_t(byte)), next=qwen4_e4m3(uint8_t(byte+1));
    edges.push_back({qwen4_bf16(3*(s+next)),-s});
    std::vector<float> midpoints{6*s};
    for (const float m:{.25f,.75f,1.25f,1.75f,2.5f,3.5f,5.f}) midpoints.push_back((byte&1 ? -m : m)*s);
    edges.push_back(midpoints);
  }
  test_require(edges.size()*16<=v.size(),"the edge groups fit the values");
  for (size_t g=0;g<edges.size();++g) {
    std::fill_n(v.begin()+ptrdiff_t(g*16),16,0.f);
    std::copy(edges[g].begin(),edges[g].end(),v.begin()+ptrdiff_t(g*16));
  }
  return v;
}
}  // namespace

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_kv_test KERNEL_DIR");
  std::shared_ptr<ZeContext> context=test_value(ZeContext::create());
  auto plain=test_value(Qwen4ZeKernel::load(*context,argv[1],"attn_prep"));
  auto quantized=test_value(Qwen4ZeKernel::load(*context,argv[1],"attn_prep_nvfp4"));
  test_require(quantized.kernel.info().spill_bytes==0,"attn_prep_nvfp4 spills");
  std::mt19937 rng(7);
  std::normal_distribution<float> normal;
  const auto noise=[&](size_t n, float mean, float spread) {
    std::vector<float> x(n);
    for (float& f:x) f=mean+spread*normal(rng);
    return x;
  };
  const auto qg=upload(*context,noise(size_t(tokens)*heads*2*width,0,1));
  const auto q_w=upload(*context,noise(width,1,.2f)), k_w=upload(*context,noise(width,1,.2f));
  const auto k=upload(*context,noise(size_t(tokens)*kv*width,0,3));
  const auto v=upload(*context,values(rng));
  auto step=upload(*context,std::vector<uint32_t>{position,tokens,std::bit_cast<uint32_t>(1e-6f),
                                                  std::bit_cast<uint32_t>(1e7f)});
  auto q=zeros(*context,size_t(tokens)*heads*width*4), q4=zeros(*context,size_t(tokens)*heads*width*4);
  auto keys=zeros(*context,size_t(rows)*width*4), vals=zeros(*context,size_t(rows)*width*4);
  auto keys4=zeros(*context,size_t(rows)*row_bytes), vals4=zeros(*context,size_t(rows)*row_bytes);
  const auto u=[](uint32_t x) { return ZeArg::u32(x); };
  auto batch=test_value(ZeBatch::create(*context,2));
  test_ok(batch.add("attn_prep",plain.kernel,{heads+kv,tokens,1},{128,1,1},
      {qg,q_w,k_w,q,k,v,keys,vals,step,u(heads),u(kv),u(width),u(rope)}));
  test_ok(batch.add("attn_prep_nvfp4",quantized.kernel,{heads+kv,tokens,1},{128,1,1},
      {qg,q_w,k_w,q4,k,v,keys4,vals4,step,u(heads),u(kv),u(width),u(rope)}));
  test_ok(batch.prepare());
  test_ok(batch.run());

  test_require(std::memcmp(q.mapped(),q4.mapped(),size_t(tokens)*heads*width*4)==0,"the queries are attn_prep's");
  const auto check=[&](const char* what, const ZeBuffer& fp32, const ZeBuffer& packed) {
    const auto* rows_in=fp32.data<float>();
    const auto* got=packed.data<uint8_t>();
    std::vector<float> row(width);
    std::vector<uint8_t> want(row_bytes);
    for (uint32_t r=0;r<rows;++r) {
      if (r<position*kv) {
        std::fill(want.begin(),want.end(),uint8_t(0));
      } else {
        for (uint32_t i=0;i<width;++i) row[i]=qwen4_bf16(rows_in[size_t(r)*width+i]);
        test_ok(qwen4_nvfp4_store(row,want));
      }
      const uint8_t* stored=got+size_t(r)*row_bytes;
      const size_t at=size_t(std::ranges::mismatch(want,std::span(stored,row_bytes)).in1-want.begin());
      test_require(at==row_bytes,at==row_bytes?std::string():std::string(what)+" row "+std::to_string(r)+
          " differs from the CPU store at byte "+std::to_string(at)+": "+std::to_string(stored[at])+" for "+
          std::to_string(want[at]));
    }
  };
  check("key",keys,keys4);
  check("value",vals,vals4);
  // Keep the absolute RoPE positions 5..13 while writing private rows 1..9.
  constexpr uint32_t boundary=position-1, capacity=tokens+2;
  auto group=std::make_shared<int>();
  auto allocate=[&](uint32_t n) {return test_value(Nvfp4Rows::create(context,group,kv,n));};
  auto fork=test_value(SplitKv::attach(allocate(boundary),boundary,allocate(capacity)));
  auto split=test_value(Nvfp4Attention::create(*context,argv[1]));
  test_require(qwen4_split_query_tile(7)==1 && qwen4_split_query_tile(8)==8,"group eight query heads for prefill");
  for (uint32_t count:{1u,7u,8u,tokens}) {
    step.data<uint32_t>()[1]=count;
    auto split_q=zeros(*context,q.size());
    auto append=test_value(ZeBatch::create(*context,1));
    test_ok(split.prepare(append,fork,qg,q_w,k_w,split_q,k,v,step,count,rope));
    test_ok(append.prepare());
    const size_t stride=kv*row_bytes;
    std::vector<uint8_t> poison(capacity*stride,0x7f), got(poison.size());
    for (auto start:{position,0u,position+capacity}) {
      step.data<uint32_t>()[0]=start;
      for (auto* buf:{&fork.tail().keys(),&fork.tail().values()})
        test_ok(context->copy(buf->mapped(),poison.data(),poison.size()));
      test_ok(append.run());
      if (start==position) test_require(!std::memcmp(q.mapped(),split_q.mapped(),size_t(count)*heads*width*4),"absolute RoPE");
      const auto verify=[&](const ZeBuffer& tail,const ZeBuffer& contiguous) {
        auto want=poison;
        if (start==position)
          std::memcpy(want.data()+stride,contiguous.data<uint8_t>()+position*stride,count*stride);
        test_ok(context->copy(got.data(),tail.mapped(),got.size()));
        test_require(got==want,"writes stay within private tail");
      };
      verify(fork.tail().keys(),keys4);
      verify(fork.tail().values(),vals4);
    }
  }
  // The edge cases reached the store: the first value row's NaN and infinite groups have NaN scales.
  const auto* first=vals4.data<uint8_t>()+size_t(position)*kv*row_bytes;
  test_require(first[128+2]==0x7F && first[128+3]==0x7F && first[128+4]==0x01 && first[128+8]==0x7E,
      "the edge-case groups were stored");
}
