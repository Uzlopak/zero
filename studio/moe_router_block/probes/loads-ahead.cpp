// Time and bits of moe_router_block's variants against the shipped kernel, at the shape generation uses: 256 experts by 2048,
// BF16 weights (bit 31 of n). Lists of dispatches over sixteen router matrices in turn, as each layer has its own, so that the
// weights come from memory. `check [ROUNDS] NEW.bin...`, from the root; the shipped binary is read from build/ze. Build:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/moe_router_block/probes/loads-ahead.cpp -Wl,--start-group
//     build/libqwen4_ze.a build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group
//     -lze_loader -lpthread -o build/moe_router_block_check
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <random>
#include <string>
#include <vector>
using namespace zero;

int main(int argc,char** argv) {
  test_require(argc>=3,"check ROUNDS NEW.bin...");
  constexpr size_t H=2048, N=256, W=16, LIST=64;
  constexpr uint32_t high_words=0x80000000u;
  const size_t rounds=std::stoul(argv[1]);
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  std::vector<std::string> files={"build/ze/moe_router_block.bin"};
  for (int i=2;i<argc;++i) files.push_back(argv[i]);
  files.push_back("build/ze/moe_router_block.bin");
  std::vector<ZeModule> modules;
  std::vector<ZeKernel> kernels;
  for (const auto& file:files) {
    modules.push_back(test_value(ZeModule::load(c,file)));
    kernels.push_back(test_value(modules.back().kernel("moe_router_block")));
  }

  std::mt19937 rng(7);
  std::normal_distribution<float> normal(0.f,1.f);
  std::vector<float> xs(H);
  const auto x=device(H*4), y=device(N*4);
  std::vector<ZeBuffer> routers;
  std::vector<uint16_t> rows(N*H);
  for (size_t i=0;i<W;++i) {
    for (auto& v:rows) v=uint16_t((rng()&0x8000u)|(0x3800u+rng()%0x400u));
    routers.push_back(device(rows.size()*2));
    put(routers.back(),rows.data(),rows.size()*2);
  }

  size_t differ=0, runs=0;
  for (size_t seed=0;seed<32;++seed) {
    for (auto& v:xs) v=normal(rng)*std::ldexp(1.f,int(seed%8)*3-9);
    put(x,xs.data(),H*4);
    std::vector<float> want(N), got(N);
    for (size_t k=0;k<kernels.size();++k) {
      auto one=test_value(ZeBatch::create(c,1));
      test_ok(one.add("router",kernels[k],{N/16,1,1},{128,1,1},
          {x,routers[seed%W],y,ZeArg::u32(H),ZeArg::u32(N|high_words)}));
      test_ok(one.prepare());
      std::fill(got.begin(),got.end(),7.f);
      put(y,got.data(),N*4);
      test_ok(one.run());
      test_ok(c.copy(got.data(),y.data<char>(),N*4));
      if (!k) want=got;
      else for (size_t i=0;i<N;++i,++runs) differ+=std::memcmp(&got[i],&want[i],4)!=0;
    }
  }
  std::printf("%zu rows compared, %zu differ\n",runs,differ);
  std::fflush(stdout);
  if (differ || !rounds) return differ!=0;

  std::vector<ZeBatch> lists;
  for (const auto& kernel:kernels) {
    auto list=test_value(ZeBatch::create(c,LIST));
    for (size_t i=0;i<LIST;++i)
      test_ok(list.add("router",kernel,{N/16,1,1},{128,1,1},{x,routers[i%W],y,ZeArg::u32(H),ZeArg::u32(N|high_words)}));
    test_ok(list.prepare());
    lists.push_back(std::move(list));
  }
  // Twice: the timed list, whose events write the caches back after every dispatch, and the engine's plain list, by the
  // host's clock around the whole of it.
  for (const bool timed:{true,false}) {
    std::vector<std::vector<double>> times(lists.size());
    for (size_t round=0;round<rounds;++round)
      for (size_t kind=0;kind<lists.size();++kind) {
        // Each kind takes each place in the round equally often.
        const size_t which=(kind+round)%lists.size();
        double us=0;
        if (timed) {
          test_ok(lists[which].run(true));
          for (const double ms:test_value(lists[which].timings()).dispatch_ms) us+=ms*1e3;
        } else {
          const auto start=std::chrono::steady_clock::now();
          test_ok(lists[which].run());
          us=std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-start).count();
        }
        times[which].push_back(us/LIST);
      }
    std::printf("%s list:\n",timed?"timed":"plain");
    for (size_t k=0;k<lists.size();++k) {
      std::ranges::sort(times[k]);
      std::printf("%6.2f us  (p10 %6.2f, p90 %6.2f)  %s\n",times[k][rounds/2],times[k][rounds/10],times[k][rounds*9/10],
                  files[k].c_str());
    }
  }
  return 0;
}
