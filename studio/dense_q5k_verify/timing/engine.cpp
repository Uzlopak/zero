// engine ROUNDS DIR... : `dense_q5k_verify` in the two shapes the engine records (MTP check: 8192 QKV rows, then 4096
// gate rows of one DeltaNet layer), each of 30 layers with its own weights so that they come from memory. DIR holds a
// dense_q5k_verify.bin; the first one is the reference for the bits. Prints the GPU time a layer, median of ROUNDS,
// for both dispatches and for each shape alone, and the speed against the first DIR. TOKENS="2 8" picks token counts,
// CHECKS the number of bit-compare rounds.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <sstream>
#include <string>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc>=3,"engine ROUNDS DIR...");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const int rounds=std::atoi(argv[1]);
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  std::mt19937 rng(5);
  std::vector<Qwen4ZeKernel> kernels;
  for (int i=2;i<argc;++i) kernels.push_back(test_value(Qwen4ZeKernel::load(c,argv[i],"dense_q5k_verify")));
  const size_t count=kernels.size();
  auto arena=test_value(ZeArena::create(c));
  std::vector<uint32_t> junk(4u<<20); for (auto& v:junk) v=rng()&0xafffafffu;   // finite as FP16 and FP32
  const auto noise=[&](size_t bytes) {
    bytes=(bytes+63)/64*64; auto b=test_value(arena.take(bytes));
    for (size_t at=0;at<bytes;at+=junk.size()*4-64*17) test_ok(c.copy(b.data<char>()+at,junk.data(),std::min(junk.size()*4,bytes-at)));
    return b;
  };
  constexpr uint32_t layers=30, qkv=8192, gate=4096, n=qkv+gate;
  const size_t layer_bytes=size_t(n)*1408;
  auto weights=noise(layers*layer_bytes), high=noise(65536), low=noise(65536), y=noise(size_t(8)*qkv*4), z=noise(size_t(8)*gate*4);
  std::vector<uint32_t> tokens{2,3,4,8};
  if (const char* list=std::getenv("TOKENS")) { tokens.clear(); std::istringstream in(list); uint32_t v; while (in>>v) tokens.push_back(v); }
  const int checks=std::getenv("CHECKS")?std::atoi(std::getenv("CHECKS")):3;
  std::printf("us a layer, median of %d (speed against the first)\n",rounds);
  auto joined=noise(size_t(8)*n*4);
  std::vector<int> shapes{0,1,2};
  if (const char* list=std::getenv("SHAPES")) { shapes.clear(); std::istringstream in(list); int v; while (in>>v) shapes.push_back(v); }
  // 0: both dispatches, 1: 8192 rows, 2: 4096 rows, 3: one dispatch of 12288 rows (not what the engine records),
  // 32 and up: one dispatch of that many rows.
  for (const uint32_t t:tokens) for (const int shape:shapes) {
    std::vector<ZeBatch> batches;
    for (auto& k:kernels) {
      batches.push_back(test_value(ZeBatch::create(c,2*layers)));
      for (uint32_t l=0;l<layers;++l) {
        const size_t at=l*layer_bytes;
        if (shape>=4) { test_ok(batches.back().add("rows",k.kernel,{uint32_t(shape)/32,1,1},{32,1,1},{high,low,ZeArg(weights,at),joined,u(uint32_t(shape)),u(t)},true)); continue; }
        if (shape==3) { test_ok(batches.back().add("joined",k.kernel,{n/32,1,1},{32,1,1},{high,low,ZeArg(weights,at),joined,u(n),u(t)},true)); continue; }
        if (shape!=2) test_ok(batches.back().add("qkv",k.kernel,{qkv/32,1,1},{32,1,1},{high,low,ZeArg(weights,at),y,u(qkv),u(t)},shape==1));
        if (shape!=1) test_ok(batches.back().add("gate",k.kernel,{gate/32,1,1},{32,1,1},
            {high,low,ZeArg(weights,at+size_t(qkv)*1408),z,u(gate),u(t)},true));
      }
      test_ok(batches.back().prepare());
    }
    // Bits of the last layer's outputs, the unused tokens' part included.
    std::vector<uint32_t> fill((y.size()+z.size())/4,0x4712abcd), reference, got(fill.size());
    std::vector<size_t> wrong(count,0);
    for (int r=0;r<checks;++r) for (size_t q=0;q<count;++q) {
      test_ok(c.copy(y.data<char>(),fill.data(),y.size())); test_ok(c.copy(z.data<char>(),fill.data(),z.size()));
      test_ok(batches[q].run(true));
      test_ok(c.copy(got.data(),y.data<char>(),y.size())); test_ok(c.copy(got.data()+y.size()/4,z.data<char>(),z.size()));
      if (reference.empty()) reference=got;
      else for (size_t i=0;i<got.size();++i) wrong[q]+=got[i]!=reference[i];
    }
    std::vector<std::vector<double>> times(count);
    for (int r=0;r<rounds+2;++r) for (size_t i=0;i<count;++i) {
      const size_t q=(r&1)?count-1-i:(i+size_t(r/2))%count;
      test_ok(batches[q].run(true));
      if (r>=2) times[q].push_back(test_value(batches[q].timings()).total_ms*1000/layers);
    }
    const std::string what=shape==0?"both":std::to_string(shape==1?qkv:shape==2?gate:shape==3?n:uint32_t(shape))+" rows";
    std::printf("%u tokens, %-9s",t,what.c_str());
    double first=0; size_t bad=0;
    for (size_t q=0;q<count;++q) {
      auto& v=times[q]; std::ranges::sort(v); const double m=v[v.size()/2]; if (!q) first=m;
      std::printf("  %7.2f (%.3f)",m,first/m); bad+=wrong[q];
    }
    std::printf("   wrong words:"); for (size_t q=0;q<count;++q) std::printf(" %zu",wrong[q]); std::printf("\n"); std::fflush(stdout);
  }
  return 0;
}
