// `dit_norm_out` against the two steps it replaces, bit by bit: the shipped dit_rows adds tanh(gate) x to the stream (mode 4)
// and then normalizes the stream into x (mode 0). Also that the stream is left alone and nothing is written past x. With
// `time`, both ways timed in turn, also with the new dit_rows (mode 11, then mode 0). Not part of the build.
// Usage: check SHIPPED_DIR NEW_ROWS_DIR FUSED_DIR [time]  (README.md)
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <random>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==4 || argc==5,"usage: check SHIPPED_DIR NEW_ROWS_DIR FUSED_DIR [time]");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto old=test_value(Qwen4ZeKernel::load(c,argv[1],"dit_rows")), rows=test_value(Qwen4ZeKernel::load(c,argv[2],"dit_rows"));
  const auto fused=test_value(Qwen4ZeKernel::load(c,argv[3],"dit_norm_out"));
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  std::mt19937 rng(11);
  const auto upload=[&](const std::vector<uint32_t>& v) {
    auto b=test_value(ZeBuffer::create(c,v.size()*4,ZeMemory::device));
    test_ok(c.copy(b.data<char>(),v.data(),v.size()*4));
    return b;
  };
  const auto read=[&](const ZeBuffer& b) {
    std::vector<uint32_t> v(b.size()/4);
    test_ok(c.copy(v.data(),b.data<char>(),b.size()));
    return v;
  };
  // Random floats in [-scale,scale], or any 32 bits (NaN, infinity, denormals) where scale is 0.
  const auto fill=[&](size_t n,float scale) {
    std::vector<uint32_t> v(n);
    std::uniform_real_distribution<float> value(-scale,scale);
    for (auto& w:v) w=scale?std::bit_cast<uint32_t>(value(rng)):uint32_t(rng());
    return v;
  };
  const auto add_rows=[&](ZeBatch& batch,const Qwen4ZeKernel& k,const ZeBuffer& x,const ZeBuffer& p,ZeBuffer& y,uint32_t m,
                          uint32_t w,uint32_t mode,uint32_t offset) {
    test_ok(batch.add("dit_rows",k.kernel,{m,1,1},{8,1,1},{x,p,y,u(m),u(w),u(mode),u(offset)}));
  };
  // The scale: w floats from offset 0, as the engine's final_scale holds them.
  const auto add_fused=[&](ZeBatch& batch,const ZeBuffer& h,ZeBuffer& a,const ZeBuffer& factors,const ZeBuffer& s,uint32_t m,
                           uint32_t w) {
    test_ok(batch.add("dit_norm_out",fused.kernel,{m,1,1},{8,1,1},{h,a,factors,s,u(m),u(w),u(7*w),u(0)}));
  };
  const auto run=[&](ZeBatch& batch) { test_ok(batch.prepare()); test_ok(batch.run(false)); };
  // factors row 7 = tanh of modulation row 3, as the engine's time step writes it.
  const auto time_step=[&](const ZeBuffer& mod,uint32_t w) {
    std::vector<uint32_t> first(8*w), second(8*w);
    for (uint32_t i=0;i<w;++i) first[5*w+i]=second[7*w+i]=std::bit_cast<uint32_t>(1.f);
    const auto a=upload(first), b=upload(second);
    auto factors=upload(std::vector<uint32_t>(8*w));
    auto batch=test_value(ZeBatch::create(c,2));
    add_rows(batch,old,a,mod,factors,8,w,4,w);
    add_rows(batch,old,b,mod,factors,8,w,4,3*w);
    run(batch);
    return factors;
  };

  if (argc==5) {
    constexpr uint32_t w=4096, rounds=21;
    for (const uint32_t m:{256u,1024u,4096u,6400u}) {
      const auto mod=upload(fill(4*w,1.f)), s=upload(fill(w,1.f));
      const auto factors=time_step(mod,w);
      const auto x=fill(size_t(m)*w,1.f);
      auto h=upload(x), a=upload(x);
      auto shipped=test_value(ZeBatch::create(c,2)), split=test_value(ZeBatch::create(c,2)), one=test_value(ZeBatch::create(c,1));
      add_rows(shipped,old,a,mod,h,m,w,4,3*w);
      add_rows(shipped,old,h,s,a,m,w,0,0);
      add_rows(split,rows,a,factors,h,m,w,11,7*w);
      add_rows(split,rows,h,s,a,m,w,0,0);
      add_fused(one,h,a,factors,s,m,w);
      std::vector<double> ms[3];
      ZeBatch* batches[3]={&shipped,&split,&one};
      for (auto* b:batches) test_ok(b->prepare());
      for (uint32_t r=0;r<rounds;++r)
        for (int i=0;i<3;++i) {
          test_ok(batches[i]->run(true));
          ms[i].push_back(test_value(batches[i]->timings()).total_ms);
        }
      for (auto& v:ms) std::ranges::sort(v);
      const auto show=[&](int i) {
        std::printf(" %.3f (%.3f-%.3f)",ms[i][rounds/2],ms[i][rounds/10],ms[i][rounds-1-rounds/10]);
      };
      std::printf("m %4u: shipped two steps",m); show(0);
      std::printf(", new two steps"); show(1);
      std::printf(", fused"); show(2);
      std::printf(" ms; fused %.2fx shipped, %.2fx new\n",ms[0][rounds/2]/ms[2][rounds/2],ms[1][rounds/2]/ms[2][rounds/2]);
    }
    return 0;
  }

  size_t total=0, wrong=0, numbers=0;
  const auto compare=[&](const char* what,const std::vector<uint32_t>& a,const std::vector<uint32_t>& b) {
    size_t n=0;
    const auto nan=[](uint32_t v) { return (v&0x7fffffffu)>0x7f800000u; };
    for (size_t i=0;i<a.size();++i) {
      if (a[i]==b[i]) continue;
      ++n;
      if (!nan(a[i]) || !nan(b[i])) {
        if (numbers++<8) std::printf("  %s: element %zu, %08x and %08x\n",what,i,a[i],b[i]);
      }
    }
    total+=a.size(); wrong+=n;
    if (n) std::printf("  %s: %zu of %zu differ\n",what,n,a.size());
  };
  constexpr uint32_t pad=1024;
  int round=0;
  for (const float scale:{4.f,0.01f,30.f,1e-3f,1e18f,1e-18f,0.f,0.f}) {
    for (const uint32_t w:{128u,384u,4096u}) {
      // A NaN gate of the attention would reach row 7 as NaN * 0 (README.md).
      auto modulation=fill(4*w,scale);
      for (uint32_t i=w;i<2*w;++i) if ((modulation[i]&0x7fffffffu)>0x7f800000u) modulation[i]&=0xbfffffffu;
      const auto mod=upload(modulation), s=upload(fill(w,scale));
      const auto factors=time_step(mod,w);
      for (const uint32_t m:{1u,2u,3u,17u,256u}) {
        const size_t n=size_t(m)*w;
        auto stream=fill(n+pad,scale), x=fill(n+pad,scale);
        auto h=upload(stream), a=upload(x), h_fused=upload(stream), a_fused=upload(x);
        auto two=test_value(ZeBatch::create(c,2)), one=test_value(ZeBatch::create(c,1));
        add_rows(two,old,a,mod,h,m,w,4,3*w);
        add_rows(two,old,h,s,a,m,w,0,0);
        add_fused(one,h_fused,a_fused,factors,s,m,w);
        run(two);
        run(one);
        compare("result",read(a),read(a_fused));
        compare("stream left alone",stream,read(h_fused));
      }
    }
    std::printf("round %d, inputs %s %g: %zu differences so far in %zu floats\n",round,scale?"within":"any bits",scale,wrong,total);
    ++round;
  }
  std::printf("%zu differences, %zu of them in numbers rather than between NaNs\n",wrong,numbers);
  return wrong?1:0;
}
