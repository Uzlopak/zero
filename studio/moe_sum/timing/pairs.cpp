// pairs ROUNDS KERNELDIR: moe_sum and the kernel after it against the one fused kernel, with the engine's arguments.
// Bits first (residual, norms, block, from one start), then the wall time of a plain list of LAYERS such pairs
// (default 40), as the MTP check runs them one layer after another. T=N times one token count only.
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/moe_sum/timing/pairs.cpp build/libqwen4_ze.a build/libzero_ze.a \
//     build/libzero_core.a build/librapidyaml.a -lze_loader -o build/moe_sum-pairs
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <string>

using namespace zero;
namespace {
constexpr uint32_t H=2048, streams=4, used=8, rank=256, rows=rank+streams;
}

int main(int argc,char** argv) {
  test_require(argc==3,"usage: pairs ROUNDS KERNELDIR");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const int rounds=atoi(argv[1]); const std::string dir=argv[2];
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(c,dir,name)); };
  const auto sum=load("moe_sum"), combine=load("hc_combine"), pack=load("hc_pack"),
      fused_combine=load("moe_combine_decode"), fused_pack=load("moe_hc_pack");
  const char* one=getenv("T");
  std::vector<uint32_t> counts{2,3,4,8,16,32,128,512,1024};
  if (one) counts={uint32_t(atoi(one))};
  const uint32_t layers=getenv("LAYERS")?uint32_t(atoi(getenv("LAYERS"))):40;
  const uint32_t most=std::ranges::max(counts);
  std::mt19937 rng(11);
  const auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto shared=device(size_t(most)*H*4), gate=device(size_t(most)*64), experts=device(size_t(most)*used*H*4),
      routes=device(size_t(most)*used*8), block=device(size_t(most)*H*4), low=device(size_t(most)*rows*4),
      residual=device(size_t(most)*H*streams*4), norms=device(size_t(most)*streams*4),
      packed=device(size_t(most)*H*streams*4), weight=device(size_t(H)*streams*4);
  const auto put=[&](ZeBuffer& to, const std::vector<float>& values) {
    test_ok(c.copy(to.mapped(),values.data(),to.size()));
  };
  const auto noise=[&](ZeBuffer& to, float scale) { put(to,qwen4_test_noise(rng,to.size()/4,scale)); };
  noise(shared,1.f); noise(gate,3.f); noise(experts,1.f); noise(low,2.f); noise(weight,1.f);
  {  // routes: eight expert ids, then eight weights, a token.
    std::vector<uint32_t> routed(size_t(most)*used*2);
    for (uint32_t t=0;t<most;++t)
      for (uint32_t k=0;k<used;++k) {
        routed[t*2*used+k]=rng()%256;
        routed[t*2*used+used+k]=std::bit_cast<uint32_t>(float(rng()%1000)/4000.f);
      }
    test_ok(c.copy(routes.mapped(),routed.data(),routes.size()));
  }
  const auto start_residual=qwen4_test_noise(rng,residual.size()/4,1.f);
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const ZeArg inject(low,rank*4);

  // 0 moe_sum + hc_combine, 1 moe_combine_decode, 2 moe_sum + hc_pack(combine), 3 moe_hc_pack.
  const char* names[]={"sum+combine","combine_decode","sum+pack","hc_pack fused"};
  const auto record=[&](ZeBatch& batch, int way, uint32_t m) {
    if (way==1) {
      test_ok(batch.add("moe_combine_decode",fused_combine.kernel,{H/128,m,1},{128,1,1},
          {shared,gate,experts,routes,block,inject,residual,u(rows)}));
    } else if (way==3) {
      test_ok(batch.add("moe_hc_pack",fused_pack.kernel,{m,1,1},{128,1,1},
          {residual,weight,packed,norms,shared,low,gate,experts,routes,ZeArg::f32(1e-6f)}));
    } else {
      test_ok(batch.add("moe_sum",sum.kernel,{H/128,m,1},{128,1,1},{shared,gate,experts,routes,block,u(H),u(used)}));
      if (way==0)
        test_ok(batch.add("hc_combine",combine.kernel,{H/128,m*streams,1},{128,1,1},
            {residual,block,inject,u(H),u(streams),u(rows)}));
      else
        test_ok(batch.add("hc_pack",pack.kernel,{m*streams,1,1},{128,1,1},
            {residual,weight,packed,norms,block,low,ZeArg::f32(1e-6f),u(1)}));
    }
  };

  for (const uint32_t m:counts) {
    std::vector<std::vector<uint32_t>> got_residual(4), got_norms(4);
    for (int way=0;way<4;++way) {
      auto batch=test_value(ZeBatch::create(c,2));
      record(batch,way,m);
      test_ok(batch.prepare());
      put(residual,start_residual);
      test_ok(c.fill_zero(norms.mapped(),norms.size()));
      test_ok(batch.run());
      got_residual[way]=qwen4_test_read(c,residual);
      got_norms[way]=qwen4_test_read(c,norms);
    }
    test_require(got_residual[1]==got_residual[0],"combine_decode residual differs");
    test_require(got_residual[3]==got_residual[2] && got_norms[3]==got_norms[2],"moe_hc_pack differs");
    test_require(got_residual[2]==got_residual[0],"the two pairs' residuals differ");

    std::vector<ZeBatch> batches;
    for (int way=0;way<4;++way) {
      batches.push_back(test_value(ZeBatch::create(c,2*layers+2)));
      for (uint32_t l=0;l<layers;++l) record(batches.back(),way,m);
      test_ok(batches.back().prepare());
    }
    const int runs=m>=128?std::max(8,rounds/8):rounds;
    std::vector<std::vector<double>> us(4);
    put(residual,start_residual);
    for (int r=0;r<runs+4;++r)
      for (int k=0;k<4;++k) {
        const int way=(k+r)%4;
        test_ok(batches[way].run());  // warms the caches and the clock
        const auto start=std::chrono::steady_clock::now();
        test_ok(batches[way].run());
        const double t=std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-start).count();
        if (r>=4) us[way].push_back(t/layers);
      }
    double median[4];
    for (int way=0;way<4;++way) {
      std::ranges::nth_element(us[way],us[way].begin()+us[way].size()/2);
      median[way]=us[way][us[way].size()/2];
    }
    std::printf("%5u tokens",m);
    for (int way=0;way<4;++way) std::printf("  %s %8.2f",names[way],median[way]);
    std::printf("  us a layer; speed %.3f and %.3f\n",median[0]/median[1],median[2]/median[3]);
    std::fflush(stdout);
  }
}
