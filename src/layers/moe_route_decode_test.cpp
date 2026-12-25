// moe_route_decode against moe_router_decode then moe_top, bit for bit: ties, NaN, infinities, reused counter.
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
  test_require(argc==2,"usage: moe_route_decode_test KERNEL_DIR");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const std::string dir=argv[1];
  auto router_kernel=test_value(Qwen4ZeKernel::load(c,dir,"moe_router_decode"));
  auto top_kernel=test_value(Qwen4ZeKernel::load(c,dir,"moe_top"));
  auto fused_kernel=test_value(Qwen4ZeKernel::load(c,dir,"moe_route_decode"));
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
    }
    const bool same=!wrong_logits && !wrong_sum && !wrong_routes; all_same=all_same && same;
    std::printf("tokens %u used %2u %-12s %s (logits %zu, gate %zu, routes %zu words differ; first slot %u %u)\n",
                tokens,used,names[kind],same?"same bits":"WRONG",wrong_logits,wrong_sum,wrong_routes,want_routes[0],want_routes[used]);
    if (!same) { std::fflush(stdout); return 1; }  // stop at the first failure
  }
  return all_same?0:1;
}
