// The shipped hc_down_prefill_long against a copy that reads the words in interleaved order (the scales as before):
// `check SHIPPED.bin NEW.bin [ROUNDS [UNIT]]`. UNIT is the bytes of one row's piece: 32 for this folder, 64 for
// ../weights-interleaved-64. Assemble the copy first, from the repository root:
//   cp -R studio/hc_down_prefill_long/weights-interleaved/. DIR && ocloc asm -file hc_down_prefill_long.bin -dump DIR -device arl-h
// - Bits: rows and tiles at 8 to 1,024 tokens, both tiled settings, with guards.
// - Time at each token count, eight weight matrices taking turns (ROUNDS = 0: no timing).
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <random>
using namespace zero;

// Rows of `count` in groups of eight (the last four rows as a group of four): the group's rows take turns every `unit` bytes.
static std::vector<uint8_t> interleave(const void* rows,size_t bytes,size_t count,size_t unit) {
  const auto* in=static_cast<const uint8_t*>(rows);
  std::vector<uint8_t> out(bytes);
  const size_t width=bytes/count;
  for (size_t row=0;row<count;++row) {
    const size_t first=row/8*8, members=std::min<size_t>(8,count-first), lane=row-first;
    for (size_t block=0;block<width/unit;++block)
      std::memcpy(&out[first*width+(block*members+lane)*unit],&in[row*width+block*unit],unit);
  }
  return out;
}

int main(int argc,char** argv) {
  test_require(argc>=3 && argc<=5,"check SHIPPED.bin NEW.bin [ROUNDS [UNIT]]");
  constexpr size_t H=2048, K=4*H, N=260, W=8, GUARD=64;
  const size_t rounds=argc>=4?std::stoul(argv[3]):64, unit=argc>=5?std::stoul(argv[4]):32;
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto load=[&](const std::string& file) {
    auto module=test_value(ZeModule::load(c,file));
    auto k=test_value(module.kernel("hc_down_prefill_long"));
    return std::pair(std::move(module),std::move(k));
  };
  const auto shipped=load(argv[1]), fresh=load(argv[2]);
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  auto get=[&](const ZeBuffer& b,size_t floats) {
    std::vector<float> out(floats);
    test_ok(c.copy(out.data(),b.data<char>(),floats*4));
    return out;
  };
  auto u=[](uint32_t v) { return ZeArg::u32(v); };
  std::mt19937 rng(7);
  std::normal_distribution<float> normal(0.f,1.f);
  auto noise=[&](size_t floats) {
    std::vector<float> v(floats);
    for (auto& x:v) x=normal(rng);
    return v;
  };
  std::vector<uint32_t> q(N*K/4);
  for (auto& v:q) v=rng();
  std::vector<uint16_t> s(N*256);
  for (auto& v:s) v=uint16_t(0x1000+rng()%0x1800);
  const auto turned=interleave(q.data(),N*K,N,unit);
  // [kind][matrix]: kind 0 the shipped order, 1 interleaved.
  std::vector<ZeBuffer> words[2], scales;
  for (size_t i=0;i<W;++i) {
    words[0].push_back(device(N*K)); words[1].push_back(device(N*K)); scales.push_back(device(N*512));
    put(words[0][i],q.data(),N*K); put(words[1][i],turned.data(),N*K); put(scales[i],s.data(),s.size()*2);
  }

  size_t differ=0, past=0, values=0;
  for (const size_t count:{8,40,128,256,1024}) {
    const size_t rows=count*N, tiles=(count+7)/8*2048;
    const auto x=device(count*K*4), norms=device(count*4*4), w=device(K*4);
    const auto y=device((rows+GUARD)*4), tile=device((tiles+GUARD)*4);
    auto xs=noise(count*K), ns=noise(count*4), ws=noise(K);
    for (auto& v:ns) v=0.5f+std::abs(v);
    put(x,xs.data(),xs.size()*4); put(norms,ns.data(),ns.size()*4); put(w,ws.data(),ws.size()*4);
    const std::vector<float> guard_y(rows+GUARD,7.f), guard_t(tiles+GUARD,7.f);
    const std::array<uint32_t,3> grid{1,uint32_t((count+31)/32),1};
    auto make=[&](int kind,uint32_t tiled,size_t matrix) {
      auto batch=test_value(ZeBatch::create(c,1));
      test_ok(batch.add("long",(kind?fresh:shipped).second,grid,{256,1,1},
          {x,norms,words[kind][matrix],scales[matrix],y,u(uint32_t(count)),tiled?tile:y,u(tiled),w}));
      test_ok(batch.prepare());
      return batch;
    };
    for (const uint32_t tiled:{0u,1u}) {
      std::vector<float> got[2], got_tiles[2];
      for (int kind=0;kind<2;++kind) {
        auto batch=make(kind,tiled,0);
        put(y,guard_y.data(),guard_y.size()*4); put(tile,guard_t.data(),guard_t.size()*4);
        test_ok(batch.run());
        got[kind]=get(y,rows+GUARD); got_tiles[kind]=get(tile,tiles+GUARD);
      }
      for (size_t i=0;i<got[0].size();++i) differ+=std::memcmp(&got[0][i],&got[1][i],4)!=0;
      for (size_t i=0;i<got_tiles[0].size();++i) differ+=std::memcmp(&got_tiles[0][i],&got_tiles[1][i],4)!=0;
      for (size_t i=rows;i<rows+GUARD;++i) past+=got[1][i]!=7.f;
      for (size_t i=tiles;i<tiles+GUARD;++i) past+=got_tiles[1][i]!=7.f;
      values+=got[0].size()+got_tiles[0].size();
    }
    std::printf("count %-5zu checked\n",count);
    std::fflush(stdout);
    if (!rounds || differ || past) continue;
    std::vector<ZeBatch> batches[2];
    for (int kind=0;kind<2;++kind)
      for (size_t i=0;i<W;++i) batches[kind].push_back(make(kind,0,i));
    std::vector<double> times[2];
    for (size_t round=0;round<rounds;++round)
      for (size_t kind=0;kind<2;++kind) {
        auto& batch=batches[kind][round%W];
        test_ok(batch.run(true));
        times[kind].push_back(test_value(batch.timings()).dispatch_ms.back()*1e3);
      }
    for (size_t kind=0;kind<2;++kind) {
      std::ranges::sort(times[kind]);
      std::printf("count %-5zu %-12s median %8.1f us  (p10 %8.1f, p90 %8.1f)\n",count,kind?"interleaved":"shipped",
                  times[kind][rounds/2],times[kind][rounds/10],times[kind][rounds*9/10]);
    }
  }
  std::printf("%zu values compared: %zu differ, %zu written past the end\n",values,differ,past);
  return differ || past;
}
