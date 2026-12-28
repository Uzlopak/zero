// hc_pack called back to back as the engine records it: the plain command list, with an ordinary barrier between calls.
// ze_studio's timed list signals a host-scope event after each dispatch, which writes the GPU's caches back, so there
// every call finds x in memory. This times both lists and compares each kernel's bits with the first one's.
//   check TOKENS COMBINE CALLS ROUNDS KERNEL.bin...
// Build from the repository root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/hc_pack/chain/check.cpp build/libqwen4_ze.a build/libzero_ze.a \
//     build/libzero_core.a build/librapidyaml.a -lze_loader -o build/hc_pack-chain
// Probes give wrong bits, and so do their times' neighbours unless each runs alone: give one probe a process.
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <charconv>
#include <chrono>
#include <cstdio>
#include <cstring>

using namespace zero;

int main(int argc,char** argv) {
  if (argc<6) { std::puts("check TOKENS COMBINE CALLS ROUNDS KERNEL.bin..."); return 1; }
  const uint32_t m=uint32_t(atoi(argv[1])), combine=uint32_t(atoi(argv[2])), calls=uint32_t(atoi(argv[3])),
                 rounds=uint32_t(atoi(argv[4]));
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  auto arena=test_value(ZeArena::create(c));
  auto take=[&](size_t floats) { return test_value(arena.take(floats*4)); };
  std::mt19937 rng(5+m);
  const auto vx=qwen4_test_noise(rng,size_t(m)*4*2048,1.f);
  const auto x=take(vx.size()), w=take(8192), packed=take(vx.size()), norms=take(size_t(m)*4), block=take(size_t(m)*2048),
             low=take(size_t(m)*260);
  auto put=[&](const ZeBuffer& b,const std::vector<float>& v) { test_ok(c.copy(b.data<char>(),v.data(),v.size()*4)); };
  put(block,qwen4_test_noise(rng,size_t(m)*2048,1e-3f));
  put(low,qwen4_test_noise(rng,size_t(m)*260,1.f));

  struct Kernel {
    std::string name;
    ZeModule module;
    ZeKernel kernel;
    ZeBatch batch;
    std::vector<double> plain, timed;
    std::vector<char> out;
  };
  std::vector<Kernel> kernels;
  for (int a=5;a<argc;++a) {
    // KERNEL.bin@N takes a work group of N lanes instead of 128.
    std::string path=argv[a];
    uint32_t group=128;
    if (const auto at=path.rfind('@'); at!=std::string::npos) {
      std::from_chars(path.data()+at+1,path.data()+path.size(),group);
      path.resize(at);
    }
    auto module=test_value(ZeModule::load(c,path));
    auto kernel=test_value(module.kernel("hc_pack"));
    auto batch=test_value(ZeBatch::create(c,calls));
    for (uint32_t i=0;i<calls;++i)
      test_ok(batch.add("hc_pack",kernel,{m*4,1,1},{group,1,1},
          {x,w,packed,norms,block,low,ZeArg::f32(1e-6f),ZeArg::u32(combine)}));
    test_ok(batch.prepare());
    kernels.push_back({argv[a],std::move(module),std::move(kernel),std::move(batch),{},{},{}});
  }
  for (auto& k:kernels) {
    put(x,vx);
    test_ok(k.batch.run());
    k.out.resize(vx.size()*4+size_t(m)*16);
    test_ok(c.copy(k.out.data(),x.data<char>(),vx.size()*4));
    test_ok(c.copy(k.out.data()+vx.size()*4,norms.data<char>(),size_t(m)*16));
  }
  for (uint32_t r=0;r<rounds;++r)
    for (size_t j=0;j<kernels.size();++j) {
      auto& k=kernels[(r+j)%kernels.size()];
      put(x,vx);
      test_ok(k.batch.run());  // warms the caches and the clock
      const auto start=std::chrono::steady_clock::now();
      test_ok(k.batch.run());
      k.plain.push_back(std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-start).count());
      test_ok(k.batch.run(true));
      k.timed.push_back(test_value(k.batch.timings()).total_ms*1e3);
    }
  auto at=[](std::vector<double>& v,size_t tenth) { std::ranges::sort(v); return v[v.size()*tenth/10]; };
  std::printf("m=%u combine=%u, %u calls, %u rounds; us a call (median, p10-p90)\n",m,combine,calls,rounds);
  for (auto& k:kernels)
    std::printf("%-50s plain %7.2f (%.2f-%.2f)   timed %7.2f   %s\n",k.name.c_str(),at(k.plain,5)/calls,at(k.plain,1)/calls,
                at(k.plain,9)/calls,at(k.timed,5)/calls,k.out==kernels[0].out?"same":"differs");
  return 0;
}
