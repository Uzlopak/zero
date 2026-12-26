// hc_down_decode_xmx against the shipped kernels on random inputs: `check KERNELS_DIR NEW.bin [ROUNDS] [interleaved]`.
// With `interleaved` the new kernel alone gets its weights and scales in interleave()'s order.
// - Rows: the bits of hc_down_prefill_long's first token of eight, given hc_down_decode's norms. Eight, because a group whose
//   token count is no multiple of 8 keeps one sum instead of long's partial sums.
// - Norms: the bits of hc_down_decode's.
// - Time against hc_down_decode, eight weight matrices taking turns, as each layer has its own (ROUNDS = 0: no timing).
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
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
  test_require(argc>=3 && argc<=5,"check KERNELS_DIR NEW.bin [ROUNDS] [interleaved]");
  constexpr size_t H=2048, K=4*H, N=260, RANK=256, T=8, W=8, GUARD=N+32;
  const size_t rounds=argc>=4?std::stoul(argv[3]):160;
  const bool mixed=argc==5 && std::string(argv[4])=="interleaved";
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
  const auto fresh=load(argv[2],"hc_down_decode_xmx");
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  auto get=[&](const ZeBuffer& b,size_t floats) {
    std::vector<float> out(floats);
    test_ok(c.copy(out.data(),b.data<char>(),floats*4));
    return out;
  };
  auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto x=device(T*K*4), w=device(K*4), words=device(N*K), scales=device(N*256*2);
  const auto y_decode=device(N*4), y_long=device(T*N*4), y_new=device(GUARD*4), n_decode=device(T*4*4), n_new=device(32*4);
  const auto words_new=device(N*K), scales_new=device(N*256*2);
  // The one-token kernels share their arguments.
  auto one_token=[&](ZeBatch& to,bool mine,const ZeBuffer& q_in,const ZeBuffer& s_in,const ZeBuffer& y,const ZeBuffer& norms) {
    if (mine)
      return to.add("new",fresh.second,{33,1,1},{64,1,1},
          {x,w,q_in,s_in,y,norms,u(H),u(N),u(RANK),ZeArg::f32(0.25f),ZeArg::f32(1e-6f)});
    return to.add("decode",decode.second,{130,1,1},{128,1,1},
        {x,w,q_in,s_in,y,norms,u(H),u(N),u(RANK),ZeArg::f32(0.25f),ZeArg::f32(1e-6f)});
  };
  auto batch=test_value(ZeBatch::create(c,3));
  test_ok(one_token(batch,false,words,scales,y_decode,n_decode));
  test_ok(batch.add("long",wide.second,{1,1,1},{256,1,1},{x,n_decode,words,scales,y_long,u(T),y_long,u(0),w}));
  test_ok(one_token(batch,true,mixed?words_new:words,mixed?scales_new:scales,y_new,n_new));
  test_ok(batch.prepare());

  size_t differ[2]={}, norm_differ=0, past=0, against_decode=0, inputs=0;
  std::mt19937 rng(11);
  std::normal_distribution<float> normal(0.f,1.f);
  for (size_t seed=0;seed<24;++seed) {
    // Magnitudes from far below one to far above, so that rows land on both sides of the SiLU's limits.
    const float scale_x=std::ldexp(1.f,int(seed%8)*3-9);
    std::vector<float> xs(T*K), ws(K), nl(T*4,0.5f), guard(GUARD,7.f), nguard(32,7.f);
    for (auto& v:xs) v=normal(rng)*scale_x;
    for (auto& v:ws) v=0.2f+std::abs(normal(rng));
    std::vector<uint32_t> q(N*K/4);
    for (auto& v:q) v=rng();
    std::vector<uint16_t> s(N*256);
    for (auto& v:s) v=uint16_t(0x1000+rng()%0x1800);
    put(x,xs.data(),xs.size()*4); put(w,ws.data(),ws.size()*4);
    put(words,q.data(),q.size()*4); put(scales,s.data(),s.size()*2);
    put(words_new,interleave(q.data(),N*K,N,32).data(),N*K); put(scales_new,interleave(s.data(),N*256*2,N,2).data(),N*256*2);
    put(n_decode,nl.data(),nl.size()*4); put(n_new,nguard.data(),nguard.size()*4);
    put(y_new,guard.data(),guard.size()*4);
    for (size_t run=0;run<4;++run) {
      test_ok(batch.run());
      const auto got=get(y_new,GUARD), want=get(y_long,N), other=get(y_decode,N);
      const auto ng=get(n_new,32), nw=get(n_decode,4);
      for (size_t i=0;i<N;++i) {
        differ[i>=RANK]+=std::memcmp(&got[i],&want[i],4)!=0;
        against_decode+=std::memcmp(&got[i],&other[i],4)!=0;
      }
      for (size_t i=N;i<GUARD;++i) past+=got[i]!=7.f;
      for (size_t i=0;i<4;++i) norm_differ+=std::memcmp(&ng[i],&nw[i],4)!=0;
      for (size_t i=4;i<32;++i) past+=ng[i]!=7.f;
      ++inputs;
    }
  }
  std::printf("%zu runs on 24 inputs: rank rows that differ from long's %zu, gate rows %zu, norms that differ from decode's %zu, "
              "written past the end %zu (rows that differ from decode's: %zu)\n",
              inputs,differ[0],differ[1],norm_differ,past,against_decode);
  std::fflush(stdout);
  if (!rounds) return differ[0] || differ[1] || norm_differ || past;

  std::vector<ZeBuffer> more_words, more_scales;
  for (size_t i=0;i<W;++i) {
    more_words.push_back(device(N*K)); more_scales.push_back(device(N*256*2));
    test_ok(c.copy(more_words.back().data<char>(),words.data<char>(),N*K));
    test_ok(c.copy(more_scales.back().data<char>(),scales.data<char>(),N*256*2));
  }
  std::vector<ZeBuffer> mixed_words, mixed_scales;
  for (size_t i=0;mixed && i<W;++i) {
    mixed_words.push_back(device(N*K)); mixed_scales.push_back(device(N*256*2));
    test_ok(c.copy(mixed_words.back().data<char>(),words_new.data<char>(),N*K));
    test_ok(c.copy(mixed_scales.back().data<char>(),scales_new.data<char>(),N*256*2));
  }
  std::vector<ZeBatch> batches[2];
  for (size_t i=0;i<W;++i)
    for (size_t kind=0;kind<2;++kind) {
      auto one=test_value(ZeBatch::create(c,1));
      const bool turned=mixed && kind==1;
      test_ok(one_token(one,kind==1,turned?mixed_words[i]:more_words[i],turned?mixed_scales[i]:more_scales[i],y_new,n_new));
      test_ok(one.prepare());
      batches[kind].push_back(std::move(one));
    }
  std::vector<double> times[2];
  for (size_t round=0;round<rounds;++round)
    for (size_t kind=0;kind<2;++kind) {
      auto& one=batches[kind][round%W];
      test_ok(one.run(true));
      times[kind].push_back(test_value(one.timings()).dispatch_ms.back()*1e3);
    }
  for (size_t kind=0;kind<2;++kind) {
    std::ranges::sort(times[kind]);
    std::printf("%-20s median %6.1f us  (p10 %6.1f, p90 %6.1f)\n",kind?"hc_down_decode_xmx":"hc_down_decode",
                times[kind][rounds/2],times[kind][rounds/10],times[kind][rounds*9/10]);
  }
  return differ[0] || differ[1] || norm_differ || past;
}
