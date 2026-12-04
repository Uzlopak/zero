#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <iostream>
#include <limits>
#include <string_view>
#include <vector>

namespace {
using namespace zero;
constexpr uint32_t h=64,e=128,top=8,canary=0x5a3917cd;

void check(VkDeviceContext& ctx,std::string_view shader) {
  std::vector<float> input(h),router(e*h),bias(e),logits(e);
  input[0]=1.f;
  auto x=test_value(kernel_upload<float>(ctx,input));
  auto w=test_value(kernel_upload<float>(ctx,router));
  auto b=test_value(kernel_upload<float>(ctx,bias));
  auto l=test_value(kernel_upload<float>(ctx,logits));
  auto p=test_value(kernel_upload<float>(ctx,std::array{1.f,1.f,8.f}));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,0u,0u,0u}));
  auto error=test_value(kernel_upload<uint32_t>(ctx,std::array{0x80u,canary}));
  // The trailing four-byte guard is shorter than one eight-byte route, so the
  // unsized GLSL array still advertises exactly eight experts to select.
  auto routes=test_value(kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(2*top+1,canary)));
  auto arrivals=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,canary}));
  auto parts=test_value(kernel_buffer(ctx,3*h*sizeof(uint16_t)));
  auto flags=test_value(kernel_upload<uint32_t>(ctx,std::array{UINT32_MAX,UINT32_MAX,UINT32_MAX,UINT32_MAX}));
  auto spare=test_value(kernel_upload<float>(ctx,std::vector<float>(8*h,0.f)));
  std::vector<float> boundary_parameters(8+h+4*h+e,0.f);
  boundary_parameters[6]=8.f;
  auto boundary_p=test_value(kernel_upload<float>(ctx,boundary_parameters));
  auto batch=test_value(KernelBatch::create(ctx));
  const PipelineSpec spec{1,h,h,e,1};
  if (shader=="inkling_route_top8_pack")
    test_ok(batch.add(std::string(shader),std::string(shader),spec,{1,1,1},
        {{0,error,true},{1,b},{6,x},{7,l},{8,p},{9,routes,true},{10,step},
         {11,parts,true},{12,flags,true}}));
  else if (shader=="inkling_route_top8" || shader=="inkling_moe_route")
    test_ok(batch.add(std::string(shader),std::string(shader),spec,{1,1,1},
        {{0,error,true},{1,b},{7,l},{8,p},{9,routes,true},{10,step}}));
  else if (shader=="fused_boundary_route")
    // Active zero exercises the documented retained-input routing stage;
    // boundary normalization and history updates do not alter this fixture.
    test_ok(batch.add(std::string(shader),std::string(shader),{1,h,4,1,(e<<8)|4u},{1,1,1},
        {{0,spare},{1,spare},{2,spare},{3,spare},{4,w},{5,spare},{6,boundary_p},
         {7,x,true},{8,l,true},{9,routes,true},{10,step},{11,spare},{12,error,true},
         {13,spare,true},{14,spare,true},{15,spare}}));
  else
    test_ok(batch.add(std::string(shader),std::string(shader),spec,
        {shader=="fused_moe_route_parallel"?e/8u:1u,1,1},
        {{0,x},{1,b},{2,w},{3,error,true},{7,l,true},{8,p},{9,routes,true},
         {10,step},{11,arrivals,true}}));
  test_ok(batch.prepare());
  struct Case {float logit;uint32_t first;};
  const std::array cases{Case{-20,0},Case{-12,0},Case{-8,0},Case{-40,0},
      Case{-60,0},Case{-80,0},Case{-INFINITY,0},Case{-20,32}};
  for (const auto c:cases) {
    for (uint32_t expert=0;expert<e;++expert) {
      const bool selected=expert>=c.first && expert<c.first+top;
      logits[expert]=c.first && !selected?0.f:c.logit;
      bias[expert]=c.first && selected?2.f:0.f;
      router[expert*h]=logits[expert];
    }
    std::ranges::copy(router,w.data<float>());
    std::ranges::copy(logits,l.data<float>());
    std::ranges::copy(bias,b.data<float>());
    std::ranges::copy(bias,boundary_p.data<float>()+8+h+4*h);
    std::fill_n(routes.data<uint32_t>(),2*top,canary);
    test_ok(batch.run());
    // Closed-form reference for eight equal selected sigmoid probabilities:
    // scale / (top + eps*(1+exp(-logit))). It uses double math, no GPU helper,
    // no FP16 floor and no CPU copy of the shader's summation algorithm.
    const double expected=8.0/(8.0+1e-20*(1.0+std::exp(-double(c.logit))));
    for (uint32_t slot=0;slot<top;++slot) {
      const auto actual=routes.data<ModelMoeRoute>()[slot];
      test_require(actual.expert==c.first+slot,"stable selection or bias-selected expert ID changed");
      std::cout<<shader<<" logit="<<c.logit<<" first="<<c.first<<" slot="<<slot
          <<" weight="<<actual.weight<<" expected="<<expected<<'\n';
      test_require(std::isfinite(actual.weight) &&
          (expected==0?actual.weight==0:std::abs(double(actual.weight)-expected)<=2e-5*expected),
          "Inkling routing disagrees with independent additive-epsilon reference");
    }
    test_require(routes.data<uint32_t>()[2*top]==canary && error.data<uint32_t>()[0]==0x80u &&
        error.data<uint32_t>()[1]==canary && arrivals.data<uint32_t>()[1]==canary,
        "normalization corrupted a guard or reported a nonfinite route");
  }
  test_ok(ctx.validation_status());
}
}

int main(int argc,char** argv) {
  using namespace zero;
  constexpr std::array<std::string_view,6> shaders{"inkling_moe_route","inkling_route_top8",
      "inkling_route_top8_pack","fused_moe_route","fused_moe_route_parallel","fused_boundary_route"};
  test_require(argc<=2,"usage: routing_normalization_test [SHADER]");
  auto ctx=test_value(VkDeviceContext::create());
  if (argc==2) {
    const std::string_view selected=argv[1];
    test_require(std::ranges::find(shaders,selected)!=shaders.end(),"unknown routing shader");
    check(ctx,selected);
  } else for (const auto shader:shaders) check(ctx,shader);
}
