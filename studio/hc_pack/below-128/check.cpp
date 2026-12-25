// hc_pack and moe_hc_pack as shipped against their pack-below-128 variants, which write the packed rows only below 128 tokens.
// Residual and norms must have the same bits; packed too below 128 tokens, and stay untouched from there on.
// Each count is launched twice: directly, and with the group count read from memory (the engine's recordings for any length).
// Assemble first, from the repository root (ocloc returns 0 on a rejected instruction: read what it prints):
//   for k in hc_pack moe_hc_pack; do mkdir -p build/below128/$k; cp -R studio/$k/variants/pack-below-128/. build/below128/$k/
//     ocloc asm -file $k.bin -dump build/below128/$k -device arl-h && cp build/below128/$k/$k.bin build/below128/$k.bin; done
// Then compile against the engine libraries as any test program, and run under the GPU lock other sessions use.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <cstdio>
#include <cstring>
using namespace zero;

int main() {
  constexpr size_t H=2048;
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto load=[&](const std::string& file,const char* kernel) {
    auto module=test_value(ZeModule::load(c,file));
    auto k=test_value(module.kernel(kernel));
    return std::pair(std::move(module),std::move(k));
  };
  const auto pack_old=load("build/ze/hc_pack.bin","hc_pack"),pack_new=load("build/below128/hc_pack.bin","hc_pack");
  const auto moe_old=load("build/ze/moe_hc_pack.bin","moe_hc_pack"),moe_new=load("build/below128/moe_hc_pack.bin","moe_hc_pack");
  auto u=[](uint32_t v){return ZeArg::u32(v);};
  int failures=0;
  for(uint32_t m:{1u,7u,8u,32u,64u,127u,128u,129u,200u,1024u}) {
    std::mt19937 rng(11+m);
    auto raw=[&](size_t floats){return test_value(ZeBuffer::create(c,floats*4,ZeMemory::device));};
    auto put=[&](const ZeBuffer& b,const std::vector<float>& v){test_ok(c.copy(b.data<char>(),v.data(),v.size()*4));};
    auto noise=[&](size_t n,float s=1.f){return qwen4_test_noise(rng,n,s);};
    auto up=[&](size_t n,float s=1.f){auto b=raw(n);put(b,noise(n,s));return b;};
    const auto vx=noise(size_t(m)*4*H),vp=noise(size_t(m)*4*H);
    const auto x=raw(vx.size()),packed=raw(vp.size()),norms=raw(size_t(m)*4);
    const auto w=up(4*H),block=up(m*H,1e-3f),low=up(size_t(m)*260),shared=up(m*H),gate_out=up(size_t(m)*16),experts=up(size_t(m)*8*H,0.1f);
    std::vector<uint32_t> routes(size_t(m)*16,0);
    for(size_t i=0;i<routes.size();++i) { const float weight=0.125f*float(1+i%5); if(i%16>=8) std::memcpy(&routes[i],&weight,4); }
    const auto rb=raw(routes.size());
    test_ok(c.copy(rb.data<char>(),routes.data(),routes.size()*4));
    for(int kind=0;kind<3;++kind) {
      auto run=[&](bool changed,bool indirect) {
        // indirect: recorded for 1,024 tokens through a base gate, as the engine's recordings for any length, then set to m.
        auto gate=test_value(ZeGate::create(c));
        auto batch=test_value(ZeBatch::create(c,1));
        if(indirect) batch.set_base(&gate);
        const uint32_t tokens=indirect?1024:m;
        if(kind<2) {
          batch.spread({.axis=0,.times=4});
          test_ok(batch.add("pack",(changed?pack_new:pack_old).second,{tokens*4,1,1},{128,1,1},
              {x,w,packed,norms,block,low,ZeArg::f32(1e-6f),u(uint32_t(kind))}));
        } else {
          batch.spread({.axis=0});
          test_ok(batch.add("moe",(changed?moe_new:moe_old).second,{tokens,1,1},{128,1,1},
              {x,w,packed,norms,shared,low,gate_out,experts,rb,ZeArg::f32(1e-6f)}));
        }
        test_ok(batch.prepare());
        if(indirect) {
          gate.resize(m);
          test_ok(gate.open());
          test_require(gate.followers.size()==1 && *reinterpret_cast<const uint32_t*>(gate.args.mapped())==(kind<2?m*4:m),
                       "the launch count did not follow the token count");
        }
        put(x,vx);put(packed,vp);
        test_ok(batch.run());
        std::vector<char> o((vx.size()*2+size_t(m)*4)*4);
        test_ok(c.copy(o.data(),x.data<char>(),vx.size()*4));
        test_ok(c.copy(o.data()+vx.size()*4,norms.data<char>(),size_t(m)*16));
        test_ok(c.copy(o.data()+(vx.size()+size_t(m)*4)*4,packed.data<char>(),vp.size()*4));
        return o;
      };
      const auto old=run(false,false);
      const size_t head=(vx.size()+size_t(m)*4)*4;
      const bool old_wrote=std::memcmp(old.data()+head,vp.data(),vp.size()*4)!=0;
      for(bool indirect:{false,true}) {
        const auto now=run(true,indirect);
        const bool state=std::memcmp(old.data(),now.data(),head)==0;
        const bool rows=m<128 ? std::memcmp(old.data()+head,now.data()+head,vp.size()*4)==0
                              : std::memcmp(now.data()+head,vp.data(),vp.size()*4)==0;
        printf("m=%-5u %-18s %-8s residual+norms %s, packed %s (%s)%s\n",m,kind==0?"hc_pack":kind==1?"hc_pack combine":"moe_hc_pack",
               indirect?"indirect":"direct",state?"same":"DIFFER",rows?"ok":"WRONG",m<128?"as shipped":"untouched",
               old_wrote?"":"  shipped wrote nothing?");
        failures+=!state+!rows+!old_wrote;
      }
    }
  }
  printf("%s\n",failures?"FAILED":"all as expected");
  return failures?1:0;
}
