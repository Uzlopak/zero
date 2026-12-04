#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "specialization_ids.hpp"

namespace zero {
Status ModelMoeWeights::record_window_down(KernelBatch& batch,const Buffer& output,ModelMoeScratch& scratch,
    const Buffer& active,const Buffer& packed,const Buffer& flags,const ModelMoeEpilogue& epilogue) const {
  const auto& s=spec_;
  const uint32_t rows=scratch.batch_,config=epilogue.tap_count|(epilogue.ring_frames<<INKLING_DOWN_EPILOGUE_SHIFT);
  PipelineSpec spec{rows,s.hidden,s.intermediate,config,0};
  // Both producers publish routing-order Partials and contribute completion
  // units for 64 channels. The elected terminal WG owns every row's stateful
  // tail; no extra finish dispatch or cross-WG polling is needed.
  ZERO_CHECK(batch.add("xmx down and finish","inkling_moe_xmx_down_finish",spec,{},
      {{0,active},{1,down_.binding(0)},{5,scratch.workspace_->partials,true},{6,packed},
       {7,scratch.jobs_},{8,output,true},{9,scratch.routes_},{10,flags},{11,down_scale_},
       {12,scratch.window_tickets_,true},{13,*epilogue.state,true},{14,*epilogue.residual},{15,*epilogue.taps}},
      0,&scratch.xmx_launch_,sizeof(VkDispatchIndirectCommand)));
  spec.weight_format=down_.specialization|INKLING_MOE_FALLBACK;
  return batch.add("Down FP32 repair and finish","inkling_moe_down_finish",spec,
      {s.hidden/8,rows*scratch.spec_.top,1},
      {{0,active},{1,down_.binding(0)},{2,down_.binding(1)},{3,down_.binding(2)},{4,down_.binding(3)},
       {5,scratch.workspace_->partials,true},{6,scratch.workspace_->gate_output},{7,scratch.down_fallback_},
       {8,output,true},{9,scratch.routes_},{10,active},{11,down_scale_},{12,scratch.window_tickets_,true},
       {13,*epilogue.state,true},{14,*epilogue.residual},{15,*epilogue.taps}},
      down_.expert_bytes*rows*scratch.spec_.top,&scratch.down_fallback_,0,
      {.moe_top_k=scratch.spec_.top,.moe_experts=s.experts});
}
}
