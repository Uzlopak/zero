// Both fixed-shape paths must match the original SIMD8 recurrence bit for bit.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <cmath>
#include <cstring>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: gdn_prefill_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto original=test_value(Qwen4ZeKernel::load(*context,argv[1],"gdn"));
  const auto tiled=test_value(Qwen4ZeKernel::load(*context,argv[1],"gdn_prefill"));
  const auto paired=test_value(Qwen4ZeKernel::load(*context,argv[1],"gdn_decode"));
  const auto decode=paired.kernel.info();
  test_require(decode.subgroup_size==8 && decode.registers==128 && !decode.spill_bytes &&
               !decode.private_bytes && !decode.local_bytes,"unexpected GDN decode resources");
  const auto info=tiled.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==256 && !info.spill_bytes &&
               !info.private_bytes && !info.local_bytes,"unexpected GDN prefill resources");
  constexpr uint32_t heads=32, keys=16, width=128, rows=heads*width, capacity=513;
  std::mt19937 rng(1701);
  const auto upload=[&](const auto& data) { return qwen4_test_upload(*context,data); };
  const auto x=upload(qwen4_test_noise(rng,capacity*(heads+2*keys)*width,0.12f));
  const auto bias=upload(std::vector<float>(heads,0.5f));
  auto rates=qwen4_test_noise(rng,heads,1.f);
  for (auto& v:rates) v=-std::abs(v)-0.01f;
  rates[2]=rates[3]=rates[4]=-237.f;  // the steepest ssm_a of the model, on the heads with tiny softplus below
  const auto a=upload(rates);
  auto logits=qwen4_test_noise(rng,capacity*heads,2.f);
  logits[0]=19.5f;
  logits[1]=20.5f;
  // Below about -17, 1 + e^x rounds to 1 and log1p needs its e fallback; without it the result is NaN.
  logits[2]=-20.5f;
  logits[3]=-40.5f;
  logits[4]=-200.5f;
  const auto alpha=upload(logits), beta=upload(qwen4_test_noise(rng,capacity*heads,2.f));
  auto initial=qwen4_test_noise(rng,rows*width,0.1f);
  initial.resize(initial.size()+width,-777.f);
  const std::vector<float> filled((capacity+1)*rows,-778.f);
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  for (uint32_t m:{0u,1u,2u,7u,8u,9u,16u,32u,65u,capacity}) {
    const auto step=upload(std::vector<uint32_t>{31,m,0,0});
    auto memory=upload(initial), state=upload(initial), expected=upload(filled), out=upload(filled);
    auto batch=test_value(ZeBatch::create(*context,2));
    test_ok(batch.add("gdn",original.kernel,{2,heads,1},{128,1,1},
        {x,bias,a,expected,memory,alpha,beta,step,u(heads),u(keys)}));
    test_ok(batch.add("gdn_prefill",tiled.kernel,{1,heads,1},{128,1,1},
        {x,bias,a,out,state,alpha,beta,step}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    // Include the unused output suffix and the guard after the last state row.
    const auto same=[&](const char* name,const ZeBuffer& want,const ZeBuffer& got) {
      const auto* lhs=want.data<float>();
      const auto* rhs=got.data<float>();
      for (size_t i=0;i<want.size()/4;++i)
        if (std::memcmp(lhs+i,rhs+i,4)) test_require(false,std::string(name)+" m="+std::to_string(m)+
            " index="+std::to_string(i)+" expected "+std::to_string(lhs[i])+" got "+std::to_string(rhs[i]));
    };
    same("output",expected,out);
    same("state",memory,state);
    for (const ZeBuffer* kept:{&expected,&memory})
      for (size_t i=0;i<kept->size()/4;++i)
        test_require(std::isfinite(kept->data<float>()[i]),"non-finite value m="+std::to_string(m)+" index="+std::to_string(i));
    if (m>1) continue;
    // Replay the same recorded step against changing recurrent state. Include the
    // zero-token case and the guard after the last row in both comparisons.
    auto pair_state=upload(initial), pair_out=upload(filled);
    auto log=upload(std::vector<float>(size_t(2)*8*heads*272,0.f)), store=upload(std::vector<uint32_t>{0,0,1});
    auto single=test_value(ZeBatch::create(*context,1));
    test_ok(single.add("gdn_decode",paired.kernel,{2,heads,1},{128,1,1},
        {x,bias,a,pair_out,pair_state,alpha,beta,step,log,store}));
    test_ok(single.prepare());
    for (unsigned pass=0;pass<3;++pass) {
      if (pass) test_ok(batch.run());
      test_ok(single.run());
      same("decode output",expected,pair_out);
      same("decode state",memory,pair_state);
    }
  }
}
