// hc_pack and hc_down_prefill_long on one prompt chunk, whole and in slices of tokens: pack(slice 0), down(slice 0),
// pack(slice 1), ... on the engine's plain list. A slice that fits the L2 lets the down kernel find x there. Offsets are views
// of the same buffers, so the kernels are the shipped ones. Compares x, norms, low and the tiles with the first size.
//   slices TOKENS ROUNDS SLICE...          TOKENS and SLICE multiples of 32
// PACK=FILE in the environment takes another hc_pack binary; the last line of each size then is a checksum of the outputs, to
// compare two binaries by.
// Build from the repository root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/hc_pack/chain/slices.cpp build/libqwen4_ze.a build/libzero_ze.a \
//     build/libzero_core.a build/librapidyaml.a -lze_loader -o build/hc_pack-slices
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
  if (argc<4) { std::puts("slices TOKENS ROUNDS SLICE..."); return 1; }
  auto number=[&](int i) { uint32_t v=0; std::from_chars(argv[i],argv[i]+std::strlen(argv[i]),v); return v; };
  const uint32_t m=number(1), rounds=number(2);
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const char* other=std::getenv("PACK");
  auto pack_module=test_value(ZeModule::load(c,other?other:"build/ze/hc_pack.bin"));
  auto down_module=test_value(ZeModule::load(c,"build/ze/hc_down_prefill_long.bin"));
  auto pack=test_value(pack_module.kernel("hc_pack"));
  auto down=test_value(down_module.kernel("hc_down_prefill_long"));
  auto arena=test_value(ZeArena::create(c));
  auto take=[&](size_t floats) { return test_value(arena.take(floats*4)); };
  std::mt19937 rng(5+m);
  auto put=[&](const ZeBuffer& b,const std::vector<float>& v) { test_ok(c.copy(b.data<char>(),v.data(),v.size()*4)); };
  const size_t x_floats=size_t(m)*8192, norm_floats=size_t(m)*4, low_floats=size_t(m)*260, tile_floats=size_t(m)/8*2048;
  const auto vx=qwen4_test_noise(rng,x_floats,1.f), vl=qwen4_test_noise(rng,low_floats,1.f);
  const auto x=take(x_floats), packed=take(x_floats), norms=take(norm_floats), block=take(size_t(m)*2048), low=take(low_floats),
             tiles=take(tile_floats), w=take(8192), words=take(264*2048*2), scales=take(264*256);
  put(block,qwen4_test_noise(rng,size_t(m)*2048,1e-3f));
  put(w,qwen4_test_noise(rng,8192,1.f));
  put(words,qwen4_test_noise(rng,264*2048*2,1.f));
  std::vector<uint16_t> half(264*512);
  for (auto& h:half) h=uint16_t(0x1000+rng()%0x1800);
  test_ok(c.copy(scales.data<char>(),half.data(),half.size()*2));

  struct Order {
    uint32_t slice;
    ZeBatch batch;
    std::vector<double> times;
    std::vector<char> out;
  };
  std::vector<Order> orders;
  for (int a=3;a<argc;++a) {
    const uint32_t slice=std::min(number(a),m);
    auto batch=test_value(ZeBatch::create(c,2*((m+slice-1)/slice)));
    for (uint32_t first=0;first<m;first+=slice) {
      const uint32_t n=std::min(slice,m-first);
      const ZeArg xs(x,size_t(first)*32768), ns(norms,size_t(first)*16), ls(low,size_t(first)*1040);
      test_ok(batch.add("hc_pack",pack,{n*4,1,1},{128,1,1},
          {xs,w,ZeArg(packed,size_t(first)*32768),ns,ZeArg(block,size_t(first)*8192),ls,ZeArg::f32(1e-6f),ZeArg::u32(1)}));
      test_ok(batch.add("hc_down_prefill_long",down,{1,(n+31)/32,1},{256,1,1},
          {xs,ns,words,scales,ls,ZeArg::u32(n),ZeArg(tiles,size_t(first)/8*8192),ZeArg::u32(1),w}));
    }
    test_ok(batch.prepare());
    orders.push_back({slice,std::move(batch),{},{}});
  }
  for (auto& o:orders) {
    put(x,vx);
    put(low,vl);
    test_ok(o.batch.run());
    size_t at=0;
    o.out.resize((x_floats+norm_floats+low_floats+tile_floats)*4);
    for (const auto& [buffer,floats]:{std::pair{&x,x_floats},{&norms,norm_floats},{&low,low_floats},{&tiles,tile_floats}}) {
      test_ok(c.copy(o.out.data()+at,buffer->data<char>(),floats*4));
      at+=floats*4;
    }
  }
  for (uint32_t r=0;r<rounds;++r)
    for (size_t j=0;j<orders.size();++j) {
      auto& o=orders[(r+j)%orders.size()];
      put(x,vx);
      test_ok(o.batch.run());  // warms the caches and the clock
      const auto start=std::chrono::steady_clock::now();
      test_ok(o.batch.run());
      o.times.push_back(std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-start).count());
    }
  for (auto& o:orders) {
    std::ranges::sort(o.times);
    uint64_t sum=1469598103934665603ull;
    for (const char byte:o.out) sum=(sum^uint8_t(byte))*1099511628211ull;
    std::printf("tokens %u slice %5u  us %8.1f (%.1f-%.1f)  %s %016llx\n",m,o.slice,o.times[o.times.size()/2],o.times[o.times.size()/10],
                o.times[o.times.size()*9/10],o.out==orders[0].out?"same":"differs",static_cast<unsigned long long>(sum));
  }
  return 0;
}
