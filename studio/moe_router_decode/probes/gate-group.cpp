// What does the seventeenth group of moe_route_decode and moe_router_decode cost? It only computes the shared gate's one row
// (moe_router_decode also repeats router row 1), 0.4-0.8 % of the bytes. Grid 17 against grid 16, the shipped binaries, lists of
// dispatches over sixteen router matrices in turn so that the weights come from memory. `gate-group [ROUNDS]`, from the root. Build:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/moe_router_decode/probes/gate-group.cpp -Wl,--start-group build/libqwen4_ze.a
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
//     -o build/moe_router_gate_group
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <random>
#include <string>
#include <vector>
using namespace zero;

int main(int argc,char** argv) {
  constexpr size_t H=2048, EXPERTS=256, W=16, LIST=16, T=8;
  const size_t rounds=argc>1?std::stoul(argv[1]):200;
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  std::mt19937 rng(5);
  std::normal_distribution<float> normal(0.f,1.f);
  std::vector<float> xs(T*H);
  for (auto& v:xs) v=normal(rng);
  std::vector<uint16_t> rows(EXPERTS*H);
  for (auto& v:rows) v=uint16_t(0x3800+rng()%0x400);
  std::vector<ZeBuffer> routers;
  for (size_t i=0;i<W;++i) { routers.push_back(device(rows.size()*2)); put(routers.back(),rows.data(),rows.size()*2); }
  const auto x=device(T*H*4), gate=device(H*2), y=device(T*EXPERTS*4), sum=device(T*64), counter=device(T*4), routes=device(T*8*8);
  put(x,xs.data(),xs.size()*4);
  put(gate,rows.data(),H*2);
  const std::vector<uint32_t> zeros(T,0);
  put(counter,zeros.data(),T*4);

  for (const std::string name:{"moe_route_decode","moe_router_decode"}) {
    auto module=test_value(ZeModule::load(c,"build/ze/"+name+".bin"));
    auto kernel=test_value(module.kernel(name.c_str()));
    for (const uint32_t tokens:{1u,3u,8u}) {
      std::vector<ZeBatch> lists;
      for (const uint32_t groups:{17u,16u,17u}) {
        auto list=test_value(ZeBatch::create(c,LIST));
        for (size_t i=0;i<LIST;++i) {
          if (name=="moe_route_decode")
            test_ok(list.add(name,kernel,{groups,tokens,1},{128,1,1},
                {x,routers[i%W],gate,y,sum,counter,routes,ZeArg::u32(8)}));
          else
            test_ok(list.add(name,kernel,{groups,tokens,1},{128,1,1},{x,routers[i%W],gate,y,sum}));
        }
        test_ok(list.prepare());
        lists.push_back(std::move(list));
      }
      std::vector<double> times[3];
      for (size_t round=0;round<rounds;++round)
        for (size_t kind=0;kind<3;++kind) {
          const size_t which=(kind+round)%3;
          test_ok(lists[which].run(true));
          double total=0;
          for (const double ms:test_value(lists[which].timings()).dispatch_ms) total+=ms;
          times[which].push_back(total*1e3/LIST);
        }
      for (auto& t:times) std::ranges::sort(t);
      std::printf("%-18s tokens %u: 17 groups %6.2f us, 16 groups %6.2f us, 17 again %6.2f us  (%.3fx)\n",name.c_str(),tokens,
                  times[0][rounds/2],times[1][rounds/2],times[2][rounds/2],times[0][rounds/2]/times[1][rounds/2]);
      std::fflush(stdout);
    }
  }
  return 0;
}
