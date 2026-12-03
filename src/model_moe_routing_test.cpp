#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include "specialization_ids.hpp"
#include <bit>

namespace zero {
void check_model_router_storage(VkDeviceContext& ctx) {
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
