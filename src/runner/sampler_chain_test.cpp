#include "core/test_support.hpp"
#include "runner/advanced.hpp"

#include <array>
#include <bit>
#include <cmath>
#include <random>

using namespace zero;
namespace {
uint32_t bits(float x) {return std::bit_cast<uint32_t>(x);}
}

int main(int argc,char** argv) {
  test_require(argc==2,"sampler_chain_test KERNEL_DIR");
  auto ctx=test_value(ZeContext::create());
  auto old=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"advanced_filter"));
  auto simple=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"sampling_filter"));
  auto chain=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"sampler_chain"));
  auto shortlist=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"sampler_shortlist"));
  const auto allocate=[&](size_t size){return test_value(ZeBuffer::create(*ctx,size,ZeMemory::device));};
  constexpr uint32_t rows=4;
  auto settings=allocate(13*4),control=allocate(5*8);
  const uint64_t state[5]={0,0,0,0,231};
  test_ok(ctx->copy(control.mapped(),state,sizeof state));
  std::mt19937 random(456);
  for (uint32_t n:{521u,4353u,248320u}) {
    std::vector<float> logits(rows*n),expected(rows*n),actual(rows*n);
    std::vector<uint32_t> aux(rows*n);
    for (uint32_t i=0;i<n;++i) {
      // Dense, peaked, and sparse rows exercise both search paths. Equal scores
      // straddle the original contiguous tie blocks and the strided reductions.
      logits[i]=float(random()%100003)/3000.f;
      logits[n+i]=i%1001?float(random()%700)/100.f-24.f:float(random()%400)/50.f;
      logits[2*n+i]=i%13?-INFINITY:float(i%7);
      logits[3*n+i]=n==4353?-INFINITY:1.f;
    }
    auto left=allocate(logits.size()*4),right=allocate(left.size()),data=allocate(left.size());
    const auto check=[&](uint32_t kind,float p,uint32_t k=40) {
      const bool basic=kind==kBasicFilterSlot;
      for (uint32_t i=0;i<rows*n;++i) aux[i]=basic?bits(float(i%3)*.125f):(i%79?0u:i%9);
      std::array<uint32_t,13> s{k,bits(basic && p==.5f?-INFINITY:-2.5f),basic?uint32_t(p>0):bits(p),bits(.01f),16777216,
          bits(.8f),bits(1.75f),2,512,123,456,kind,30};
      test_ok(ctx->copy(data.mapped(),aux.data(),data.size()));
      test_ok(ctx->copy(settings.mapped(),s.data(),sizeof s));
      test_ok(ctx->copy(left.mapped(),logits.data(),left.size()));
      test_ok(ctx->copy(right.mapped(),logits.data(),right.size()));
      auto batch=test_value(ZeBatch::create(*ctx,2));
      const auto u=ZeArg::u32;
      if (basic) test_ok(batch.add("simple",simple.kernel,{rows,1,1},{256,1,1},{left,settings,data,u(n)}));
      else test_ok(batch.add("old",old.kernel,{rows,1,1},{256,1,1},{left,settings,control,data,u(n),u(rows),u(0)}));
      if (basic) test_ok(batch.add("shortlist",shortlist.kernel,{rows,1,1},{256,1,1},
          {right,settings,data,u(n),u(0)}));
      else test_ok(batch.add("new",chain.kernel,{rows,kSamplerBlocks,1},{256,1,1},
          {right,settings,control,data,u(n),u(rows),u(0)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      test_ok(ctx->copy(expected.data(),left.mapped(),left.size()));
      test_ok(ctx->copy(actual.data(),right.mapped(),right.size()));
      for (size_t i=0;i<actual.size();++i)
        if (bits(actual[i])!=bits(expected[i]))
          test_require(false,"filter "+std::to_string(kind)+" p="+std::to_string(p)+" n="+std::to_string(n)+
              " row="+std::to_string(i/n)+" token="+std::to_string(i%n)+" differs from original GPU");
    };
    for (float p:{0.f,.001f,.5f,.9f,.99999994f,1.f}) check(3,p);
    for (uint32_t kind:{0u,1u,2u,4u,5u}) check(kind,1.f);
    check(5,0.f,0);
    check(5,1.f,0);
    check(5,.5f,0);
    check(1,1.f,1);
    check(1,1.f,n-1);
    check(5,0.f,n-1);
    check(5,0.f,256);
    check(5,0.f,1);
    check(5,.5f,40);
    // Concentrate every winner in one lane. Its local maximum alone
    // cannot identify the other winners, including ties on the boundary.
    for (uint32_t i=0;i<n;++i) logits[i]=i%256?-100.f:float(i%7);
    check(5,0.f,40);
    check(5,.5f,80);
    check(3,.9f);
  }
}
