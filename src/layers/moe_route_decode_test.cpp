// moe_route_decode against moe_router_decode then moe_top, bit for bit: ties, NaN, infinities, reused counter.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>
#include <random>
#include <stdfloat>
#include <string>

using namespace zero;
namespace {
constexpr uint32_t kRows=256, kWidth=2048;
uint16_t bf16(float f) { return std::bit_cast<uint16_t>(std::bfloat16_t(f)); }
}

int main(int argc,char** argv) {
  test_require(argc==2,"usage: moe_route_decode_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const std::string dir=argv[1];
  const auto router_kernel=test_value(Qwen4ZeKernel::load(c,dir,"moe_router_decode"));
  const auto top_kernel=test_value(Qwen4ZeKernel::load(c,dir,"moe_top"));
  const auto fused_kernel=test_value(Qwen4ZeKernel::load(c,dir,"moe_route_decode"));
  std::mt19937 rng(7);
  const auto unit=[&]{ return float(int(rng()%2001)-1000)/1000.f; };
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  const char* names[]={"random","ties","nan-inf","three-finite","none"};
  for (const uint32_t tokens:{1u,3u})
    for (const uint32_t used:{8u,1u,16u})
      for (int kind=0;kind<5;++kind) {
        if ((tokens>1 || used!=8) && kind>1) continue;
        const auto x=qwen4_test_device(c,size_t(tokens)*kWidth*4), router=qwen4_test_device(c,size_t(kRows)*kWidth*2),
            gate=qwen4_test_device(c,kWidth*2), logits=qwen4_test_device(c,size_t(tokens)*kRows*4+256),
            sum=qwen4_test_device(c,size_t(tokens)*64+256), routes=qwen4_test_device(c,size_t(tokens)*used*8+256),
            counter=qwen4_test_device(c,256);
        std::vector<float> xs(size_t(tokens)*kWidth);
        for (auto& v:xs) v=unit();
        std::vector<uint16_t> w(size_t(kRows)*kWidth), g(kWidth);
        for (auto& v:w) v=bf16(unit()/8);
        for (auto& v:g) v=bf16(unit()/8);
        const auto copy_row=[&](uint32_t to,uint32_t from) {
          std::copy_n(&w[size_t(from)*kWidth],kWidth,&w[size_t(to)*kWidth]);
        };
        const auto whole=[&](uint32_t row,uint16_t v) { std::fill_n(&w[size_t(row)*kWidth],kWidth,v); };
        if (kind==1) {  // rows that tie, among the largest too: each is x[0] times a large weight
          for (uint32_t r:{3u,40u,41u,100u,254u,255u}) {
            whole(r,0);
            w[size_t(r)*kWidth]=bf16(4096.f);
          }
          for (uint32_t r=60;r<90;++r) copy_row(r,7);
          xs[0]=1.f;
        }
        if (kind==2) {
          w[size_t(5)*kWidth+9]=0x7fc0;
          w[size_t(200)*kWidth+1]=0x7f80;
          w[size_t(201)*kWidth+1]=0xff80;
          for (uint32_t t=0;t<tokens;++t) xs[t*kWidth+1]=0.5f;
        }
        if (kind==3 || kind==4) {  // -inf everywhere but in three rows (kind 3)
          for (uint32_t r=0;r<kRows;++r) {
            whole(r,0);
            w[size_t(r)*kWidth]=0xff80;
          }
          if (kind==3)
            for (uint32_t r:{17u,130u,255u}) {
              whole(r,0);
              w[size_t(r)*kWidth+1]=bf16(float(r));
            }
          xs[0]=1.f;
          xs[1]=0.25f;
        }
        test_ok(c.copy(x.mapped(),xs.data(),xs.size()*4));
        test_ok(c.copy(router.mapped(),w.data(),w.size()*2));
        test_ok(c.copy(gate.mapped(),g.data(),g.size()*2));
        auto old=test_value(ZeBatch::create(c,2)), fused=test_value(ZeBatch::create(c,1));
        test_ok(old.add("router",router_kernel.kernel,{17,tokens,1},{128,1,1},{x,router,gate,logits,sum}));
        test_ok(old.add("top",top_kernel.kernel,{tokens,1,1},{16,1,1},{logits,routes,u(kRows),u(used)}));
        test_ok(fused.add("fused",fused_kernel.kernel,{17,tokens,1},{128,1,1},
            {x,router,gate,logits,sum,counter,routes,u(used)}));
        test_ok(old.prepare());
        test_ok(fused.prepare());
        struct Outputs { std::vector<uint32_t> logits, gate, routes; };
        const auto run=[&](ZeBatch& batch) {
          for (const ZeBuffer* b:{&logits,&sum,&routes}) test_ok(c.fill_zero(b->mapped(),b->size()));
          test_ok(batch.run());
          return Outputs{qwen4_test_read(c,logits),qwen4_test_read(c,sum),qwen4_test_read(c,routes)};
        };
        const auto want=run(old);
        const std::string at="tokens "+std::to_string(tokens)+" used "+std::to_string(used)+" "+names[kind];
        for (int again=0;again<8;++again) {  // the counter carries over from dispatch to dispatch
          const auto got=run(fused);
          test_require(got.logits==want.logits,"logits differ: "+at);
          test_require(got.gate==want.gate,"shared gate differs: "+at);
          test_require(got.routes==want.routes,"routes differ: "+at);
        }
      }
}
