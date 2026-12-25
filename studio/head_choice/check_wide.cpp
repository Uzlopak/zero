// The other heads that keep the best score themselves, each against the shipped kernel followed by `greedy`:
// dense_q6k_m8 (1-8 tokens), screen, screen_pair (every gate), and dense_q6k_screened behind the screen.
// check_wide bits|time ROUNDS ROWS OLD_DIR GREEDY_DIR NEW_DIR
#include "layers/dense.hpp"
#include "layers/screen.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==7,"usage: check_wide bits|time ROUNDS ROWS OLD_DIR GREEDY_DIR NEW_DIR");
  const bool timing=std::string(argv[1])=="time"; const int rounds=std::atoi(argv[2]); const uint32_t n=uint32_t(std::atoi(argv[3]));
  auto context=test_value(ZeContext::create()); auto& c=*context; std::mt19937 rng(23);
  const auto load=[&](const char* dir,const char* name) { return test_value(Qwen4ZeKernel::load(c,dir,name)); };
  const auto greedy=load(argv[5],"greedy"),choice=load(argv[6],"head_choice");
  const char* names[]{"dense_q6k_m8","screen","screen_pair","dense_q6k_screened"};
  std::vector<Qwen4ZeKernel> old,now;
  for (const char* name:names) { old.push_back(load(argv[4],name)); now.push_back(load(argv[6],name)); }
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  constexpr uint32_t width=2048,blocks=width/32; const uint32_t tiles=(n+1023)/1024;
  auto arena=test_value(ZeArena::create(c));
  std::deque<ZeBuffer> kept;
  const auto take=[&](size_t bytes)->ZeBuffer& { return kept.emplace_back(test_value(arena.take((bytes+127)/64*64))); };
  const auto put=[&](const auto& v)->ZeBuffer& { auto& b=take(v.size()*sizeof(v[0])); test_ok(c.copy(b.mapped(),v.data(),v.size()*sizeof(v[0]))); return b; };
  const auto raw=qwen4_test_blocks(rng,size_t(n)*(width/256),210,{208},2e-5f);
  std::vector<uint8_t> packed(size_t(n)*(width/256)*212); test_ok(qwen4_ze_pack(GgufType::Q6_K,raw,packed));
  auto table=test_value(qwen4_screen_pack(raw,n,width)); table.steps.resize((table.steps.size()+1)/2*2);
  auto &w=put(packed),&codes=put(table.codes),&steps=put(table.steps);
  auto& x=take(size_t(8)*width*4);
  const auto pack=load(argv[4],"screen_pack");
  auto &xa=take((blocks+width/4)*4),&xb=take((blocks+width/4)*4);
  auto prepare=test_value(ZeBatch::create(c,2));
  test_ok(prepare.add("a",pack.kernel,{(blocks+127)/128,1,1},{128,1,1},{x,xa,u(blocks)}));
  test_ok(prepare.add("b",pack.kernel,{(blocks+127)/128,1,1},{128,1,1},{ZeArg(x,width*4),xb,u(blocks)})); test_ok(prepare.prepare());
  auto &ga=put(std::vector<uint32_t>(16,0)),&gb=put(std::vector<uint32_t>(16,0));
  struct Side { ZeBuffer *y,*z,*partials,*token,*best; std::vector<ZeBatch> runs; };
  Side side[2];
  for (auto& s:side) s={&take(size_t(8)*n*4),&take(size_t(n)*4),&take(size_t(8)*tiles*8),&take(8*64),&take(8*64),{}};
  const auto scan=[&](ZeBatch& b,const ZeArg& y,const ZeArg& t,uint32_t m) {
    for (uint32_t pass=0;pass<2;++pass) test_ok(b.add("greedy",greedy.kernel,{pass?1:tiles,m,1},{8,1,1},{y,*side[0].partials,t,u(n),u(pass),u(tiles)}));
  };
  const auto pick=[&](ZeBatch& b,const ZeArg& best,const ZeArg& t,uint32_t mode,uint32_t m,bool wait=true) { test_ok(b.add("choice",choice.kernel,{1,m,1},{8,1,1},{best,t,u(mode)},wait)); };
  const std::array<uint32_t,3> g{128,1,1},g16{(n+15)/16,1,1},g128{(n+127)/128,1,1};
  std::vector<std::string> what;
  for (uint32_t m=1;m<=8;++m) { what.push_back("dense_q6k_m8, "+std::to_string(m)+" tokens");
    for (int i=0;i<2;++i) { auto& s=side[i]; auto b=test_value(ZeBatch::create(c,8));
      if (i) { pick(b,*s.best,*s.token,0,m); test_ok(b.add("head",now[0].kernel,g16,g,{x,w,*s.y,u(width),u(n),u(m),*s.best})); pick(b,*s.best,*s.token,1,m); }
      else { test_ok(b.add("head",old[0].kernel,g16,g,{x,w,*s.y,u(width),u(n),u(m)})); scan(b,*s.y,*s.token,m); }
      test_ok(b.prepare()); s.runs.push_back(std::move(b)); } }
  // Tokens lie 64 bytes apart: the screen's own choice in slot 0, the draft in slot 1, the second chain's in slot 2.
  what.push_back("screen and rescore");
  for (int i=0;i<2;++i) { auto& s=side[i]; auto b=test_value(ZeBatch::create(c,8));
    const ZeArg t0(*s.token,0),t1(*s.token,64),b0(*s.best,0),b1(*s.best,8);
    if (i) { pick(b,*s.best,*s.token,0,2); test_ok(b.add("screen",now[1].kernel,g128,g,{xa,codes,steps,*s.y,u(width),u(n),b0})); pick(b,b0,t0,1,1); }
    else { test_ok(b.add("screen",old[1].kernel,g128,g,{xa,codes,steps,*s.y,u(width),u(n)})); scan(b,*s.y,t0,1); }
    if (i) { test_ok(b.add("rescore",now[3].kernel,g16,g,{x,w,*s.z,*s.y,t0,u(width),u(n),ZeArg::f32(5.f),b1})); pick(b,b1,t1,1,1); }
    else { test_ok(b.add("rescore",old[3].kernel,g16,g,{x,w,*s.z,*s.y,t0,u(width),u(n),ZeArg::f32(5.f)})); scan(b,*s.z,t1,1); }
    test_ok(b.prepare()); s.runs.push_back(std::move(b)); }
  for (uint32_t gated:{0u,1u}) { what.push_back(gated?"screen_pair, gated":"screen_pair");
    for (int i=0;i<2;++i) { auto& s=side[i]; auto b=test_value(ZeBatch::create(c,8));
      const ZeArg t0(*s.token,0),t2(*s.token,128),b0(*s.best,0),b1(*s.best,8);
      if (i) { pick(b,*s.best,*s.token,0,2); test_ok(b.add("pair",now[2].kernel,g128,g,{xa,codes,steps,*s.y,u(width),u(n),xb,*s.z,ga,gb,u(gated),b0,b1})); pick(b,b0,t0,1,1,false); pick(b,b1,t2,1,1); }
      else { test_ok(b.add("pair",old[2].kernel,g128,g,{xa,codes,steps,*s.y,u(width),u(n),xb,*s.z,ga,gb,u(gated)})); scan(b,*s.y,t0,1); scan(b,*s.z,t2,1); }
      test_ok(b.prepare()); s.runs.push_back(std::move(b)); } }
  const auto fill=[&](int kind) {
    auto v=qwen4_test_noise(rng,size_t(8)*width,1.f);
    const uint32_t t=rng()%8; float* row=v.data()+t*width;
    if (kind==1) std::ranges::fill(v,0.f);
    if (kind==2) row[rng()%width]=std::numeric_limits<float>::quiet_NaN();
    if (kind==3) row[rng()%width]=std::numeric_limits<float>::infinity();
    if (kind==4) for (auto& f:v) f*=1e-38f;
    if (kind==5) for (auto& f:v) f=-f*1e20f;
    test_ok(c.copy(x.mapped(),v.data(),v.size()*4)); test_ok(prepare.run());
  };
  if (!timing) {
    int wrong=0; size_t compared=0;
    for (int r=0;r<rounds;++r) {
      fill(r%6);
      for (size_t k=0;k<what.size();++k) for (uint32_t mask:{3u,1u,2u}) {
        if (k+1!=what.size() && mask!=3) continue;
        const std::vector<uint32_t> a(1,mask&1),z(1,mask&2); test_ok(c.copy(ga.mapped(),a.data(),4)); test_ok(c.copy(gb.mapped(),z.data(),4));
        std::vector<uint32_t> y[2],s[2],t[2];
        for (int i=0;i<2;++i) {
          const std::vector<uint32_t> blank(size_t(8)*n,0x80000000u),blank_t(128,7);
          test_ok(c.copy(side[i].y->mapped(),blank.data(),blank.size()*4)); test_ok(c.copy(side[i].z->mapped(),blank.data(),size_t(n)*4)); test_ok(c.copy(side[i].token->mapped(),blank_t.data(),512));
          test_ok(side[i].runs[k].run()); y[i].resize(size_t(8)*n); s[i].resize(n); t[i].resize(128);
          test_ok(c.copy(y[i].data(),side[i].y->mapped(),y[i].size()*4)); test_ok(c.copy(s[i].data(),side[i].z->mapped(),s[i].size()*4)); test_ok(c.copy(t[i].data(),side[i].token->mapped(),512));
        }
        // A closed gate writes no scores and posts nothing; its choice is read by nobody.
        if (k+1==what.size()) for (int i=0;i<2;++i) { if (!(mask&1)) t[i][0]=0; if (!(mask&2)) t[i][32]=0; }
        ++compared;
        if (y[0]!=y[1]||s[0]!=s[1]||t[0]!=t[1]) { ++wrong; std::printf("WRONG round %d kind %d %s mask %u: scores %s/%s, tokens",r,r%6,what[k].c_str(),mask,y[0]==y[1]?"same":"differ",s[0]==s[1]?"same":"differ");
          for (int q=0;q<8;++q) std::printf(" %d/%d",int(t[0][size_t(q)*16]),int(t[1][size_t(q)*16])); std::printf("\n"); }
        else if (r<2) std::printf("kind %d %-26s mask %u: %d %d %d\n",r%6,what[k].c_str(),mask,int(t[1][0]),int(t[1][16]),int(t[1][32]));
      }
    }
    std::printf("%zu comparisons over %u rows, %d wrong\n",compared,n,wrong); return wrong!=0;
  }
  fill(0); const std::vector<uint32_t> on(1,1); test_ok(c.copy(ga.mapped(),on.data(),4)); test_ok(c.copy(gb.mapped(),on.data(),4));
  for (size_t k=0;k<what.size();++k) { std::vector<double> t[2];
    for (int r=0;r<rounds;++r) for (int j=0;j<2;++j) { const int i=(j+r)%2; auto& b=side[i].runs[k]; test_ok(b.run(true)); const auto q=test_value(b.timings());
      if (r>=3) t[i].push_back(1e3*(q.dispatch_start_ms.back()+q.dispatch_ms.back()-q.dispatch_start_ms[0])); }
    for (auto& v:t) std::ranges::sort(v);
    std::printf("%-26s old %8.1f (p10 %.1f)  new %8.1f (p10 %.1f) us  saved %6.1f\n",what[k].c_str(),t[0][t[0].size()/2],t[0][t[0].size()/10],t[1][t[1].size()/2],t[1][t[1].size()/10],t[0][t[0].size()/2]-t[1][t[1].size()/2]); }
}
