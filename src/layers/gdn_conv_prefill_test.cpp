// gdn_conv_prefill convolves the value heads itself: with conv over the key and query heads it must give the bits of conv
// over all heads followed by gdn_prefill, the convolution's history included.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <cmath>
#include <cstring>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: gdn_conv_prefill_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto conv=test_value(Qwen4ZeKernel::load(*context,argv[1],"conv"));
  const auto plain=test_value(Qwen4ZeKernel::load(*context,argv[1],"gdn_prefill"));
  const auto fused=test_value(Qwen4ZeKernel::load(*context,argv[1],"gdn_conv_prefill"));
  const auto info=fused.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==256 && !info.spill_bytes &&
               !info.private_bytes && !info.local_bytes,"unexpected GDN prefill resources");
  constexpr uint32_t heads=64, keys=16, values=32, width=128, channels=heads*width, inner=values*width, capacity=257;
  constexpr uint32_t guard=64;
  std::mt19937 rng(1702);
  const auto upload=[&](const auto& data) { return qwen4_test_upload(*context,data); };
  // Two halves of `capacity` tokens: the second run takes its input and output at an offset, as a paired chunk does.
  const auto input=upload(qwen4_test_noise(rng,size_t(2)*capacity*channels,0.4f));
  const auto taps=upload(qwen4_test_noise(rng,channels*4,0.5f));
  const auto bias=upload(std::vector<float>(values,0.5f));
  auto rates=qwen4_test_noise(rng,values,1.f);
  for (auto& v:rates) v=-std::abs(v)-0.01f;
  const auto a=upload(rates);
  const auto alpha=upload(qwen4_test_noise(rng,size_t(capacity)*values,2.f));
  const auto beta=upload(qwen4_test_noise(rng,size_t(capacity)*values,2.f));
  auto initial=qwen4_test_noise(rng,size_t(inner)*width,0.1f);
  initial.resize(initial.size()+guard,-777.f);
  auto past=qwen4_test_noise(rng,channels*3,1.f);
  past.resize(past.size()+guard,-776.f);
  const std::vector<float> delta_fill(size_t(capacity+1)*inner,-778.f), mixed_fill(size_t(capacity)*channels,-779.f);
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  for (uint32_t m:{0u,1u,2u,3u,7u,8u,9u,65u,capacity}) {
    const auto step=upload(std::vector<uint32_t>{31,m,897988541u,0});
    auto memory=upload(initial), state=upload(initial), want_history=upload(past), history=upload(past),
        expected=upload(delta_fill), out=upload(delta_fill), want_mixed=upload(mixed_fill), mixed=upload(mixed_fill);
    // Two chunks in turn: the second reads the state and the history the first left.
    for (uint32_t chunk=0;chunk<2;++chunk) {
      const ZeArg x(input,size_t(chunk)*capacity*channels*4);
      auto pair=test_value(ZeBatch::create(*context,2)), one=test_value(ZeBatch::create(*context,2));
      test_ok(pair.add("conv",conv.kernel,{heads,1,1},{128,1,1},{x,taps,want_mixed,want_history,step,u(heads),u(2*keys),u(0)}));
      test_ok(pair.add("gdn_prefill",plain.kernel,{1,values,1},{128,1,1},
          {want_mixed,bias,a,expected,memory,alpha,beta,step}));
      test_ok(one.add("conv",conv.kernel,{2*keys,1,1},{128,1,1},{x,taps,mixed,history,step,u(heads),u(2*keys),u(0)}));
      test_ok(one.add("gdn_conv_prefill",fused.kernel,{1,values,1},{128,1,1},
          {mixed,bias,a,out,state,alpha,beta,step,x,taps,history}));
      test_ok(pair.prepare());
      test_ok(one.prepare());
      test_ok(pair.run());
      test_ok(one.run());
      // The unused output rows and the guards after the state and the history are compared too.
      const auto same=[&](const char* name,const ZeBuffer& want,const ZeBuffer& got) {
        const auto* lhs=want.data<float>();
        const auto* rhs=got.data<float>();
        for (size_t i=0;i<want.size()/4;++i)
          if (std::memcmp(lhs+i,rhs+i,4)) test_require(false,std::string(name)+" m="+std::to_string(m)+
              " chunk="+std::to_string(chunk)+" index="+std::to_string(i)+" expected "+std::to_string(lhs[i])+
              " got "+std::to_string(rhs[i]));
      };
      same("output",expected,out);
      same("state",memory,state);
      same("history",want_history,history);
      for (const ZeBuffer* kept:{&expected,&memory,&want_history})
        for (size_t i=0;i<kept->size()/4;++i)
          test_require(std::isfinite(kept->data<float>()[i]),"non-finite value m="+std::to_string(m)+" index="+std::to_string(i));
    }
  }
}
