// q16_pack called back to back as the engine records it: the plain command list, with an ordinary barrier between calls,
// so that the input is in L2 as far as it fits, as it is behind the kernel that wrote it. ze_studio's timed list signals a
// host-scope event after each dispatch, which writes the GPU's caches back. This times both lists and compares each
// kernel's bits with the first one's.
//   check ROWS CHANNELS FLAGS CALLS ROUNDS KERNEL.bin...
// FLAGS 5 packs x, 7 packs SiLU(x) * up. KERNEL.bin:1, :4 and :8 give the grid of 1, 4 and 8 rows a thread instead of 2.
// Build from the repository root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/q16_pack/chain/check.cpp build/libqwen4_ze.a build/libzero_ze.a \
//     build/libzero_core.a build/librapidyaml.a -lze_loader -o build/q16_pack-chain
// PRODUCER=build/ze/hc_pack.bin (CHANNELS 2048) records hc_pack in front of every call, which writes the input in row
// order, as in the engine; the times are then those of the pair.
// Probes give wrong bits, and so do their times' neighbours unless each runs alone: give one probe a process.
#include "layers/dense.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <charconv>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <optional>

using namespace zero;

int main(int argc,char** argv) {
  if (argc<7) { std::puts("check ROWS CHANNELS FLAGS CALLS ROUNDS KERNEL.bin..."); return 1; }
  auto number=[&](int a) { uint32_t v=0; std::from_chars(argv[a],argv[a]+std::strlen(argv[a]),v); return v; };
  const uint32_t m=number(1), k=number(2), flags=number(3), calls=number(4), rounds=number(5);
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  auto arena=test_value(ZeArena::create(c));
  auto take=[&](size_t words) { return test_value(arena.take(words*4)); };
  std::mt19937 rng(5+m+k);
  const size_t values=size_t(m)*k, blocks=k/32, out_words=m*blocks+(size_t(m)+7)/8*blocks*128;
  const auto vx=qwen4_test_noise(rng,values,1.f), vu=qwen4_test_noise(rng,values,1.f);
  const auto x=take(values), up=take(values), words=take(out_words), step=take(4);
  auto put=[&](const ZeBuffer& b,const void* v,size_t bytes) { test_ok(c.copy(b.data<char>(),v,bytes)); };
  const uint32_t chunk[4]={0,m,0,0};
  // NANS=1: every input a NaN with its own payload and sign, so that the order a kernel takes maxima in shows in its
  // scale words. Noise and the case files' raw patterns never make a whole 32-channel block of NaNs.
  auto nans=[&](std::vector<float> v) {
    if (std::getenv("NANS"))
      for (auto& f:v) { const uint32_t bits=0x7f800001u|(rng()&0x807fffffu); std::memcpy(&f,&bits,4); }
    return v;
  };
  put(x,nans(vx).data(),values*4);
  put(up,nans(vu).data(),values*4);
  put(step,chunk,sizeof chunk);
  const std::vector<uint32_t> poison(out_words,0x7fc00000u);
  // The producer's own buffers: hc_pack adds into four streams of state and writes x as their packed norm.
  const char* producer=std::getenv("PRODUCER");
  const size_t streams=producer?size_t(m)*4*2048:4, rows=producer?m:1;
  const auto state=take(streams), weights=take(8192), norms=take(rows*4), block=take(rows*2048), low=take(rows*260);
  const auto vs=qwen4_test_noise(rng,streams,1.f);
  put(weights,qwen4_test_noise(rng,8192,1.f).data(),8192*4);
  put(block,qwen4_test_noise(rng,rows*2048,1e-3f).data(),rows*2048*4);
  put(low,qwen4_test_noise(rng,rows*260,1.f).data(),rows*260*4);
  std::optional<ZeModule> producer_module;
  std::optional<ZeKernel> producer_kernel;
  if (producer) {
    producer_module=test_value(ZeModule::load(c,producer));
    producer_kernel=test_value(producer_module->kernel("hc_pack"));
  }
  auto reset=[&] { if (producer) put(state,vs.data(),streams*4); };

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
    uint32_t groups=qwen4_pack_groups(m,k);
    // KERNEL.bin:empty keeps the grid and passes m = 0, so that every thread skips its work: the cost of the dispatch.
    uint32_t live=m;
    std::array<uint32_t,3> grid{groups,1,1};
    if (path.ends_with(":empty")) { path.resize(path.size()-6); live=0; }
    if (path.ends_with(":1")) { path.resize(path.size()-2); grid={(m*(k/32)+15)/16,1,1}; }
    if (path.ends_with(":4")) { path.resize(path.size()-2); grid={((m+3)/4*(k/32)+15)/16,1,1}; }
    if (path.ends_with(":8")) { path.resize(path.size()-2); grid={(k/32+15)/16,(m+7)/8,1}; }
    auto module=test_value(ZeModule::load(c,path));
    auto kernel=test_value(module.kernel("q16_pack"));
    auto batch=test_value(ZeBatch::create(c,calls*2));
    for (uint32_t i=0;i<calls;++i) {
      if (producer)
        test_ok(batch.add("hc_pack",*producer_kernel,{m*4,1,1},{128,1,1},
            {state,weights,x,norms,block,low,ZeArg::f32(1e-6f),ZeArg::u32(1)}));
      test_ok(batch.add("q16_pack",kernel,grid,{128,1,1},
          {x,up,words,step,ZeArg::u32(live),ZeArg::u32(k),ZeArg::u32(flags)}));
    }
    test_ok(batch.prepare());
    kernels.push_back({argv[a],std::move(module),std::move(kernel),std::move(batch),{},{},{}});
  }
  for (auto& q:kernels) {
    put(words,poison.data(),out_words*4);
    reset();
    test_ok(q.batch.run());
    q.out.resize(out_words);
    test_ok(c.copy(q.out.data(),words.data<char>(),out_words*4));
  }
  for (uint32_t r=0;r<rounds;++r)
    for (size_t j=0;j<kernels.size();++j) {
      auto& q=kernels[(r+j)%kernels.size()];
      reset();
      test_ok(q.batch.run());  // warms the caches and the clock
      const auto start=std::chrono::steady_clock::now();
      test_ok(q.batch.run());
      q.plain.push_back(std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-start).count());
      test_ok(q.batch.run(true));
      q.timed.push_back(test_value(q.batch.timings()).total_ms*1e3);
    }
  auto at=[](std::vector<double>& v,size_t tenth) { std::ranges::sort(v); return v[v.size()*tenth/10]; };
  std::printf("m=%u k=%u flags=%u, %u calls, %u rounds; us a call (median, p10-p90)\n",m,k,flags,calls,rounds);
  for (auto& q:kernels)
    std::printf("%-60s plain %7.2f (%.2f-%.2f)   timed %7.2f   %s\n",q.name.c_str(),at(q.plain,5)/calls,at(q.plain,1)/calls,
                at(q.plain,9)/calls,at(q.timed,5)/calls,q.out==kernels[0].out?"same":"differs");
  return 0;
}
