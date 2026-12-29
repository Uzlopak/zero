// moe_combine_decode against moe_sum then hc_combine, bit for bit: ordinary values, both gate clamps, specials.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <random>
#include <string>

using namespace zero;
namespace {
constexpr uint32_t kWidth=2048, kUsed=8, kStreams=4, kStride=260, kRank=256;
}

int main(int argc,char** argv) {
  test_require(argc==2,"usage: moe_combine_decode_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const std::string dir=argv[1];
  const auto sum_kernel=test_value(Qwen4ZeKernel::load(c,dir,"moe_sum"));
  const auto combine_kernel=test_value(Qwen4ZeKernel::load(c,dir,"hc_combine"));
  const auto fused_kernel=test_value(Qwen4ZeKernel::load(c,dir,"moe_combine_decode"));
  std::mt19937 rng(7);
  const auto unit=[&]{ return float(int(rng()%2001)-1000)/1000.f; };
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  const char* names[]={"ordinary","clamps","specials"};
  const float special[]={0.0f,-0.0f,1e-40f,-1e-40f,1.0f,-1.0f,105.0f,-105.0f,105.00001f,-105.00001f,88.7f,-88.7f,
                         3.4e38f,-3.4e38f,std::bit_cast<float>(0x7f800000u),std::bit_cast<float>(0xff800000u),
                         std::bit_cast<float>(0x7fc00000u),1e-38f,200.0f,-200.0f};
  // One token in decode, up to eight in the MTP check, any count in a prompt's layers without a next attention.
  for (const uint32_t tokens:{1u,3u,8u,136u})
    for (int kind=0;kind<3;++kind) {
      const size_t wide=size_t(tokens)*kWidth*4;
      const auto shared=qwen4_test_device(c,wide), gate=qwen4_test_device(c,size_t(tokens)*64),
          experts=qwen4_test_device(c,wide*kUsed), routes=qwen4_test_device(c,size_t(tokens)*kUsed*8),
          block=qwen4_test_device(c,wide+256), low=qwen4_test_device(c,size_t(tokens)*kStride*4+256),
          residual=qwen4_test_device(c,wide*kStreams+256);
      const auto value=[&](float scale){ return kind==2 && rng()%4==0 ? special[rng()%std::size(special)] : unit()*scale; };
      std::vector<float> s(wide/4), e(wide*kUsed/4), g(tokens*16), l(tokens*kStride+64), r(wide*kStreams/4+64);
      for (auto& v:s) v=value(3);
      for (auto& v:e) v=value(3);
      for (auto& v:r) v=value(5);
      for (auto& v:g) v=value(kind==1?130:4);
      for (auto& v:l) v=value(kind==1?130:4);
      std::vector<uint32_t> routed(size_t(tokens)*kUsed*2);
      for (uint32_t t=0;t<tokens;++t)
        for (uint32_t k=0;k<kUsed;++k) {
          routed[t*2*kUsed+k]=rng()%256;
          routed[t*2*kUsed+kUsed+k]=std::bit_cast<uint32_t>(value(0.5f));
        }
      if (kind==1)  // the edges themselves
        for (uint32_t t=0;t<tokens;++t) {
          g[t*16]=t==0?105.0f:t==1?-105.0f:130.0f;
          for (uint32_t k=0;k<kStreams;++k)
            l[t*kStride+kRank+k]=std::array<float,4>{105.0f,-105.0f,106.0f,-106.0f}[(k+t)%4];
        }
      const auto upload=[&](const ZeBuffer& to, const auto& values) {
        test_ok(c.copy(to.mapped(),values.data(),values.size()*sizeof(values[0])));
      };
      upload(shared,s);
      upload(experts,e);
      upload(gate,g);
      upload(low,l);
      upload(routes,routed);
      auto old=test_value(ZeBatch::create(c,2)), fused=test_value(ZeBatch::create(c,1));
      const ZeArg inject(low,kRank*4);
      test_ok(old.add("sum",sum_kernel.kernel,{kWidth/128,tokens,1},{128,1,1},
          {shared,gate,experts,routes,block,u(kWidth),u(kUsed)}));
      test_ok(old.add("combine",combine_kernel.kernel,{kWidth/128,tokens*kStreams,1},{128,1,1},
          {residual,block,inject,u(kWidth),u(kStreams),u(kStride)}));
      test_ok(fused.add("fused",fused_kernel.kernel,{kWidth/128,tokens,1},{128,1,1},
          {shared,gate,experts,routes,block,inject,residual,u(kStride)}));
      test_ok(old.prepare());
      test_ok(fused.prepare());
      const auto run=[&](ZeBatch& batch) {
        test_ok(c.copy(residual.mapped(),r.data(),residual.size()));
        test_ok(c.fill_zero(block.mapped(),block.size()));
        test_ok(batch.run());
        return std::pair{qwen4_test_read(c,block),qwen4_test_read(c,residual)};
      };
      const auto want=run(old), got=run(fused);
      const std::string at="tokens "+std::to_string(tokens)+" "+names[kind];
      test_require(got.first==want.first,"block differs: "+at);
      test_require(got.second==want.second,"residual differs: "+at);
    }
}
