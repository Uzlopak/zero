// The DiT's last add both ways, bit by bit: shipped mode 4 (tanh of modulation row 3 in the kernel) against mode 11, which
// reads that tanh from row 7 of the factors the shipped time step wrote. Also the new kernel's mode 4 and time step against
// the shipped ones. Not part of the build. Usage: check SHIPPED_DIR NEW_DIR  (dit_rows.bin in each; README.md)
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <cstdio>
#include <cstring>
#include <random>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==3,"usage: check SHIPPED_DIR NEW_DIR");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto old=test_value(Qwen4ZeKernel::load(c,argv[1],"dit_rows")), now=test_value(Qwen4ZeKernel::load(c,argv[2],"dit_rows"));
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  std::mt19937 rng(11);
  const auto upload=[&](const std::vector<uint32_t>& v) {
    auto b=test_value(ZeBuffer::create(c,v.size()*4,ZeMemory::device));
    test_ok(c.copy(b.data<char>(),v.data(),v.size()*4));
    return b;
  };
  const auto read=[&](const ZeBuffer& b) {
    std::vector<uint32_t> v(b.size()/4);
    test_ok(c.copy(v.data(),b.data<char>(),b.size()));
    return v;
  };
  // Random floats in [-scale,scale], or any 32 bits (NaN, infinity, denormals) where scale is 0.
  const auto fill=[&](size_t n,float scale) {
    std::vector<uint32_t> v(n);
    std::uniform_real_distribution<float> value(-scale,scale);
    for (auto& w:v) w=scale?std::bit_cast<uint32_t>(value(rng)):uint32_t(rng());
    return v;
  };
  const auto run=[&](const Qwen4ZeKernel& k,const ZeBuffer& x,const ZeBuffer& p,ZeBuffer& y,uint32_t m,uint32_t w,uint32_t mode,
                     uint32_t offset) {
    auto batch=test_value(ZeBatch::create(c,1));
    test_ok(batch.add("dit_rows",k.kernel,{m,1,1},{8,1,1},{x,p,y,u(m),u(w),u(mode),u(offset)}));
    test_ok(batch.prepare());
    test_ok(batch.run(false));
  };
  constexpr uint32_t hidden=4096;
  std::vector<uint32_t> first(8*hidden), second(8*hidden);
  for (uint32_t i=0;i<hidden;++i) first[5*hidden+i]=second[7*hidden+i]=std::bit_cast<uint32_t>(1.f);
  const auto first_gate=upload(first), second_gate=upload(second);
  size_t total=0, wrong=0, numbers=0;
  // Differences, and among them those where either side is not a NaN.
  const auto compare=[&](const char* what,const std::vector<uint32_t>& a,const std::vector<uint32_t>& b) {
    size_t n=0;
    const auto nan=[](uint32_t v) { return (v&0x7fffffffu)>0x7f800000u; };
    for (size_t i=0;i<a.size();++i) {
      if (a[i]==b[i]) continue;
      ++n;
      if (!nan(a[i]) || !nan(b[i])) {
        if (numbers++<8) std::printf("  %s: element %zu, %08x and %08x\n",what,i,a[i],b[i]);
      }
    }
    total+=a.size(); wrong+=n;
    if (n) std::printf("  %s: %zu of %zu differ\n",what,n,a.size());
  };
  int round=0;
  for (const float scale:{4.f,0.01f,30.f,1e-3f,0.f,0.f,0.f,0.f}) {
    // A NaN gate of the attention (row 1) would reach row 7 as NaN * 0: a NaN modulation, which also turns the engine's own
    // MLP gates (dit_norm_pack reads row 7) into NaN. Such gates are left out here; README.md.
    auto modulation=fill(4*hidden,scale);
    for (uint32_t i=hidden;i<2*hidden;++i) if ((modulation[i]&0x7fffffffu)>0x7f800000u) modulation[i]&=0xbfffffffu;
    const auto mod=upload(modulation);
    auto factors=upload(std::vector<uint32_t>(8*hidden)), factors_now=upload(std::vector<uint32_t>(8*hidden));
    run(old,first_gate,mod,factors,8,hidden,4,hidden);
    run(old,second_gate,mod,factors,8,hidden,4,3*hidden);
    run(now,first_gate,mod,factors_now,8,hidden,4,hidden);
    run(now,second_gate,mod,factors_now,8,hidden,4,3*hidden);
    compare("time step",read(factors),read(factors_now));
    for (const uint32_t m:{1u,5u,256u}) {
      const float xy=round&1?0.f:4.f;
      const auto x=upload(fill(size_t(m)*hidden,xy));
      const auto stream=fill(size_t(m)*hidden,xy);
      auto a=upload(stream), b=upload(stream), d=upload(stream);
      run(old,x,mod,a,m,hidden,4,3*hidden);
      run(now,x,mod,b,m,hidden,4,3*hidden);
      run(now,x,factors,d,m,hidden,11,7*hidden);
      const auto want=read(a);
      compare("mode 4",want,read(b));
      compare("mode 11 from the factors",want,read(d));
    }
    std::printf("round %d, modulation %s %g: %zu differences so far in %zu floats\n",round,scale?"within":"any bits",scale,wrong,total);
    ++round;
  }
  std::printf("%zu differences, %zu of them in numbers rather than between NaNs\n",wrong,numbers);
  return wrong?1:0;
}
