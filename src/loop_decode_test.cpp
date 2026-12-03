#include "specialization_ids.hpp"
#include "test_support.hpp"
#include "non_moe_gpu.hpp"
#include <array>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr uint32_t guard=16;
constexpr float sentinel=-32768.f;
std::vector<float> fixture(size_t n,uint32_t salt) {
  std::vector<float> x(n);
  for(size_t j=0;j<n;++j)x[j]=float(int((j*17+j/19+salt*11)%239)-119)/127.f;
  return x;
}
// Independent scalar FP64 sums, without the GPU's vec4/lane partition.
std::vector<float> oracle(uint32_t h,uint32_t rank,uint32_t branch,
                          const Buffer& x,const Buffer& messages,const Buffer& w) {
  double xn=0,mn=0;
  for(uint32_t k=0;k<h;++k) {
    xn+=double(x.data<float>()[k])*x.data<float>()[k];
    mn+=double(messages.data<float>()[branch*h+k])*messages.data<float>()[branch*h+k];
  }
  const double xs=1/std::sqrt(xn/h+1e-6),ms=1/std::sqrt(mn/h+1e-6);
  std::vector<float> out(rank);
  for(uint32_t r=0;r<rank;++r) {
    double a=0,b=0;
    for(uint32_t k=0;k<h;++k) {
      a+=double(x.data<float>()[k])*w.data<float>()[size_t(2*r)*h+k];
      b+=double(messages.data<float>()[branch*h+k])*w.data<float>()[size_t(2*r+1)*h+k];
    }
    out[r]=float(a*xs+b*ms);
  }
  return out;
}
void check(VkDeviceContext& ctx,uint32_t h,uint32_t rank) {
  auto x=test_value(kernel_upload<float>(ctx,fixture(h,3)));
  auto messages=test_value(kernel_upload<float>(ctx,fixture(4*h,7)));
  auto weights=fixture(size_t(2)*h*rank,11);
  for(auto& value:weights)value*=0.016f;
  auto w=test_value(kernel_upload<float>(ctx,weights));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{23u,1u,0u,0u}));
  for(uint32_t branch=0;branch<4;++branch) {
    auto old_y=test_value(kernel_buffer(ctx,(rank+guard)*4));
    auto y=test_value(kernel_buffer(ctx,(rank+guard)*4));
    auto baseline=test_value(KernelBatch::create(ctx)),candidate=test_value(KernelBatch::create(ctx));
    test_ok(baseline.add("old FFN","loop_down",{1,h,rank,branch+1,0},{rank,1,1},
        {{0,x},{1,messages},{2,w},{3,old_y,true}}));
    const uint32_t groups=(rank+INKLING_LOOP_DECODE_ROWS-1)/INKLING_LOOP_DECODE_ROWS;
    test_ok(candidate.add("grouped FFN","loop_down_grouped",{1,h,rank,branch+1,0},
        {groups+1,2,1},{{0,x},{1,messages},{2,w},{3,y,true},{10,step}}));
    test_ok(candidate.prepare());
    const auto& d=test_value(candidate.recorded_graph())->dispatches.front();
    test_require(d.workgroup==std::array{uint32_t(INKLING_LOOP_DECODE_LOCAL_SIZE),1u,1u},
        "grouped decode local-size ABI mismatch");
    test_require(d.subgroup==8u && d.grfs && d.spills==0u && d.fills==0u,
        "grouped decode SIMD8 resource diagnostics failed");
    for(uint32_t round=0;round<3;++round) {
      step.data<uint32_t>()[0]=23-round;step.data<uint32_t>()[1]=round==1?0u:1u;
      std::ranges::copy(fixture(h,3+round),x.data<float>());
      std::ranges::copy(fixture(4*h,7+round),messages.data<float>());
      std::fill_n(old_y.data<float>(),rank+guard,sentinel);
      std::fill_n(y.data<float>(),rank+guard,sentinel);
      test_ok(baseline.run());test_ok(candidate.run());
      test_require(!std::memcmp(y.mapped(),old_y.mapped(),(rank+guard)*4),
          "grouped FFN bits/guards differ");
      test_ok(require_kernel_accuracy("grouped FFN scalar FP64",
          test_value(kernel_max_error({y.data<float>(),rank},oracle(h,rank,branch,x,messages,w))),2e-5f));
      test_require(std::all_of(y.data<float>()+rank,y.data<float>()+rank+guard,
          [](float v){return v==sentinel;}),"grouped FFN overwrote output guards");
    }
  }
}
}
bool run_loop_decode_tests() {
  auto ctx=test_value(VkDeviceContext::create(false));
  for(auto shape:{std::array{4u,1u},std::array{68u,7u},std::array{160u,65u},std::array{2304u,64u}})
    check(ctx,shape[0],shape[1]);
  std::cout<<"PASS SIMD8 grouped FFN: old bits, scalar FP64, rank/token/K tails, replay and guards\n";
  return true;
}
}
