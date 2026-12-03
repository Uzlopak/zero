#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include "specialization_ids.hpp"
#include <bit>
#include <array>
#include <cmath>

namespace zero {
namespace {
void check_routing_counter_wrap(VkDeviceContext& ctx) {
  constexpr uint32_t h=64,e=24,i=64,top=2;
  const ModelMoeSpec spec{h,i,e,top,1,1,1};
  const std::vector<uint8_t> gate(size_t(e)*2*i*(h/64)*36),down(size_t(e)*h*(i/64)*36);
  const std::vector<float> ones(e,1.f),router(size_t(e)*h,0.f);
  std::vector<float> bias(e);for(uint32_t expert=0;expert<e;++expert)bias[expert]=float(expert)*0.01f;
  auto weights=test_value(ModelMoeWeights::create(ctx,spec,{gate,down,router,bias,ones,ones}));
  auto scratch=test_value(ModelMoeScratch::create(ctx,spec));
  auto input=test_value(kernel_upload<float>(ctx,std::vector<float>(h,0.f)));
  auto output=test_value(kernel_buffer(ctx,h*sizeof(float)));
  auto recorded=test_value(KernelBatch::create(ctx));test_ok(weights.record(recorded,input,output,scratch));
  test_ok(recorded.prepare());
  const auto& dispatch=test_value(recorded.recorded_graph())->dispatches.front();
  // Reject the unsafe launch before running any wrapping-counter dispatch.
  test_require(dispatch.shader=="fused_moe_route_parallel" && dispatch.grid[0]==4,
      "24-expert routing needs a power-of-two arrival grid");
  auto rb=test_value(kernel_upload<float>(ctx,router)),bb=test_value(kernel_upload<float>(ctx,bias));
  auto logits=test_value(kernel_buffer(ctx,e*sizeof(float)));
  auto params=test_value(kernel_upload<float>(ctx,std::array{1.f,1.f,1.f}));
  auto active=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  auto arrival=test_value(kernel_upload<uint32_t>(ctx,std::array{UINT32_MAX-3u}));
  // Keep the advertised route count exact; a separate trailing guard descriptor
  // is unnecessary here because the shader derives top from its buffer length.
  auto exact_routes=test_value(kernel_buffer(ctx,top*sizeof(ModelMoeRoute)));
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(batch.add("routing wrap","fused_moe_route_parallel",{1,h,i,e,0},dispatch.grid,
      {{0,input},{1,bb},{2,rb},{3,bb},{7,logits,true},{8,params},{9,exact_routes,true},{10,active},{11,arrival,true}}));
  for(uint32_t round=0;round<3;++round) {
    auto* out=exact_routes.data<ModelMoeRoute>();for(uint32_t slot=0;slot<top;++slot)out[slot]={UINT32_MAX,-1.f};
    test_ok(batch.run());
    test_require(arrival.data<uint32_t>()[0]==round*4u,"arrival counter did not wrap in complete replay epochs");
    for(uint32_t slot=0;slot<top;++slot)test_require(out[slot].expert==e-1-slot && std::abs(out[slot].weight-0.5f)<1e-6f,
        "routing did not publish exactly one correct top-k after counter wrap");
  }
}
}
void check_model_router_storage(VkDeviceContext& ctx) {
  check_routing_counter_wrap(ctx);
  constexpr uint32_t h=2304, e=128, intermediate=64;
  const ModelMoeSpec spec{h,intermediate,e,8,1,1,1};
  const std::vector<uint8_t> gate(size_t(e)*2*intermediate*(h/64)*36), down(size_t(e)*h*(intermediate/64)*36);
  const std::vector<float> ones(e,1.f);
  std::vector<float> router(size_t(e)*h,0.25f);
  for (bool exact : {true,false}) {
    if (!exact) router.back()=std::bit_cast<float>(std::bit_cast<uint32_t>(router.back())|1u);
    auto weights=test_value(ModelMoeWeights::create(ctx,spec,{gate,down,router,ones,ones,ones}));
    for (uint32_t top : {8u,2u}) {
      auto draft=spec;
      draft.top=top;
      auto scratch=test_value(ModelMoeScratch::create(ctx,draft));
      const auto view=test_value(weights.routing(scratch,nullptr));
      const bool packed=exact && ctx.xmx_anv_accumulator_layout() &&
          ctx.subgroup_support().max_workgroup_subgroups>=INKLING_ROUTER_LOCAL_SIZE/8 &&
          (ctx.subgroup_support().operations & VK_SUBGROUP_FEATURE_SHUFFLE_BIT) &&
          (ctx.subgroup_support().operations & VK_SUBGROUP_FEATURE_BALLOT_BIT) &&
          (ctx.subgroup_support().operations & VK_SUBGROUP_FEATURE_VOTE_BIT) &&
          require_kernel_subgroup(ctx.subgroup_support(),8,true);
      test_require(view.router_bf16==packed && view.router->size()==router.size()*(packed?2u:4u),
          "incorrect shared router weight representation");
      if (!packed)
        test_require(view.router->data<uint32_t>()[router.size()-1]==std::bit_cast<uint32_t>(router.back()),
            "inexact router lost its last coefficient");
      auto input=test_value(kernel_buffer(ctx,h*sizeof(float)));
      auto output=test_value(kernel_buffer(ctx,h*sizeof(float)));
      auto batch=test_value(KernelBatch::create(ctx));
      test_ok(weights.record(batch,input,output,scratch));
      test_ok(batch.prepare());
      const auto& dispatches=test_value(batch.recorded_graph())->dispatches;
      test_require(dispatches.size()>=2 && dispatches[0].shader==(packed?"inkling_router_bf16":"fused_moe_route_parallel"),
          "incorrect router projection dispatch");
      if (packed)
        test_require(dispatches[1].shader==(top==8?"inkling_route_top8":"inkling_moe_route") &&
            dispatches[0].subgroup==8 && dispatches[1].subgroup==8,"incorrect SIMD8 top-k dispatch");
    }
  }
}
}
