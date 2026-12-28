// qsa_select for one decoded token, called back to back as the engine records it: the plain command list, with an
// ordinary barrier between calls. The data fits the L2, so ze_studio's timed list, which writes the caches back after
// each dispatch, overstates it. This times both lists and compares each kernel's cells with the first one's.
//   check SCORES STRIDE POSITION CALLS ROUNDS KERNEL.bin[@GROUP]...
// GROUP: items a group where the kernel is not built for 128 (threads-32: 256, threads-64: 512).
// SCORES: `uniform` in [-4,4), as ze_studio's noise; `positive`, the sum of four max(normal,0), shaped like qsa_score's
// (never negative, a few exact zeros); `ties`, 1001 magnitudes. qsa_select_decode's pass count depends on it.
// A file named qsa_select_decode.bin is entered as qsa_select_decode, any other as qsa_select.
// Build from the repository root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/qsa_select/chain/check.cpp build/libqwen4_ze.a build/libzero_ze.a \
//     build/libzero_core.a build/librapidyaml.a -lze_loader -o build/qsa_select-chain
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
  if (argc<7) { std::puts("check uniform|positive|ties STRIDE POSITION CALLS ROUNDS KERNEL.bin..."); return 1; }
  const std::string kind=argv[1];
  const uint32_t stride=uint32_t(atoi(argv[2])), position=uint32_t(atoi(argv[3])), calls=uint32_t(atoi(argv[4])),
                 rounds=uint32_t(atoi(argv[5])), blocks=512, width=2052;
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  auto arena=test_value(ZeArena::create(c));
  auto take=[&](size_t words) { return test_value(arena.take(words*4)); };
  std::mt19937 rng(5);
  auto vscores=qwen4_test_noise(rng,stride,1.f);
  std::uniform_real_distribution<float> uniform(-4.f,4.f);
  std::normal_distribution<float> normal;
  if (kind=="uniform") for (float& v:vscores) v=uniform(rng);
  else if (kind=="positive")
    for (float& v:vscores) {
      v=0;
      for (int head=0;head<4;++head) v+=std::max(normal(rng),0.f);
    }
  else if (kind!="ties") { std::puts("unknown scores"); return 1; }
  const std::vector<uint32_t> vstep{position,0,0,0}, poison(width+64,0xabababab);
  const auto scores=take(stride), cells=take(poison.size()), step=take(4);
  test_ok(c.copy(scores.data<char>(),vscores.data(),vscores.size()*4));
  test_ok(c.copy(step.data<char>(),vstep.data(),16));

  struct Kernel {
    std::string name;
    ZeModule module;
    ZeKernel kernel;
    ZeBatch batch;
    std::vector<double> plain, timed;
    std::vector<uint32_t> out;
  };
  std::vector<Kernel> kernels;
  for (int a=6;a<argc;++a) {
    std::string path=argv[a];
    uint32_t group=128;
    if (const auto at=path.find('@'); at!=std::string::npos) {
      std::from_chars(path.data()+at+1,path.data()+path.size(),group);
      path.resize(at);
    }
    const char* entry=path.ends_with("qsa_select_decode.bin")?"qsa_select_decode":"qsa_select";
    auto module=test_value(ZeModule::load(c,path));
    auto kernel=test_value(module.kernel(entry));
    auto batch=test_value(ZeBatch::create(c,calls));
    for (uint32_t i=0;i<calls;++i)
      test_ok(batch.add("qsa_select",kernel,{1,1,1},{group,1,1},
          {scores,cells,step,ZeArg::u32(blocks),ZeArg::u32(stride),ZeArg::u32(width)}));
    test_ok(batch.prepare());
    kernels.push_back({path,std::move(module),std::move(kernel),std::move(batch),{},{},{}});
  }
  for (auto& k:kernels) {
    test_ok(c.copy(cells.data<char>(),poison.data(),poison.size()*4));
    test_ok(k.batch.run());
    k.out.resize(poison.size());
    test_ok(c.copy(k.out.data(),cells.data<char>(),poison.size()*4));
  }
  for (uint32_t r=0;r<rounds;++r)
    for (size_t j=0;j<kernels.size();++j) {
      auto& k=kernels[(r+j)%kernels.size()];
      test_ok(k.batch.run());  // warms the caches and the clock
      const auto start=std::chrono::steady_clock::now();
      test_ok(k.batch.run());
      k.plain.push_back(std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-start).count());
      test_ok(k.batch.run(true));
      k.timed.push_back(test_value(k.batch.timings()).total_ms*1e3);
    }
  auto at=[](std::vector<double>& v,size_t tenth) { std::ranges::sort(v); return v[v.size()*tenth/10]; };
  std::printf("%s scores, stride=%u position=%u, %u calls, %u rounds; us a call (median, p10-p90)\n",kind.c_str(),stride,
              position,calls,rounds);
  for (auto& k:kernels)
    std::printf("%-55s plain %7.2f (%.2f-%.2f)   timed %7.2f   %u kept   %s\n",k.name.c_str(),at(k.plain,5)/calls,
                at(k.plain,1)/calls,at(k.plain,9)/calls,at(k.timed,5)/calls,k.out[0],
                k.out==kernels[0].out?"same":"differs");
  return 0;
}
