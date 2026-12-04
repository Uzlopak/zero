#include "model_moe.hpp"
#include "model_weights.hpp"
#include "specialization_ids.hpp"
#include <bit>

namespace zero {
bool ModelMoeWeights::decode_xmx_enabled(const ModelMoeScratch& scratch) const {
  return scratch.batch_==1 && scratch.decode_xmx_splits_ && !q8_ && packed_simd8_ &&
      xmx_layout_ && spec_.hidden==2304 && spec_.intermediate==1152 && scratch.spec_.top==8 &&
      gate_up_.specialization==INKLING_MOE_PACKED;
}
Status ModelMoeWeights::prepare_router(VkDeviceContext& ctx, std::span<const float> values) {
  constexpr auto ops=VK_SUBGROUP_FEATURE_SHUFFLE_BIT|VK_SUBGROUP_FEATURE_BALLOT_BIT|VK_SUBGROUP_FEATURE_VOTE_BIT;
  if (ctx.xmx_anv_accumulator_layout() && (ctx.subgroup_support().operations&ops)==ops &&
      ctx.subgroup_support().max_workgroup_subgroups>=INKLING_ROUTER_LOCAL_SIZE/8 &&
      spec_.hidden==2304 && spec_.experts==128 && require_kernel_subgroup(ctx.subgroup_support(),8,true)) {
    ZERO_ASSIGN(packed,pack_exact_bf16(ctx,values));
    if (packed) {
      router_=std::move(*packed);
      router_bf16_=true;
      return {};
    }
  }
  ZERO_ASSIGN(full,kernel_upload(ctx,values)); router_=std::move(full);
  return {};
}

Status ModelMoeWeights::record_router(KernelBatch& batch,const Buffer& input,ModelMoeScratch& scratch,
                                      const Buffer& active,const Buffer* error) const {
  const uint32_t rows=scratch.batch_, experts=spec_.experts;
  const PipelineSpec spec{rows,spec_.hidden,spec_.intermediate,experts,uint32_t(error!=nullptr)};
  const Buffer& flag=error?*error:bias_;
  const uint64_t projection_bytes=uint64_t(rows)*(uint64_t(spec_.hidden)*sizeof(float)+router_.size());
  if (router_bf16_) {
    constexpr uint32_t per_group=INKLING_ROUTER_LOCAL_SIZE/8;
    ZERO_CHECK(batch.add("moe router","inkling_router_bf16",spec,{experts/per_group,rows,1},
        {{0,input},{2,router_},{7,scratch.logits_,true},{10,active}},
        projection_bytes+scratch.logits_.size()));
    // KernelBatch publishes all logits before selection. Drafts that choose fewer
    // experts consume the same projection with the generic top-k selector.
    if (decode_xmx_enabled(scratch) && scratch.decode_route_pack_)
      return batch.add("moe route and activation pack","inkling_route_top8_pack",spec,{1,1,1},
          {{0,flag,error!=nullptr},{1,bias_},{6,input},{7,scratch.logits_},{8,params_},
           {9,scratch.routes_,true},{10,active},{11,scratch.workspace_->input,true},
           {12,scratch.invalid_input_,true}},
          scratch.logits_.size()+bias_.size()+scratch.routes_.size()+input.size());
    return batch.add("moe route",scratch.spec_.top==8?"inkling_route_top8":"inkling_moe_route",spec,{rows,1,1},
        {{0,flag,error!=nullptr},{1,bias_},{7,scratch.logits_},{8,params_},{9,scratch.routes_,true},{10,active}},
        scratch.logits_.size()+bias_.size()+scratch.routes_.size());
  }
  // The monotonic uint32 arrival count wraps modulo 2^32. A power-of-two
  // grid divides that period, preserving exactly one last arrival per replay.
  // Padded groups skip expert loads but still join publication and arrival.
  const uint32_t groups=std::bit_ceil((experts+7)/8);
  return batch.add("moe router+route","fused_moe_route_parallel",spec,{groups,rows,1},
      {{0,input},{1,bias_},{2,router_},{3,flag,error!=nullptr},{7,scratch.logits_,true},
       {8,params_},{9,scratch.routes_,true},{10,active},{11,scratch.routing_arrivals_,true}},
      projection_bytes+bias_.size());
}

Result<ModelMoeRouting> ModelMoeWeights::routing(ModelMoeScratch& scratch, const Buffer* error) const {
  const auto& t=scratch.spec_;
  if (scratch.batch_!=1 || t.hidden!=spec_.hidden || t.intermediate!=spec_.intermediate ||
      t.experts!=spec_.experts || (error && (!error->handle() || error->size()<4)))
    return failure("invalid fused boundary routing scratch or error word");
  auto spec=spec_;
  spec.top=t.top;
  return ModelMoeRouting{spec,&router_,&bias_,&params_,&scratch.logits_,&scratch.routes_,error,router_bf16_};
}
}
