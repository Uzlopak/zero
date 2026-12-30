// Can hc_up_mix_8 take hc_up_mix_row's place at one token? Both have the same arguments:
// `one-row ROW.bin BATCH.bin [ROUNDS]`. Compares the bits, then times a list of 40 dispatches, one for each layer's own
// weights, in turn (ROW, BATCH, ROW again).
// Build from the root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/hc_up_mix_8/one-row.cpp -Wl,--start-group build/libqwen4_ze.a
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
//     -o build/unify/one-row
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <random>
#include <string>
#include <vector>
using namespace zero;

int main(int argc,char** argv) {
  test_require(argc==3 || argc==4,"one-row ROW.bin BATCH.bin [ROUNDS]");
  constexpr uint32_t WIDTH=2048, STREAMS=4, RANK=256, BLOCK=212, LAYERS=40;
  constexpr size_t ROWS=size_t(WIDTH)*STREAMS, GUARD=size_t(WIDTH)+64;
  const size_t rounds=argc==4?std::stoul(argv[3]):40;
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto load=[&](const std::string& file,const char* name) {
    auto module=test_value(ZeModule::load(c,file));
    auto k=test_value(module.kernel(name));
    return std::pair(std::move(module),std::move(k));
  };
  const auto row=load(argv[1],"hc_up_mix_row"), batch_kernel=load(argv[2],"hc_up_mix_8");
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  auto get=[&](const ZeBuffer& b) {
    std::vector<uint32_t> out(GUARD);
    test_ok(c.copy(out.data(),b.data<char>(),GUARD*4));
    return out;
  };
  const auto x=device((RANK+STREAMS)*4*8), weights=device(ROWS*BLOCK*LAYERS), residual=device(ROWS*4*8), w=device(ROWS*4),
      norms=device(STREAMS*4*8), mixed_row=device(GUARD*4), mixed_batch=device(GUARD*4);
  auto add=[&](ZeBatch& to,bool is_batch,size_t layer,const ZeBuffer& out) {
    return to.add(is_batch?"hc_up_mix_8":"hc_up_mix_row",is_batch?batch_kernel.second:row.second,
        {1,WIDTH/(is_batch?32u:16u),1},{is_batch?128u:64u,1,1},
        {x,ZeArg(weights,layer*ROWS*BLOCK),residual,w,norms,out,ZeArg::u32(1),ZeArg::u32(WIDTH),ZeArg::u32(RANK+STREAMS)});
  };

  std::mt19937 rng(11);
  std::normal_distribution<float> normal(0.f,1.f);
  std::vector<uint8_t> packed(ROWS*BLOCK*LAYERS);
  for (auto& v:packed) v=uint8_t(rng());
  // Each block ends in its FP16 scale: keep it finite and small.
  for (size_t i=0;i<ROWS*LAYERS;++i) {
    const uint16_t d=uint16_t(0x1400+rng()%0x800);
    std::memcpy(packed.data()+i*BLOCK+208,&d,2);
  }
  put(weights,packed.data(),packed.size());
  size_t differ=0, written=0, runs=0;
  auto one=test_value(ZeBatch::create(c,2));
  test_ok(add(one,false,0,mixed_row));
  test_ok(add(one,true,0,mixed_batch));
  test_ok(one.prepare());
  for (size_t seed=0;seed<20;++seed,++runs) {
    std::vector<float> xs(RANK+STREAMS), rs(ROWS), ws(ROWS), ns(STREAMS), guard(GUARD,7.f);
    for (auto& v:xs) v=normal(rng);
    for (auto& v:rs) v=normal(rng)*3.f;
    for (auto& v:ws) v=0.2f+std::abs(normal(rng));
    for (auto& v:ns) v=0.3f+std::abs(normal(rng));
    put(x,xs.data(),xs.size()*4); put(residual,rs.data(),rs.size()*4); put(w,ws.data(),ws.size()*4);
    put(norms,ns.data(),ns.size()*4); put(mixed_row,guard.data(),GUARD*4); put(mixed_batch,guard.data(),GUARD*4);
    test_ok(one.run());
    const auto want=get(mixed_row), got=get(mixed_batch);
    for (size_t i=0;i<GUARD;++i) { differ+=got[i]!=want[i]; written+=i<WIDTH && want[i]!=0x40e00000u; }
  }
  std::printf("%zu runs: values that differ %zu (%zu written by row)\n",runs,differ,written);
  std::fflush(stdout);
  if (differ || !written) return 1;

  std::vector<ZeBatch> lists;
  for (size_t kind=0;kind<3;++kind) {
    auto list=test_value(ZeBatch::create(c,LAYERS));
    for (size_t l=0;l<LAYERS;++l) test_ok(add(list,kind==1,l,kind==1?mixed_batch:mixed_row));
    test_ok(list.prepare());
    lists.push_back(std::move(list));
  }
  std::vector<double> times[3];
  for (size_t round=0;round<rounds;++round)
    for (size_t kind=0;kind<3;++kind) {
      const size_t which=(kind+round)%3;
      test_ok(lists[which].run(true));
      double sum=0;
      for (const double ms:test_value(lists[which].timings()).dispatch_ms) sum+=ms;
      times[which].push_back(sum*1e3/LAYERS);
    }
  for (auto& t:times) std::ranges::sort(t);
  std::printf("us a dispatch: row %6.2f, batch %6.2f, row again %6.2f  (batch takes %.3fx of row)\n",times[0][rounds/2],
              times[1][rounds/2],times[2][rounds/2],times[1][rounds/2]/times[0][rounds/2]);
  return 0;
}
