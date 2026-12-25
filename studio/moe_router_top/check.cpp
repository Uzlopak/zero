// check OLD NEW ROUNDS: moe_router_decode + moe_top (from OLD, a build/ze folder) against moe_router_top (from NEW),
// bit for bit over logits, gate sums and routes, then both timed with one layer of weights per dispatch pair.
// Cases: random weights; equal rows (ties); NaN and infinite rows; three finite rows only; no number at all.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <random>
#include <stdfloat>
#include <string>
using namespace zero;
namespace {
constexpr uint32_t kRows=256, kWidth=2048;
ZeBuffer device(ZeContext& c,size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); }
void upload(ZeContext& c,ZeBuffer& b,const void* data,size_t bytes,size_t at=0) { test_ok(c.copy(b.data<char>()+at,data,bytes)); }
std::vector<uint32_t> read(ZeContext& c,ZeBuffer& b) {
  auto stage=test_value(ZeBuffer::create(c,b.size())); test_ok(c.copy(stage.mapped(),b.data<char>(),b.size()));
  std::vector<uint32_t> v(b.size()/4); std::memcpy(v.data(),stage.data<char>(),v.size()*4); return v;
}
uint16_t bf16(float f) { return std::bit_cast<uint16_t>(std::bfloat16_t(f)); }
}
int main(int argc,char** argv) {
  test_require(argc==4,"check OLD NEW ROUNDS");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const std::string old_dir=argv[1], new_dir=argv[2]; const int rounds=atoi(argv[3]);
  auto router_kernel=test_value(Qwen4ZeKernel::load(c,old_dir,"moe_router_decode"));
  auto top_kernel=test_value(Qwen4ZeKernel::load(c,old_dir,"moe_top"));
  auto fused_kernel=test_value(Qwen4ZeKernel::load(c,new_dir,"moe_router_top"));
  std::mt19937 rng(7);
  const auto unit=[&]{ return float(int(rng()%2001)-1000)/1000.f; };
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  const char* names[]={"random","ties","nan-inf","three-finite","none"};
  bool all_same=true;
  for (const uint32_t tokens:{1u,3u}) for (const uint32_t used:{8u,1u,16u}) for (int kind=0;kind<5;++kind) {
    if ((tokens>1 || used!=8) && kind>1) continue;
    auto x=device(c,size_t(tokens)*kWidth*4), router=device(c,size_t(kRows)*kWidth*2), gate=device(c,kWidth*2);
    auto logits=device(c,size_t(tokens)*kRows*4+256), sum=device(c,size_t(tokens)*64+256), routes=device(c,size_t(tokens)*used*8+256);
    auto counter=device(c,256); test_ok(c.fill_zero(counter.data<char>(),counter.size()));
    std::vector<float> xs(size_t(tokens)*kWidth); for (auto& v:xs) v=unit();
    std::vector<uint16_t> w(size_t(kRows)*kWidth), g(kWidth);
    for (auto& v:w) v=bf16(unit()/8); for (auto& v:g) v=bf16(unit()/8);
    const auto copy_row=[&](uint32_t to,uint32_t from) { std::memcpy(&w[size_t(to)*kWidth],&w[size_t(from)*kWidth],kWidth*2); };
    const auto whole=[&](uint32_t row,uint16_t v) { std::fill_n(&w[size_t(row)*kWidth],kWidth,v); };
    if (kind==1) {  // rows that tie, among the largest too: each is x[0] times a large weight
      for (uint32_t r:{3u,40u,41u,100u,254u,255u}) { whole(r,0); w[size_t(r)*kWidth]=bf16(4096.f); }
      for (uint32_t r=60;r<90;++r) copy_row(r,7);
      xs[0]=1.f;
    }
    if (kind==2) {
      w[size_t(5)*kWidth+9]=0x7fc0; w[size_t(200)*kWidth+1]=0x7f80; w[size_t(201)*kWidth+1]=0xff80;
      for (uint32_t t=0;t<tokens;++t) xs[t*kWidth+1]=0.5f;
    }
    if (kind==3 || kind==4) {  // -inf everywhere but in `keep` rows
      for (uint32_t r=0;r<kRows;++r) { whole(r,0); w[size_t(r)*kWidth]=0xff80; }
      if (kind==3) for (uint32_t r:{17u,130u,255u}) { whole(r,0); w[size_t(r)*kWidth+1]=bf16(float(r)); }
      xs[0]=1.f; xs[1]=0.25f;
    }
    upload(c,x,xs.data(),xs.size()*4); upload(c,router,w.data(),w.size()*2); upload(c,gate,g.data(),g.size()*2);
    auto old=test_value(ZeBatch::create(c,2)), fused=test_value(ZeBatch::create(c,1));
    test_ok(old.add("router",router_kernel.kernel,{17,tokens,1},{128,1,1},{x,router,gate,logits,sum}));
    test_ok(old.add("top",top_kernel.kernel,{tokens,1,1},{16,1,1},{logits,routes,u(kRows),u(used)}));
    test_ok(fused.add("fused",fused_kernel.kernel,{17,tokens,1},{128,1,1},{x,router,gate,logits,sum,counter,routes,u(used)}));
    test_ok(old.prepare()); test_ok(fused.prepare());
    const auto clear=[&]{ for (ZeBuffer* b:{&logits,&sum,&routes}) test_ok(c.fill_zero(b->data<char>(),b->size())); };
    clear(); test_ok(old.run());
    const auto want_logits=read(c,logits), want_sum=read(c,sum), want_routes=read(c,routes);
    size_t wrong_logits=0,wrong_sum=0,wrong_routes=0;
    for (int again=0;again<8;++again) {  // the counter carries over from dispatch to dispatch
      clear(); test_ok(fused.run());
      const auto got_logits=read(c,logits), got_sum=read(c,sum), got_routes=read(c,routes);
      for (size_t i=0;i<want_logits.size();++i) wrong_logits+=got_logits[i]!=want_logits[i];
      for (size_t i=0;i<want_sum.size();++i) wrong_sum+=got_sum[i]!=want_sum[i];
      for (size_t i=0;i<want_routes.size();++i) wrong_routes+=got_routes[i]!=want_routes[i];
      if (getenv("DUMP") && again==0 && got_routes!=want_routes)
        { const auto n=read(c,counter); std::printf("  counter %u %08x %08x %08x %08x %08x\n",n[0],n[1],n[2],n[3],n[4],n[5]); }
    }
    const bool same=!wrong_logits && !wrong_sum && !wrong_routes; all_same=all_same && same;
    std::printf("tokens %u used %2u %-12s %s (logits %zu, gate %zu, routes %zu words differ; first slot %u %u)\n",
                tokens,used,names[kind],same?"same bits":"WRONG",wrong_logits,wrong_sum,wrong_routes,want_routes[0],want_routes[used]);
    if (!same) { std::fflush(stdout); return 1; }  // stop at the first failure
  }
  if (!rounds) return all_same?0:1;
  // Forty layers, each with its own router: the engine's one-token shapes.
  constexpr uint32_t L=40,used=8;
  auto x=device(c,kWidth*4), router=device(c,size_t(L)*kRows*kWidth*2), gate=device(c,size_t(L)*kWidth*2);
  auto logits=device(c,size_t(L)*1088), sum=device(c,size_t(L)*128), routes=device(c,size_t(L)*128), counter=device(c,L*64);
  test_ok(c.fill_zero(counter.data<char>(),counter.size()));
  { std::vector<float> xs(kWidth); for (auto& v:xs) v=unit(); upload(c,x,xs.data(),xs.size()*4);
    std::vector<uint16_t> w(size_t(kRows)*kWidth);
    for (uint32_t l=0;l<L;++l) { for (auto& v:w) v=bf16(unit()/8); upload(c,router,w.data(),w.size()*2,size_t(l)*w.size()*2);
      upload(c,gate,w.data(),kWidth*2,size_t(l)*kWidth*2); } }
  auto old=test_value(ZeBatch::create(c,2*L)), fused=test_value(ZeBatch::create(c,L));
  for (uint32_t l=0;l<L;++l) {
    const ZeArg r(router,size_t(l)*kRows*kWidth*2), g(gate,size_t(l)*kWidth*2), y(logits,l*1088), s(sum,l*128), t(routes,l*128);
    test_ok(old.add("router",router_kernel.kernel,{17,1,1},{128,1,1},{x,r,g,y,s}));
    test_ok(old.add("top",top_kernel.kernel,{1,1,1},{16,1,1},{y,t,u(kRows),u(used)}));
    test_ok(fused.add("fused",fused_kernel.kernel,{17,1,1},{128,1,1},{x,r,g,y,s,ZeArg(counter,l*64),t,u(used)}));
  }
  test_ok(old.prepare()); test_ok(fused.prepare());
  std::vector<double> a,b; std::vector<double> router_ms,top_ms,fused_ms;
  for (int r=0;r<rounds+3;++r) for (int q=0;q<2;++q) {
    const int j=(q+r)&1; ZeBatch& batch=j?fused:old;
    test_ok(batch.run(true));
    const auto t=test_value(batch.timings());
    if (r<3) continue;
    (j?b:a).push_back(t.total_ms*1000/L);
    double first=0,second=0; for (size_t i=0;i<t.dispatch_ms.size();++i) (j||!(i&1)?first:second)+=t.dispatch_ms[i];
    if (j) fused_ms.push_back(first*1000/L); else { router_ms.push_back(first*1000/L); top_ms.push_back(second*1000/L); }
  }
  const auto median=[](std::vector<double>& v){ std::ranges::sort(v); return v[v.size()/2]; };
  const double old_span=median(a), new_span=median(b);
  std::printf("us a layer, %d rounds: router %.2f + top %.2f, span %.2f; fused %.2f, span %.2f; %.3fx, %.2f ms a token saved\n",
              rounds,median(router_ms),median(top_ms),old_span,median(fused_ms),new_span,old_span/new_span,(old_span-new_span)*40/1000);
  return 0;
}
