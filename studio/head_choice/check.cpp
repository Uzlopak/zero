// The Q6_K head that keeps the best score itself (dense_q6k_head with `best`, then head_choice) against the head before it and `greedy`.
// Compile like studio/greedy/compare/check.cpp. HEAD_DIR holds the kernels of before/, assembled.
// check bits|time ROUNDS HEAD_DIR GREEDY_DIR NEW_DIR   HEAD_DIR: the old dense_q6k_head; GREEDY_DIR: greedy with 8 work-items a group
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==6,"usage: check bits|time ROUNDS HEAD_DIR GREEDY_DIR NEW_DIR");
  const bool timing=std::string(argv[1])=="time"; const int rounds=std::atoi(argv[2]);
  auto context=test_value(ZeContext::create()); auto& c=*context; std::mt19937 rng(17);
  const auto load=[&](const char* dir,const char* name) { return test_value(Qwen4ZeKernel::load(c,dir,name)); };
  const auto old=load(argv[3],"dense_q6k_head"),greedy=load(argv[4],"greedy"),head=load(argv[5],"dense_q6k_head"),choice=load(argv[5],"head_choice");
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  constexpr uint32_t width=2048,vocab=248320,tiles=(vocab+1023)/1024;
  auto arena=test_value(ZeArena::create(c));
  const auto raw=qwen4_test_blocks(rng,size_t(vocab)*(width/256),210,{208},2e-3f);
  std::vector<uint8_t> packed(size_t(vocab)*(width/256)*212); test_ok(qwen4_ze_pack(GgufType::Q6_K,raw,packed));
  const auto w=test_value(arena.take(packed.size())); test_ok(c.copy(w.mapped(),packed.data(),packed.size()));
  const auto take=[&](size_t bytes) { return test_value(arena.take(bytes)); };
  const auto x=take(width*4),y0=take(size_t(vocab)*4),y1=take(size_t(vocab)*4),partials=take(tiles*8),t0=take(64),t1=take(64),best=take(64);
  auto a=test_value(ZeBatch::create(c,3)),b=test_value(ZeBatch::create(c,3));
  test_ok(a.add("head",old.kernel,{vocab/8,1,1},{64,1,1},{x,w,y0,u(width),u(vocab)}));
  test_ok(a.add("scan",greedy.kernel,{tiles,1,1},{8,1,1},{y0,partials,t0,u(vocab),u(0),u(tiles)}));
  test_ok(a.add("merge",greedy.kernel,{1,1,1},{8,1,1},{y0,partials,t0,u(vocab),u(1),u(tiles)}));
  test_ok(b.add("clear",choice.kernel,{1,1,1},{8,1,1},{best,t1,u(0)}));
  test_ok(b.add("head",head.kernel,{vocab/8,1,1},{64,1,1},{x,w,y1,u(width),u(vocab),best}));
  test_ok(b.add("choice",choice.kernel,{1,1,1},{8,1,1},{best,t1,u(1)}));
  test_ok(a.prepare()); test_ok(b.prepare());
  const auto fill=[&](int kind) {
    auto v=qwen4_test_noise(rng,width,1.f);
    if (kind==1) std::ranges::fill(v,0.f);                       // every score 0: the lowest id
    if (kind==2) v[rng()%width]=std::numeric_limits<float>::quiet_NaN();
    if (kind==3) v[rng()%width]=std::numeric_limits<float>::infinity();
    if (kind==4) for (auto& f:v) f*=1e-42f;                      // denormal scores, with ties
    if (kind==5) for (auto& f:v) f=-f*1e30f;
    test_ok(c.copy(x.mapped(),v.data(),v.size()*4));
  };
  if (!timing) {
    int wrong=0;
    for (int r=0;r<rounds;++r) {
      fill(r%6); test_ok(a.run()); test_ok(b.run());
      std::vector<uint32_t> l0(vocab),l1(vocab); uint32_t g0,g1;
      test_ok(c.copy(l0.data(),y0.mapped(),l0.size()*4)); test_ok(c.copy(l1.data(),y1.mapped(),l1.size()*4));
      test_ok(c.copy(&g0,t0.mapped(),4)); test_ok(c.copy(&g1,t1.mapped(),4));
      if (r<6) std::printf("kind %d: token %d and %d\n",r%6,int(g0),int(g1));
      if (l0!=l1 || g0!=g1) { ++wrong; std::printf("WRONG round %d kind %d: logits %s, token %d, not %d\n",r,r%6,l0==l1?"same":"differ",int(g1),int(g0)); }
    }
    std::printf("%d rounds, %d wrong\n",rounds,wrong); return wrong!=0;
  }
  fill(0); std::vector<double> t[6];
  for (int r=0;r<rounds;++r) for (int k=0;k<2;++k) {
    auto& batch=(k+r)%2?b:a; const bool is=&batch==&b; test_ok(batch.run(true)); const auto times=test_value(batch.timings()); if (r<3) continue;
    const auto& s=times.dispatch_start_ms; const auto& d=times.dispatch_ms; const size_t h=is?1:0;
    t[is*3].push_back(1e3*d[h]); t[is*3+1].push_back(1e3*(s[2]+d[2]-s[h]-d[h])); t[is*3+2].push_back(1e3*(s[2]+d[2]-s[0]));
  }
  for (int k=0;k<2;++k) { const auto at=[&](int i,double q) { auto& v=t[k*3+i]; std::ranges::sort(v); return v[size_t(double(v.size()-1)*q)]; };
    std::printf("%-20s head %8.1f (p10 %.1f, p90 %.1f), after it %5.2f, all %8.1f (p10 %.1f, p90 %.1f) us\n",k?"best in the head":"head, then greedy",at(0,.5),at(0,.1),at(0,.9),at(1,.5),at(2,.5),at(2,.1),at(2,.9)); }
}
