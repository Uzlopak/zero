// How fast can one short dispatch read a down matrix's words (260 rows of 8192 bytes) from memory? read_bw sums them; eight
// matrices take turns, as in check.cpp. `floor [ROUNDS]`, from the root. Build:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/hc_down_decode/probes/floor.cpp -Wl,--start-group build/libqwen4_ze.a
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
//     -o build/hc_down_floor
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <string>
#include <vector>
using namespace zero;

int main(int argc,char** argv) {
  constexpr size_t BYTES=260*8192, W=8;
  const size_t rounds=argc>1?std::stoul(argv[1]):400;
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto module=test_value(ZeModule::load(c,"build/ze/read_bw.bin"));
  auto kernel=test_value(module.kernel("read_bw"));
  const auto out=test_value(ZeBuffer::create(c,1<<20,ZeMemory::device));
  std::vector<ZeBuffer> data;
  const std::vector<uint32_t> zeros(BYTES/4,0);
  for (size_t i=0;i<W;++i) {
    data.push_back(test_value(ZeBuffer::create(c,BYTES,ZeMemory::device)));
    test_ok(c.copy(data.back().data<char>(),zeros.data(),BYTES));
  }
  for (const uint32_t groups:{16u,33u,66u,132u}) {
    // A list of many dispatches, as in check.cpp.
    constexpr size_t LIST=64;
    auto list=test_value(ZeBatch::create(c,LIST));
    for (size_t i=0;i<LIST;++i)
      test_ok(list.add("read",kernel,{groups,1,1},{128,1,1},{data[i%W],out,ZeArg::u32(uint32_t(BYTES/16))}));
    test_ok(list.prepare());
    std::vector<double> times;
    for (size_t round=0;round<rounds;++round) {
      test_ok(list.run(true));
      double sum=0;
      for (const double ms:test_value(list.timings()).dispatch_ms) sum+=ms;
      times.push_back(sum*1e3/LIST);
    }
    std::ranges::sort(times);
    std::printf("%3u groups  median %6.2f us  (p10 %6.2f, p90 %6.2f)  %5.1f GB/s\n",groups,times[rounds/2],times[rounds/10],
                times[rounds*9/10],double(BYTES)/times[rounds/2]/1e3);
  }
  return 0;
}
