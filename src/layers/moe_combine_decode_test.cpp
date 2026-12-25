// moe_combine_decode against moe_sum then hc_combine, bit for bit: ordinary values, both gate clamps, specials.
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
  test_require(argc==2,"usage: moe_combine_decode_test KERNEL_DIR");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const std::string dir=argv[1];
  auto sum_kernel=test_value(Qwen4ZeKernel::load(c,dir,"moe_sum"));
  auto combine_kernel=test_value(Qwen4ZeKernel::load(c,dir,"hc_combine"));
  auto fused_kernel=test_value(Qwen4ZeKernel::load(c,dir,"moe_combine_decode"));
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
  return 0;
}
