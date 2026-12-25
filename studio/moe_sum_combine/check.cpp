// check OLD NEW ROUNDS: moe_sum + hc_combine (from OLD, a build/ze folder) against moe_sum_combine (from NEW), bit
// for bit over `block` and the residual, then both timed with one layer's data per dispatch pair.
// Cases: ordinary values; large gates and injections (both clamps, +-105 and beyond); zeros, denormals, inf, NaN.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <random>
#include <string>
using namespace zero;
namespace {
constexpr uint32_t kWidth=2048, kUsed=8, kStreams=4, kStride=260, kRank=256;
ZeBuffer device(ZeContext& c,size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); }
void upload(ZeContext& c,ZeBuffer& b,const void* data,size_t bytes,size_t at=0) { test_ok(c.copy(b.data<char>()+at,data,bytes)); }
std::vector<uint32_t> read(ZeContext& c,ZeBuffer& b) {
  auto stage=test_value(ZeBuffer::create(c,b.size())); test_ok(c.copy(stage.mapped(),b.data<char>(),b.size()));
  std::vector<uint32_t> v(b.size()/4); std::memcpy(v.data(),stage.data<char>(),v.size()*4); return v;
}
}
int main(int argc,char** argv) {
  test_require(argc==4,"check OLD NEW ROUNDS");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const std::string old_dir=argv[1], new_dir=argv[2]; const int rounds=atoi(argv[3]);
  auto sum_kernel=test_value(Qwen4ZeKernel::load(c,old_dir,"moe_sum"));
  auto combine_kernel=test_value(Qwen4ZeKernel::load(c,old_dir,"hc_combine"));
  auto fused_kernel=test_value(Qwen4ZeKernel::load(c,new_dir,"moe_sum_combine"));
  std::mt19937 rng(7);
  const auto unit=[&]{ return float(int(rng()%2001)-1000)/1000.f; };
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  const char* names[]={"ordinary","clamps","specials"};
  const float special[]={0.0f,-0.0f,1e-40f,-1e-40f,1.0f,-1.0f,105.0f,-105.0f,105.00001f,-105.00001f,88.7f,-88.7f,
                         3.4e38f,-3.4e38f,std::bit_cast<float>(0x7f800000u),std::bit_cast<float>(0xff800000u),
                         std::bit_cast<float>(0x7fc00000u),1e-38f,200.0f,-200.0f};
  for (const uint32_t tokens:{1u,3u}) for (int kind=0;kind<3;++kind) {
    const size_t wide=size_t(tokens)*kWidth*4;
    auto shared=device(c,wide), gate=device(c,size_t(tokens)*64), experts=device(c,wide*kUsed),
         routes=device(c,size_t(tokens)*kUsed*8), block=device(c,wide+256), low=device(c,size_t(tokens)*kStride*4+256),
         residual=device(c,wide*kStreams+256);
    const auto value=[&](float scale){ return kind==2 && rng()%4==0 ? special[rng()%std::size(special)] : unit()*scale; };
    std::vector<float> s(wide/4), e(wide*kUsed/4), g(tokens*16), l(tokens*kStride+64), r(wide*kStreams/4+64);
    for (auto& v:s) v=value(3); for (auto& v:e) v=value(3); for (auto& v:r) v=value(5);
    for (auto& v:g) v=value(kind==1?130:4); for (auto& v:l) v=value(kind==1?130:4);
    std::vector<uint32_t> routed(size_t(tokens)*kUsed*2);
    for (uint32_t t=0;t<tokens;++t) for (uint32_t k=0;k<kUsed;++k) {
      routed[t*2*kUsed+k]=rng()%256; routed[t*2*kUsed+kUsed+k]=std::bit_cast<uint32_t>(value(0.5f));
    }
    if (kind==1) for (uint32_t t=0;t<tokens;++t) {  // the edges themselves
      g[t*16]=t==0?105.0f:t==1?-105.0f:130.0f;
      for (uint32_t k=0;k<kStreams;++k) l[t*kStride+kRank+k]=std::array<float,4>{105.0f,-105.0f,106.0f,-106.0f}[(k+t)%4];
    }
    upload(c,shared,s.data(),s.size()*4); upload(c,experts,e.data(),e.size()*4); upload(c,gate,g.data(),g.size()*4);
    upload(c,low,l.data(),l.size()*4); upload(c,routes,routed.data(),routed.size()*4);
    auto old=test_value(ZeBatch::create(c,2)), fused=test_value(ZeBatch::create(c,1));
    const ZeArg inject(low,kRank*4);
    test_ok(old.add("sum",sum_kernel.kernel,{kWidth/128,tokens,1},{128,1,1},{shared,gate,experts,routes,block,u(kWidth),u(kUsed)}));
    test_ok(old.add("combine",combine_kernel.kernel,{kWidth/128,tokens*kStreams,1},{128,1,1},
                    {residual,block,inject,u(kWidth),u(kStreams),u(kStride)}));
    test_ok(fused.add("fused",fused_kernel.kernel,{kWidth/128,tokens,1},{128,1,1},
                      {shared,gate,experts,routes,block,inject,residual,u(kStride)}));
    test_ok(old.prepare()); test_ok(fused.prepare());
    const auto reset=[&]{ upload(c,residual,r.data(),residual.size()); test_ok(c.fill_zero(block.data<char>(),block.size())); };
    reset(); test_ok(old.run());
    const auto want_block=read(c,block), want_residual=read(c,residual);
    reset(); test_ok(fused.run());
    const auto got_block=read(c,block), got_residual=read(c,residual);
    size_t wrong_block=0,wrong_residual=0;
    for (size_t i=0;i<want_block.size();++i) wrong_block+=got_block[i]!=want_block[i];
    for (size_t i=0;i<want_residual.size();++i) wrong_residual+=got_residual[i]!=want_residual[i];
    const bool same=!wrong_block && !wrong_residual;
    std::printf("tokens %u %-9s %s (block %zu, residual %zu words differ)\n",tokens,names[kind],same?"same bits":"WRONG",wrong_block,wrong_residual);
    if (!same) return 1;
  }
  if (!rounds) return 0;
  constexpr uint32_t L=40;
  const size_t wide=size_t(kWidth)*4;
  auto shared=device(c,L*wide), gate=device(c,L*64), experts=device(c,L*wide*kUsed), routes=device(c,L*kUsed*8),
       block=device(c,L*wide), low=device(c,L*kStride*4), residual=device(c,L*wide*kStreams);
  for (ZeBuffer* b:{&shared,&gate,&experts,&low,&residual}) {
    std::vector<float> v(b->size()/4); for (auto& x:v) x=unit(); upload(c,*b,v.data(),b->size());
  }
  { std::vector<float> w(L*kUsed*2,0.125f); upload(c,routes,w.data(),w.size()*4); }
  auto old=test_value(ZeBatch::create(c,2*L)), fused=test_value(ZeBatch::create(c,L));
  for (uint32_t l=0;l<L;++l) {
    const ZeArg s(shared,l*wide), g(gate,l*64), e(experts,l*wide*kUsed), t(routes,l*kUsed*8), y(block,l*wide),
                i(low,l*kStride*4+kRank*4), r(residual,l*wide*kStreams);
    test_ok(old.add("sum",sum_kernel.kernel,{kWidth/128,1,1},{128,1,1},{s,g,e,t,y,u(kWidth),u(kUsed)}));
    test_ok(old.add("combine",combine_kernel.kernel,{kWidth/128,kStreams,1},{128,1,1},{r,y,i,u(kWidth),u(kStreams),u(kStride)}));
    test_ok(fused.add("fused",fused_kernel.kernel,{kWidth/128,1,1},{128,1,1},{s,g,e,t,y,i,r,u(kStride)}));
  }
  test_ok(old.prepare()); test_ok(fused.prepare());
  std::vector<double> a,b,sum_us,combine_us,fused_us;
  for (int r=0;r<rounds+3;++r) for (int q=0;q<2;++q) {
    const int j=(q+r)&1; ZeBatch& batch=j?fused:old;
    test_ok(batch.run(true));
    const auto t=test_value(batch.timings());
    if (r<3) continue;
    (j?b:a).push_back(t.total_ms*1000/L);
    double first=0,second=0; for (size_t i=0;i<t.dispatch_ms.size();++i) (j||!(i&1)?first:second)+=t.dispatch_ms[i];
    if (j) fused_us.push_back(first*1000/L); else { sum_us.push_back(first*1000/L); combine_us.push_back(second*1000/L); }
  }
  const auto median=[](std::vector<double>& v){ std::ranges::sort(v); return v[v.size()/2]; };
  const double old_span=median(a), new_span=median(b);
  std::printf("us a layer, %d rounds: sum %.2f + combine %.2f, span %.2f; fused %.2f, span %.2f; %.3fx, %.2f ms a token saved\n",
              rounds,median(sum_us),median(combine_us),old_span,median(fused_us),new_span,old_span/new_span,(old_span-new_span)*40/1000);
  return 0;
}
