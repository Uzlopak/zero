// hc_down_prefill_xmx against the shipped kernels on random inputs: `check KERNELS_DIR NEW.bin [ROUNDS]`.
// The new kernel gets its words and scales in interleave()'s order.
// - Bits: at 1, 8, 16, 24, 40, 64 and 120 tokens, the rank and gate rows are hc_down_prefill_long's, both into y and in
//   tiles, given hc_down_decode's norms. One token is compared with long's first of eight, as long keeps one sum instead of
//   its partial sums off a multiple of 8. Residuals and norms past the count are NaN, so a row that used one would show.
// - Nothing else is written: y past the count, its rank rows when tiled, and the tiles of tokens past the count.
// - Time against hc_down_prefill (which reads the packed copy that hc_pack writes, not counted here), eight weight matrices
//   taking turns, as each layer has its own (ROUNDS = 0: no timing).
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <limits>
#include <random>
#include <string>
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
  test_require(argc>=3 && argc<=4,"check KERNELS_DIR NEW.bin [ROUNDS]");
  // T tokens of room; Y floats of y and TILES floats of tiles, with a tile of guard each.
  constexpr size_t H=2048, K=4*H, N=260, RANK=256, T=128, W=8, Y=(T+8)*N, TILES=(T/8+1)*2048;
  const size_t rounds=argc==4?std::stoul(argv[3]):160;
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto load=[&](const std::string& file,const char* kernel) {
    auto module=test_value(ZeModule::load(c,file));
    auto k=test_value(module.kernel(kernel));
    return std::pair(std::move(module),std::move(k));
  };
  const std::string dir=argv[1];
  const auto decode=load(dir+"/hc_down_decode.bin","hc_down_decode");
  const auto wide=load(dir+"/hc_down_prefill_long.bin","hc_down_prefill_long");
  const auto old=load(dir+"/hc_down_prefill.bin","hc_down_prefill");
  const auto fresh=load(argv[2],"hc_down_prefill_xmx");
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  auto get=[&](const ZeBuffer& b,size_t floats) {
    std::vector<float> out(floats);
    test_ok(c.copy(out.data(),b.data<char>(),floats*4));
    return out;
  };
  auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto x=device(T*K*4), x_new=device(T*K*4), x_one=device(K*4), w=device(K*4);
  const auto words=device(N*K), scales=device(N*256*2), words_new=device(N*K), scales_new=device(N*256*2);
  const auto norms=device(T*16), norms_new=device(T*16), n_one=device(16), y_one=device(N*4);
  const auto y_long=device(Y*4), y_new=device(Y*4), t_long=device(TILES*4), t_new=device(TILES*4);
  auto long_batch=[&](uint32_t count,bool tiled) {
    auto batch=test_value(ZeBatch::create(c,1));
    test_ok(batch.add("long",wide.second,{1,(count+31)/32,1},{256,1,1},
        {x,norms,words,scales,y_long,u(count),tiled?t_long:y_long,u(tiled),w}));
    test_ok(batch.prepare());
    return batch;
  };
  auto new_batch=[&](uint32_t count,bool tiled,const ZeBuffer& in,const ZeBuffer& in_norms,const ZeBuffer& q,const ZeBuffer& s) {
    auto batch=test_value(ZeBatch::create(c,1));
    test_ok(batch.add("new",fresh.second,{17,(count+7)/8,1},{128,1,1},
        {in,in_norms,q,s,y_new,u(count),tiled?t_new:y_new,u(tiled),w}));
    test_ok(batch.prepare());
    return batch;
  };
  auto one=test_value(ZeBatch::create(c,1));
  test_ok(one.add("decode",decode.second,{130,1,1},{128,1,1},
      {x_one,w,words,scales,y_one,n_one,u(H),u(N),u(RANK),ZeArg::f32(0.25f),ZeArg::f32(1e-6f)}));
  test_ok(one.prepare());

  const uint32_t counts[]={1,8,16,24,40,64,120};
  size_t differ[2]={}, past=0, runs=0;
  std::mt19937 rng(17);
  std::normal_distribution<float> normal(0.f,1.f);
  for (size_t seed=0;seed<4;++seed) {
    // Magnitudes from far below one to far above, so that rows land on both sides of the SiLU's limits; each token its own.
    std::vector<float> xs(T*K), ws(K), r(T*4);
    for (size_t t=0;t<T;++t)
      for (size_t i=0;i<K;++i) xs[t*K+i]=normal(rng)*std::ldexp(1.f,int((seed+t)%8)*3-9);
    for (auto& v:ws) v=0.2f+std::abs(normal(rng));
    std::vector<uint32_t> q(N*K/4);
    for (auto& v:q) v=rng();
    std::vector<uint16_t> s(N*256);
    for (auto& v:s) v=uint16_t(0x1000+rng()%0x1800);
    put(x,xs.data(),xs.size()*4); put(w,ws.data(),ws.size()*4);
    put(words,q.data(),q.size()*4); put(scales,s.data(),s.size()*2);
    put(words_new,interleave(q.data(),N*K,N,32).data(),N*K); put(scales_new,interleave(s.data(),N*256*2,N,2).data(),N*256*2);
    for (size_t t=0;t<T;++t) {
      put(x_one,&xs[t*K],K*4);
      test_ok(one.run());
      const auto got=get(n_one,4);
      std::copy(got.begin(),got.end(),&r[t*4]);
    }
    put(norms,r.data(),r.size()*4);
    for (const uint32_t count:counts) {
      std::vector<float> xcut=xs, rcut=r;
      std::fill(xcut.begin()+count*K,xcut.end(),std::numeric_limits<float>::quiet_NaN());
      std::fill(rcut.begin()+count*4,rcut.end(),std::numeric_limits<float>::quiet_NaN());
      put(x_new,xcut.data(),xcut.size()*4); put(norms_new,rcut.data(),rcut.size()*4);
      for (const bool tiled:{false,true}) {
        const std::vector<float> guard(Y,7.f), tguard(TILES,7.f);
        put(y_long,guard.data(),Y*4); put(t_long,tguard.data(),TILES*4);
        auto reference=long_batch(count==1?8:count,tiled);
        test_ok(reference.run());
        const auto want=get(y_long,Y), want_tiles=get(t_long,TILES);
        auto batch=new_batch(count,tiled,x_new,norms_new,words_new,scales_new);
        for (size_t run=0;run<2;++run,++runs) {
          put(y_new,guard.data(),Y*4); put(t_new,tguard.data(),TILES*4);
          test_ok(batch.run());
          const auto got=get(y_new,Y), tiles=get(t_new,TILES);
          // Row i of token t in the tiles: (t / 8) * 2048 + i * 8 + t % 8.
          std::vector<bool> written(TILES,false);
          for (size_t t=0;t<count;++t)
            for (size_t i=0;i<N;++i) {
              if (tiled && i<RANK) {
                const size_t at=t/8*2048+i*8+t%8;
                written[at]=true;
                differ[0]+=std::memcmp(&tiles[at],&want_tiles[at],4)!=0;
                past+=got[t*N+i]!=7.f;
              } else differ[i>=RANK]+=std::memcmp(&got[t*N+i],&want[t*N+i],4)!=0;
            }
          for (size_t i=count*N;i<Y;++i) past+=got[i]!=7.f;
          for (size_t i=0;i<TILES;++i) past+=!written[i] && tiles[i]!=7.f;
        }
      }
    }
    std::printf("input %zu checked\n",seed);
    std::fflush(stdout);
  }
  std::printf("%zu runs on 4 inputs: rank rows that differ from long's %zu, gate rows %zu, written elsewhere %zu\n",
              runs,differ[0],differ[1],past);
  std::fflush(stdout);
  const bool wrong=differ[0] || differ[1] || past;
  if (!rounds || wrong) return wrong;

  std::vector<ZeBuffer> more_words, more_scales, mixed_words, mixed_scales;
  for (size_t i=0;i<W;++i) {
    more_words.push_back(device(N*K)); more_scales.push_back(device(N*256*2));
    mixed_words.push_back(device(N*K)); mixed_scales.push_back(device(N*256*2));
    test_ok(c.copy(more_words.back().data<char>(),words.data<char>(),N*K));
    test_ok(c.copy(more_scales.back().data<char>(),scales.data<char>(),N*256*2));
    test_ok(c.copy(mixed_words.back().data<char>(),words_new.data<char>(),N*K));
    test_ok(c.copy(mixed_scales.back().data<char>(),scales_new.data<char>(),N*256*2));
  }
  // Never time hc_down_prefill off a multiple of eight: with one token it loops practically for ever and hangs the GPU
  // (2026-12-26). The engine gives one token to hc_down_decode.
  for (const uint32_t count:{8u,16u,32u,64u,120u}) {
    std::vector<ZeBatch> batches[2];
    for (size_t i=0;i<W;++i) {
      auto batch=test_value(ZeBatch::create(c,1));
      // The short kernel's packed input is x here: the time does not depend on the values.
      test_ok(batch.add("short",old.second,{(N+7)/8,(count+31)/32,1},{128,1,1},
          {x,norms,more_words[i],more_scales[i],y_long,u(count),y_long,u(0)}));
      test_ok(batch.prepare());
      batches[0].push_back(std::move(batch));
      batches[1].push_back(new_batch(count,false,x,norms,mixed_words[i],mixed_scales[i]));
    }
    std::vector<double> times[2];
    for (size_t round=0;round<rounds;++round)
      for (size_t kind=0;kind<2;++kind) {
        auto& batch=batches[kind][round%W];
        test_ok(batch.run(true));
        times[kind].push_back(test_value(batch.timings()).dispatch_ms.back()*1e3);
      }
    for (size_t kind=0;kind<2;++kind) {
      std::ranges::sort(times[kind]);
      std::printf("count %-4u %-19s median %7.1f us  (p10 %7.1f, p90 %7.1f)\n",count,kind?"hc_down_prefill_xmx":"hc_down_prefill",
                  times[kind][rounds/2],times[kind][rounds/10],times[kind][rounds*9/10]);
    }
  }
  return 0;
}
