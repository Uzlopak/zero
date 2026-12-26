// hc_down_verify_xmx against the shipped kernels on random inputs: `check KERNELS_DIR NEW.bin [ROUNDS [WORDS SCALES]]`.
// The new kernel gets its words and scales in interleave()'s order, with pieces of WORDS and SCALES bytes a row (default 32
// and 2; SCALES 0: the scales as before).
// - Rows: for every m of 1..8, each token t < m has the bits of hc_down_prefill_long's token t of eight, given hc_down_decode's
//   norms of that token. Eight, because a group whose token count is no multiple of 8 keeps one sum instead of long's
//   partial sums. The tokens from m on hold NaN, so a row that used one would show.
// - Norms: the bits of hc_down_decode's, token by token.
// - The head's shape, 256 rows: the same rank rows.
// - Time against hc_down_verify at 1, 2, 4 and 8 tokens, eight weight matrices taking turns, as each layer has its own
//   (ROUNDS = 0: no timing).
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
  test_require(argc>=3 && argc<=6 && argc!=5,"check KERNELS_DIR NEW.bin [ROUNDS [WORDS SCALES]]");
  constexpr size_t H=2048, K=4*H, N=260, RANK=256, T=8, W=8, GUARD=T*N+32, NORMS=T*4+32;
  const size_t rounds=argc>=4?std::stoul(argv[3]):160;
  const size_t words_unit=argc==6?std::stoul(argv[4]):32, scales_unit=argc==6?std::stoul(argv[5]):2;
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
  const auto old=load(dir+"/hc_down_verify.bin","hc_down_verify");
  const auto fresh=load(argv[2],"hc_down_verify_xmx");
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  auto get=[&](const ZeBuffer& b,size_t floats) {
    std::vector<float> out(floats);
    test_ok(c.copy(out.data(),b.data<char>(),floats*4));
    return out;
  };
  auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto x=device(T*K*4), x_one=device(K*4), x_new=device(T*K*4), w=device(K*4);
  const auto words=device(N*K), scales=device(N*256*2), words_new=device(N*K), scales_new=device(N*256*2);
  const auto y_one=device(N*4), y_long=device(T*N*4), y_old=device(T*N*4), y_new=device(GUARD*4);
  const auto n_one=device(4*4), n_long=device(T*4*4), n_old=device(T*4*4), n_new=device(NORMS*4);
  // hc_down_verify and hc_down_verify_xmx share their arguments.
  auto verify=[&](ZeBatch& to,bool mine,uint32_t n,uint32_t m,const ZeBuffer& q_in,const ZeBuffer& s_in) {
    const ZeBuffer& x_in=mine?x_new:x;
    const ZeBuffer& y=mine?y_new:y_old;
    const ZeBuffer& norms=mine?n_new:n_old;
    const std::array<uint32_t,3> grid{mine?(n>RANK?17u:16u):(n+1)/2,1,1};
    return to.add(mine?"new":"verify",mine?fresh.second:old.second,grid,{128,1,1},
        {x_in,w,q_in,s_in,y,norms,u(H),u(n),u(RANK),ZeArg::f32(0.25f),ZeArg::f32(1e-6f),u(m)});
  };
  auto one=test_value(ZeBatch::create(c,1));
  test_ok(one.add("decode",decode.second,{130,1,1},{128,1,1},
      {x_one,w,words,scales,y_one,n_one,u(H),u(N),u(RANK),ZeArg::f32(0.25f),ZeArg::f32(1e-6f)}));
  test_ok(one.prepare());
  auto reference=test_value(ZeBatch::create(c,1));
  test_ok(reference.add("long",wide.second,{1,1,1},{256,1,1},{x,n_long,words,scales,y_long,u(T),y_long,u(0),w}));
  test_ok(reference.prepare());
  std::vector<ZeBatch> news, heads;
  for (uint32_t m=1;m<=T;++m) {
    for (auto* list:{&news,&heads}) {
      auto batch=test_value(ZeBatch::create(c,1));
      test_ok(verify(batch,true,list==&heads?RANK:N,m,words_new,scales_new));
      test_ok(batch.prepare());
      list->push_back(std::move(batch));
    }
  }

  size_t differ[2]={}, norm_differ=0, head_differ=0, past=0, runs=0;
  std::mt19937 rng(11);
  std::normal_distribution<float> normal(0.f,1.f);
  for (size_t seed=0;seed<24;++seed) {
    // Magnitudes from far below one to far above, so that rows land on both sides of the SiLU's limits; each token its own.
    std::vector<float> xs(T*K), ws(K), guard(GUARD,7.f), nguard(NORMS,7.f), norms(T*4);
    for (size_t t=0;t<T;++t)
      for (size_t i=0;i<K;++i) xs[t*K+i]=normal(rng)*std::ldexp(1.f,int((seed+t)%8)*3-9);
    for (auto& v:ws) v=0.2f+std::abs(normal(rng));
    std::vector<uint32_t> q(N*K/4);
    for (auto& v:q) v=rng();
    std::vector<uint16_t> s(N*256);
    for (auto& v:s) v=uint16_t(0x1000+rng()%0x1800);
    put(x,xs.data(),xs.size()*4); put(w,ws.data(),ws.size()*4);
    put(words,q.data(),q.size()*4); put(scales,s.data(),s.size()*2);
    put(words_new,interleave(q.data(),N*K,N,words_unit).data(),N*K);
    if (scales_unit) put(scales_new,interleave(s.data(),N*256*2,N,scales_unit).data(),N*256*2);
    else put(scales_new,s.data(),N*256*2);
    for (size_t t=0;t<T;++t) {
      put(x_one,&xs[t*K],K*4);
      test_ok(one.run());
      const auto got=get(n_one,4);
      std::copy(got.begin(),got.end(),&norms[t*4]);
    }
    put(n_long,norms.data(),norms.size()*4);
    test_ok(reference.run());
    const auto want=get(y_long,T*N);
    for (size_t m=1;m<=T;++m) {
      std::vector<float> cut=xs;
      std::fill(cut.begin()+m*K,cut.end(),std::numeric_limits<float>::quiet_NaN());
      put(x_new,cut.data(),cut.size()*4);
      for (size_t run=0;run<2;++run) {
        for (const size_t n:{N,RANK}) {
          put(y_new,guard.data(),guard.size()*4); put(n_new,nguard.data(),nguard.size()*4);
          test_ok((n==N?news:heads)[m-1].run());
          const auto got=get(y_new,GUARD), ng=get(n_new,NORMS);
          for (size_t t=0;t<m;++t)
            for (size_t i=0;i<n;++i) {
              const bool other=std::memcmp(&got[t*n+i],&want[t*N+i],4)!=0;
              if (n==RANK) head_differ+=other;
              else differ[i>=RANK]+=other;
            }
          for (size_t i=m*n;i<GUARD;++i) past+=got[i]!=7.f;
          for (size_t i=0;i<m*4;++i) norm_differ+=std::memcmp(&ng[i],&norms[i],4)!=0;
          for (size_t i=m*4;i<NORMS;++i) past+=ng[i]!=7.f;
          ++runs;
        }
      }
    }
  }
  std::printf("%zu runs on 24 inputs, m = 1..8: rank rows that differ from long's %zu, gate rows %zu, head rows %zu, "
              "norms that differ from decode's %zu, written past the end %zu\n",
              runs,differ[0],differ[1],head_differ,norm_differ,past);
  std::fflush(stdout);
  const bool wrong=differ[0] || differ[1] || head_differ || norm_differ || past;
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
  test_ok(c.copy(x_new.data<char>(),x.data<char>(),T*K*4));
  for (const uint32_t m:{1u,2u,4u,8u}) {
    std::vector<ZeBatch> batches[2];
    for (size_t i=0;i<W;++i)
      for (size_t kind=0;kind<2;++kind) {
        auto batch=test_value(ZeBatch::create(c,1));
        test_ok(verify(batch,kind==1,N,m,kind?mixed_words[i]:more_words[i],kind?mixed_scales[i]:more_scales[i]));
        test_ok(batch.prepare());
        batches[kind].push_back(std::move(batch));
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
      std::printf("m=%u %-19s median %6.1f us  (p10 %6.1f, p90 %6.1f)\n",m,kind?"hc_down_verify_xmx":"hc_down_verify",
                  times[kind][rounds/2],times[kind][rounds/10],times[kind][rounds*9/10]);
    }
  }
  return 0;
}
