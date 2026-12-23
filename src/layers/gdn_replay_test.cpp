// Verify rounds: gdn_replay, which applies a round's accepted tokens at the start of the next one, against plain gdn: over
// all of a round's tokens on a copy of the state for the outputs, over the accepted ones alone for the state. Both must
// match bit for bit.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <cmath>
#include <cstring>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: gdn_replay_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto gdn=test_value(Qwen4ZeKernel::load(*context,argv[1],"gdn"));
  const auto replay=test_value(Qwen4ZeKernel::load(*context,argv[1],"gdn_replay"));
  const auto info=replay.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==128 && !info.spill_bytes && !info.private_bytes && !info.local_bytes,
               "unexpected gdn_replay resources");
  constexpr uint32_t keys=16, width=128, most=8, guard=128;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  std::mt19937 rng(1701);
  const auto upload=[&](const auto& data) { return qwen4_test_upload(*context,data); };
  for (const uint32_t heads:{32u,9u}) {
    const uint32_t rows=heads*width, channels=(heads+2*keys)*width;
    const auto bias=upload(std::vector<float>(heads,0.5f));
    auto rates=qwen4_test_noise(rng,heads,1.f);
    for (auto& v:rates) v=-std::abs(v)-0.01f;
    test_require(rates.size()>3,"too few heads");
    rates[2]=rates[3]=-237.f;  // the steepest ssm_a of the model
    const auto a=upload(rates);
    auto initial=qwen4_test_noise(rng,size_t(rows)*width,0.1f);
    initial.resize(initial.size()+guard,-777.f);
    const std::vector<float> filled(size_t(most)*rows+guard,-778.f);
    auto log_fill=std::vector<float>(size_t(2)*most*heads*272+guard,-779.f);
    auto kept_state=upload(initial), state=upload(initial), log=upload(log_fill);
    auto pending=upload(std::vector<uint32_t>{0,0});
    const auto same=[&](const char* name,const ZeBuffer& want,const ZeBuffer& got,uint32_t round) {
      const auto *lhs=want.data<float>(), *rhs=got.data<float>();
      test_require(lhs && rhs && want.size()==got.size(),"unmapped buffer");
      for (size_t i=0;i<want.size()/4;++i)
        if (std::memcmp(lhs+i,rhs+i,4))
          test_require(false,std::string(name)+" heads="+std::to_string(heads)+" round="+std::to_string(round)+" index="+
              std::to_string(i)+" expected "+std::to_string(lhs[i])+" got "+std::to_string(rhs[i]));
    };
    uint32_t moved=0;
    for (uint32_t round=0;round<60;++round) {
      // Every eighth round has no new tokens: it only settles the state, which must then equal the reference's.
      const uint32_t m=round%8==7?0:1+uint32_t(rng()%most), kept=m?uint32_t(rng()%(m+1)):0;
      const auto x=upload(qwen4_test_noise(rng,size_t(most)*channels,0.12f));
      auto logits=qwen4_test_noise(rng,size_t(most)*heads,2.f);
      test_require(logits.size()>3,"too few heads");
      logits[0]=20.5f; logits[1]=19.5f; logits[2]=-20.5f; logits[3]=-200.5f;  // softplus: straight above 20, e^x far below 0
      const auto alpha=upload(logits), beta=upload(qwen4_test_noise(rng,size_t(most)*heads,2.f));
      const auto step=upload(std::vector<uint32_t>{31,m,0,0}), commit=upload(std::vector<uint32_t>{31,kept,0,0});
      auto want=upload(filled), out=upload(filled), unused=upload(filled), all_state=upload(initial);
      std::memcpy(all_state.mapped(),kept_state.mapped(),kept_state.size());
      auto batch=test_value(ZeBatch::create(*context,3));
      test_ok(batch.add("gdn",gdn.kernel,{2,heads,1},{128,1,1},
          {x,bias,a,want,all_state,alpha,beta,step,u(heads),u(keys)}));
      test_ok(batch.add("gdn_replay",replay.kernel,{2,heads,1},{128,1,1},
          {x,bias,a,out,state,alpha,beta,log,step,pending,u(heads),u(keys)}));
      test_ok(batch.add("gdn",gdn.kernel,{2,heads,1},{128,1,1},
          {x,bias,a,unused,kept_state,alpha,beta,commit,u(heads),u(keys)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      same("output",want,out,round);
      if (m==0) {
        same("state",kept_state,state,round);
        moved+=std::memcmp(state.data<float>(),initial.data(),size_t(rows)*width*4)!=0;
      }
      // A settling pass records nothing, so the side may flip or stay.
      uint32_t* owed=pending.data<uint32_t>();
      owed[0]=kept;
      owed[1]^=1u;
    }
    test_require(moved==7,"the state never moved");
    for (size_t i=log_fill.size()-guard;i<log_fill.size();++i) test_require(log.data<float>()[i]==-779.f,"wrote past the log");
  }
}
