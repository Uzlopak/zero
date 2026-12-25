// Bits and time of `greedy` variants that take another launch size than the kernel before. Not part of the build: compile like
// .claude/skills/tune-kernel/repeat.cpp, with the flags and link line of qwen4_ze_head_test, in place of its own object.
// check bits ROUNDS KERNEL_DIR ARM...        every arm against the first one: partials, choices and the guards around them
// check time ROUNDS KERNEL_DIR ARM...        GPU us at 248,320 logits right after the projection that writes them (KERNEL_DIR)
// ARM is DIR:SCAN:MERGE, the work-items a group of the two passes.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <bit>
#include <cstdio>
#include <cstdlib>
#include <optional>
using namespace zero;
namespace {
constexpr float inf=std::numeric_limits<float>::infinity();
struct Arm { std::string dir; uint32_t scan,merge; Qwen4ZeKernel kernel; };
ZeArg u(uint32_t v) { return ZeArg::u32(v); }
void passes(ZeBatch& b,const Arm& a,ZeArg logits,ZeArg partials,ZeArg result,uint32_t vocab,uint32_t rows) {
  const uint32_t tiles=(vocab+1023)/1024;
  test_ok(b.add("scan",a.kernel.kernel,{tiles,rows,1},{a.scan,1,1},{logits,partials,result,u(vocab),u(0),u(tiles)}));
  test_ok(b.add("merge",a.kernel.kernel,{1,rows,1},{a.merge,1,1},{logits,partials,result,u(vocab),u(1),u(tiles)}));
}
std::vector<uint32_t> fill(std::mt19937& rng,int kind,uint32_t rows,uint32_t vocab) {
  std::vector<uint32_t> x(size_t(rows)*vocab);
  const auto bits=[](float f) { return std::bit_cast<uint32_t>(f); };
  for (uint32_t r=0;r<rows;++r) {
    const auto row=std::span(x).subspan(size_t(r)*vocab,vocab);
    const auto any=[&]()->uint32_t& { return row[rng()%vocab]; };
    switch ((kind+int(r))%12) {
      case 0: for (auto& v:row) v=bits(float(int(rng()%2001)-1000)*.012f); break;                  // logits, with ties
      case 1: for (auto& v:row) v=bits(-1.f-float(rng()%50)); break;                               // all negative
      case 2: for (auto& v:row) v=rng()%2?0x80000000u:0u; break;                                    // both zeros
      case 3: for (auto& v:row) v=(rng()&0x807fffffu); break;                                       // denormals
      case 4: for (auto& v:row) v=bits(-inf); break;                                                // nothing to choose
      case 5: for (auto& v:row) v=bits(-inf); any()=bits(-3.f); any()=bits(-3.f); break;
      case 6: for (auto& v:row) { v=uint32_t(rng()); if ((v&0x7f800000u)==0x7f800000u) v&=0xbfffffffu; } break;  // any finite bits
      case 7: for (auto& v:row) v=bits(float(rng()%7)); any()=0x7fc00000u; break;                   // one NaN
      case 8: for (auto& v:row) v=bits(float(rng()%7)); any()=0xff800001u; break;                   // one negative NaN
      case 9: for (auto& v:row) v=bits(float(rng()%7)); any()=bits(inf); break;
      case 10: for (auto& v:row) v=bits(-std::numeric_limits<float>::max()); any()=0xff7ffffeu; break;
      default: for (auto& v:row) v=bits(float(rng()%7)); row.front()=row.back()=bits(9.f); break;
    }
  }
  return x;
}
}
int main(int argc,char** argv) {
  test_require(argc>=5,"usage: check bits|time ROUNDS KERNEL_DIR ARM...");
  const bool timing=std::string(argv[1])=="time"; const int rounds=std::atoi(argv[2]);
  auto context=test_value(ZeContext::create()); auto& c=*context;
  std::vector<Arm> arms;
  for (int i=4;i<argc;++i) {
    const std::string s=argv[i]; const auto b=s.rfind(':'), a=s.rfind(':',b-1);
    const std::string dir=s.substr(0,a);
    arms.push_back({dir,uint32_t(std::atoi(s.c_str()+a+1)),uint32_t(std::atoi(s.c_str()+b+1)),test_value(Qwen4ZeKernel::load(c,dir,"greedy"))});
  }
  std::mt19937 rng(17);
  auto arena=test_value(ZeArena::create(c));
  if (!timing) {
    constexpr uint32_t guard=0x5ac0de00u,pad=32; size_t cases=0,wrong=0;
    for (int round=0;round<rounds;++round)
    for (const uint32_t vocab:{1u,7u,8u,37u,63u,64u,65u,1000u,1024u,1025u,1087u,4097u,65017u,65536u,66000u,131072u,248320u})
    for (const uint32_t rows:{1u,2u,3u,8u}) {
      const uint32_t tiles=(vocab+1023)/1024; const int kind=int(rng()%12);
      const auto x=fill(rng,kind,rows,vocab);
      // Poison on both sides of the logits: a kernel that reads past them answers -1.
      std::vector<uint32_t> padded(x.size()+2*pad,0x7fc00000u); std::ranges::copy(x,padded.begin()+pad);
      const size_t np=size_t(rows)*tiles*2+2*pad,nr=size_t(rows)*16+2*pad;
      arena.rewind_scratch();
      const auto logits=test_value(arena.take(padded.size()*4)),partials=test_value(arena.take(np*4)),result=test_value(arena.take(nr*4));
      test_ok(c.copy(logits.mapped(),padded.data(),padded.size()*4));
      std::vector<uint32_t> first;
      for (size_t a=0;a<arms.size();++a) {
        const std::vector<uint32_t> g(std::max(np,nr),guard);
        test_ok(c.copy(partials.mapped(),g.data(),np*4)); test_ok(c.copy(result.mapped(),g.data(),nr*4));
        auto b=test_value(ZeBatch::create(c,2));
        passes(b,arms[a],ZeArg(logits,pad*4),ZeArg(partials,pad*4),ZeArg(result,pad*4),vocab,rows);
        test_ok(b.prepare()); test_ok(b.run());
        std::vector<uint32_t> got(np+nr);
        test_ok(c.copy(got.data(),partials.mapped(),np*4)); test_ok(c.copy(got.data()+np,result.mapped(),nr*4));
        if (!a) { first=got; continue; }
        ++cases;
        if (got==first) continue;
        size_t n=0,at=0; for (size_t i=got.size();i--;) if (got[i]!=first[i]) { ++n; at=i; }
        if (++wrong<20) std::printf("WRONG %s vocab %u rows %u kind %d: %zu words, first %s[%zd] %08x, not %08x\n",arms[a].dir.c_str(),vocab,rows,kind,n,
                                   at<np?"partials":"result",ptrdiff_t(at<np?at:at-np)-ptrdiff_t(pad),got[at],first[at]);
      }
    }
    std::printf("%zu comparisons, %zu wrong\n",cases,wrong);
    return wrong!=0;
  }
  constexpr uint32_t width=2048,vocab=248320,tiles=(vocab+1023)/1024;
  auto head=test_value(Qwen4ZeKernel::load(c,argv[3],"dense_q6k_head")),many=test_value(Qwen4ZeKernel::load(c,argv[3],"dense_q6k_m8"));
  const auto raw=qwen4_test_blocks(rng,size_t(vocab)*(width/256),210,{208},2e-3f);
  std::vector<uint8_t> packed(size_t(vocab)*(width/256)*212); test_ok(qwen4_ze_pack(GgufType::Q6_K,raw,packed));
  const auto w=test_value(arena.take(packed.size())); test_ok(c.copy(w.mapped(),packed.data(),packed.size()));
  for (const uint32_t rows:{1u,2u,4u,8u}) {
    const auto noise=qwen4_test_noise(rng,size_t(rows)*width,1.f);
    const auto x=test_value(arena.take(noise.size()*4)),logits=test_value(arena.take(size_t(rows)*vocab*4)),
        partials=test_value(arena.take(size_t(rows)*tiles*8)),result=test_value(arena.take(size_t(rows)*64));
    test_ok(c.copy(x.mapped(),noise.data(),noise.size()*4));
    std::vector<ZeBatch> batches; std::vector<std::vector<double>> scan(arms.size()),merge(arms.size()),both(arms.size());
    for (const auto& a:arms) {
      auto b=test_value(ZeBatch::create(c,3));
      if (rows==1) test_ok(b.add("head",head.kernel,{vocab/8,1,1},{64,1,1},{x,w,logits,u(width),u(vocab)}));
      else test_ok(b.add("head",many.kernel,{(vocab+15)/16,1,1},{128,1,1},{x,w,logits,u(width),u(vocab),u(rows)}));
      passes(b,a,logits,partials,result,vocab,rows); test_ok(b.prepare()); batches.push_back(std::move(b));
    }
    for (int r=0;r<rounds;++r)
      for (size_t k=0;k<arms.size();++k) {
        const size_t a=(k+size_t(r))%arms.size();
        test_ok(batches[a].run(true)); const auto t=test_value(batches[a].timings());
        if (r<3) continue;
        const auto end=[&](size_t i) { return t.dispatch_start_ms[i]+t.dispatch_ms[i]; };
        scan[a].push_back(1e3*t.dispatch_ms[1]); merge[a].push_back(1e3*t.dispatch_ms[2]); both[a].push_back(1e3*(end(2)-end(0)));
      }
    for (size_t a=0;a<arms.size();++a) {
      const auto at=[](std::vector<double>& v,double q) { std::ranges::sort(v); return v[size_t(double(v.size()-1)*q)]; };
      std::printf("rows %u %-40s scan %6.2f  merge %5.2f  after the head %6.2f (p10 %.2f, p90 %.2f) us\n",rows,arms[a].dir.c_str(),at(scan[a],.5),
                  at(merge[a],.5),at(both[a],.5),at(both[a],.1),at(both[a],.9));
    }
  }
}
