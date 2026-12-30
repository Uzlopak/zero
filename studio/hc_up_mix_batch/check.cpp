// A new hc_up_mix_batch against an older one: `check OLD.bin NEW.bin [ROUNDS [probe]]`. With a fourth argument it times a
// probe whose values differ.
// - Bits: the engine's shape (width 2048, four streams, 256 values a row) with 2 to 8 tokens, and 20 and 64 tokens for the
//   partial tiles, at x strides 256 and 260, on random inputs. The whole of mixed and a guard behind it are compared.
// - Time: a list of 16 dispatches of each in turn, eight weight matrices (14 MB) taking turns, so that the weights come from
//   memory as in a step. ROUNDS 0 leaves it out.
// Build from the root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/hc_up_mix_batch/check.cpp -Wl,--start-group build/libqwen4_ze.a
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
//     -o build/hc_up_mix_batch_check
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
  test_require(argc>=3 && argc<=5,"check OLD.bin NEW.bin [ROUNDS [probe]]");
  const bool probe=argc==5;
  constexpr uint32_t WIDTH=2048, STREAMS=4, RANK=256, BLOCK=212, W=8, LIST=16, MOST=64;
  constexpr size_t ROWS=size_t(WIDTH)*STREAMS, GUARD=size_t(MOST)*WIDTH+64;
  const size_t rounds=argc>=4?std::stoul(argv[3]):50;
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto load=[&](const std::string& file) {
    auto module=test_value(ZeModule::load(c,file));
    auto k=test_value(module.kernel("hc_up_mix_batch"));
    return std::pair(std::move(module),std::move(k));
  };
  const auto older=load(argv[1]), fresh=load(argv[2]);
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  auto get=[&](const ZeBuffer& b) {
    std::vector<uint32_t> out(GUARD);
    test_ok(c.copy(out.data(),b.data<char>(),GUARD*4));
    return out;
  };
  const auto x=device(size_t(MOST)*(RANK+4)*4), weights=device(ROWS*BLOCK), residual=device(size_t(MOST)*ROWS*4),
      w=device(ROWS*4), norms=device(size_t(MOST)*STREAMS*4), mixed_old=device(GUARD*4), mixed_new=device(GUARD*4);
  auto add=[&](ZeBatch& to,bool is_new,const ZeBuffer& matrix,const ZeBuffer& out,uint32_t tokens,uint32_t stride) {
    return to.add("hc_up_mix_batch",is_new?fresh.second:older.second,{(tokens+7)/8,WIDTH/32,1},{128,1,1},
        {x,matrix,residual,w,norms,out,ZeArg::u32(tokens),ZeArg::u32(WIDTH),ZeArg::u32(stride)});
  };

  std::mt19937 rng(11);
  std::normal_distribution<float> normal(0.f,1.f);
  std::vector<uint8_t> packed(ROWS*BLOCK);
  const auto fill=[&]() {
    for (auto& v:packed) v=uint8_t(rng());
    // Each block ends in its FP16 scale: keep it finite and small.
    for (size_t row=0;row<ROWS;++row) {
      const uint16_t d=uint16_t(0x1400+rng()%0x800);
      std::memcpy(packed.data()+row*BLOCK+208,&d,2);
    }
    put(weights,packed.data(),packed.size());
  };
  size_t differ=0, runs=0;
  for (const uint32_t stride:{RANK,RANK+4})
    for (const uint32_t tokens:{2u,3u,4u,5u,6u,7u,8u,20u,64u}) {
      auto batch=test_value(ZeBatch::create(c,2));
      test_ok(add(batch,false,weights,mixed_old,tokens,stride));
      test_ok(add(batch,true,weights,mixed_new,tokens,stride));
      test_ok(batch.prepare());
      for (size_t seed=0;seed<3;++seed,++runs) {
        fill();
        std::vector<float> xs(size_t(tokens)*stride), rs(size_t(tokens)*ROWS), ws(ROWS), ns(size_t(tokens)*STREAMS),
            guard(GUARD,7.f);
        for (auto& v:xs) v=normal(rng);
        for (auto& v:rs) v=normal(rng)*3.f;
        for (auto& v:ws) v=0.2f+std::abs(normal(rng));
        for (auto& v:ns) v=0.3f+std::abs(normal(rng));
        put(x,xs.data(),xs.size()*4); put(residual,rs.data(),rs.size()*4); put(w,ws.data(),ws.size()*4);
        put(norms,ns.data(),ns.size()*4); put(mixed_old,guard.data(),GUARD*4); put(mixed_new,guard.data(),GUARD*4);
        test_ok(batch.run());
        const auto got=get(mixed_new), want=get(mixed_old);
        for (size_t i=0;i<GUARD;++i)
          if (got[i]!=want[i] && ++differ<=8)
            std::printf("tokens %u stride %u seed %zu at %zu: %08x, old %08x\n",tokens,stride,seed,i,got[i],want[i]);
      }
    }
  std::printf("%zu runs: values that differ %zu\n",runs,differ);
  std::fflush(stdout);
  if (!rounds || (differ && !probe)) return differ!=0;

  std::vector<ZeBuffer> matrices;
  for (size_t i=0;i<W;++i) {
    matrices.push_back(device(ROWS*BLOCK));
    test_ok(c.copy(matrices.back().data<char>(),weights.data<char>(),ROWS*BLOCK));
  }
  for (const uint32_t tokens:{2u,5u,8u}) {
    std::vector<ZeBatch> lists;
    for (size_t kind=0;kind<3;++kind) {
      auto list=test_value(ZeBatch::create(c,LIST));
      for (size_t i=0;i<LIST;++i) test_ok(add(list,kind==1,matrices[i%(getenv("ONE")?1:W)],mixed_new,tokens,RANK+4));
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
        times[which].push_back(sum*1e3/LIST);
      }
    for (auto& t:times) std::ranges::sort(t);
    std::printf("tokens %u: old %7.2f us, new %7.2f us, old again %7.2f us  (%.3fx)\n",tokens,times[0][rounds/2],
                times[1][rounds/2],times[2][rounds/2],times[0][rounds/2]/times[1][rounds/2]);
    std::fflush(stdout);
  }
  return 0;
}
