#include "qwen-vl/tower.hpp"
#include "qwen-vl/block.hpp"
#include "qwen-vl/attention.hpp"
#include "qwen-vl/attention_interleaved.hpp"
#include "qwen-vl/attn_projection_packed.hpp"
#include "qwen-vl/mlp.hpp"
#include <functional>
#include <string>
namespace zero::vl {
Result<Tower> Tower::create(ZeContext& ctx,const ProjectorWeights& weights,TowerKernels kernels,size_t max_recordings) {
  if(!max_recordings || max_recordings>4) return failure("tower recording limit must be 1..4");
  Tower tower(ctx,kernels,max_recordings);
  for(uint32_t i=0;i<ProjectorConfig::layers;++i) {
    auto& l=tower.layers_[i]; const std::string base="v.blk."+std::to_string(i)+'.';
    const auto get=[&](const char* suffix,size_t bytes)->Result<const ZeBuffer*> {
      const auto* tensor=weights.find(base+suffix);
      if(!tensor || tensor->allocation_context()!=ctx.context() || tensor->size()<bytes || uintptr_t(tensor->mapped())%4)
        return failure("missing or invalid tower weight "+base+suffix,ErrorCode::validation);
      return tensor;
    };
    ZERO_ASSIGN(ln1w,get("ln1.weight",1152*4)); l.ln1_weight=ln1w;
    ZERO_ASSIGN(ln1b,get("ln1.bias",1152*4)); l.ln1_bias=ln1b;
    ZERO_ASSIGN(qkvw,get("attn_qkv.weight",size_t(1152)*3456*2)); l.qkv_weight=qkvw;
    ZERO_ASSIGN(qkvb,get("attn_qkv.bias",3456*4)); l.qkv_bias=qkvb;
    ZERO_ASSIGN(attnw,get("attn_out.weight",size_t(1152)*1152*2)); l.attn_weight=attnw;
    ZERO_ASSIGN(attnb,get("attn_out.bias",1152*4)); l.attn_bias=attnb;
    ZERO_ASSIGN(ln2w,get("ln2.weight",1152*4)); l.ln2_weight=ln2w;
    ZERO_ASSIGN(ln2b,get("ln2.bias",1152*4)); l.ln2_bias=ln2b;
    ZERO_ASSIGN(upw,get("ffn_up.weight",size_t(1152)*4304*2)); l.up_weight=upw;
    ZERO_ASSIGN(upb,get("ffn_up.bias",4304*4)); l.up_bias=upb;
    ZERO_ASSIGN(downw,get("ffn_down.weight",size_t(4304)*1152*2)); l.down_weight=downw;
    ZERO_ASSIGN(downb,get("ffn_down.bias",1152*4)); l.down_bias=downb;
  }
  return tower;
}
size_t Tower::retained_bytes() const {
  return input_.size()+attention_.size()+post_attention_.size()+output_.size()+scratch_f32_.size()+scratch_f16_.size();
}
Status Tower::ensure(uint32_t rows) {
  if(rows<=capacity_rows_) return {};
  // Invalidate before any backing allocation is released or replaced.
  recordings_.clear(); output_view_=ZeBuffer{}; qkv_=ZeBuffer{}; packed_=ZeBuffer{};
  input_=ZeBuffer{}; attention_=ZeBuffer{}; post_attention_=ZeBuffer{}; output_=ZeBuffer{};
  scratch_f32_=ZeBuffer{}; scratch_f16_=ZeBuffer{}; capacity_rows_=0;
  const size_t row_bytes=size_t(rows)*1152*4;
  ZERO_ASSIGN(input,ZeBuffer::create(ctx_,row_bytes,ZeMemory::device_unfilled));
  ZERO_ASSIGN(plan,plan_tower({rows/4,1},kernels_.mlp_up.info().name=="vl_mlp_up_fused",
                              kernels_.attention.info().name=="vl_attention_packed_out"));
  ZERO_ASSIGN(attention,ZeBuffer::create(ctx_,size_t(plan.attention_output_bytes),ZeMemory::device_unfilled));
  ZERO_ASSIGN(post,ZeBuffer::create(ctx_,row_bytes,ZeMemory::device_unfilled));
  ZERO_ASSIGN(output,ZeBuffer::create(ctx_,row_bytes,ZeMemory::device_unfilled));
  ZERO_ASSIGN(f32,ZeBuffer::create(ctx_,size_t(plan.shared_f32_bytes),ZeMemory::device_unfilled));
  ZERO_ASSIGN(f16,ZeBuffer::create(ctx_,size_t(plan.shared_f16_bytes),ZeMemory::device_unfilled));
  ZERO_ASSIGN(qkv,ZeBuffer::view(f32,0,size_t(rows)*3456*4));
  ZERO_ASSIGN(packed,ZeBuffer::view(f16,0,size_t(rows)*1152*2));
  input_=std::move(input); attention_=std::move(attention); post_attention_=std::move(post); output_=std::move(output);
  scratch_f32_=std::move(f32); scratch_f16_=std::move(f16); qkv_=std::move(qkv); packed_=std::move(packed); capacity_rows_=rows;
  return {};
}
Result<ZeBatch> Tower::record(VisionGrid grid) {
  // Reserve for both attention dispatches and the four-dispatch MLP variant.
  ZERO_ASSIGN(batch,ZeBatch::create(ctx_,ProjectorConfig::layers*11));
  const bool small=uint64_t(grid.width)*grid.height*4<32;
  const bool direct=!small && kernels_.attention.info().name=="vl_attention_packed_out";
  const auto& rope=!small && kernels_.attention_interleave && kernels_.attention_interleave->info().name=="vl_rope_interleave"
      ? *kernels_.attention_interleave : kernels_.rope;
  const ZeBuffer* residual=&input_;
  for(uint32_t i=0;i<ProjectorConfig::layers;++i) {
    const auto& l=layers_[i];
    batch.set_section("vision.block."+std::to_string(i));
    ZERO_CHECK(record_block_input(ctx_,batch,kernels_.norm_pack,kernels_.qkv,rope,grid,*residual,
      *l.ln1_weight,*l.ln1_bias,*l.qkv_weight,*l.qkv_bias,packed_,qkv_));
    if(small) {
      if(!kernels_.attention_small) return failure("small grid needs the small attention kernel",ErrorCode::validation);
      const auto& unused=kernels_.attention_interleave?*kernels_.attention_interleave:kernels_.attention;
      ZERO_CHECK(record_attention_interleaved(ctx_,batch,unused,*kernels_.attention_small,grid,qkv_,scratch_f16_,attention_));
    } else if(kernels_.attention_interleave) {
      ZERO_CHECK(record_attention_interleaved(ctx_,batch,*kernels_.attention_interleave,kernels_.attention,grid,qkv_,scratch_f16_,attention_));
    } else {
      ZERO_CHECK(record_attention(ctx_,batch,kernels_.attention,grid,qkv_,attention_));
    }
    ZERO_CHECK(record_attn_projection_packed(ctx_,batch,kernels_.attention_pack,kernels_.attention_projection,grid,
      attention_,*l.attn_weight,*l.attn_bias,*residual,packed_,post_attention_,2,direct));
    ZERO_CHECK(record_mlp(ctx_,batch,grid,{kernels_.norm_pack,kernels_.mlp_up,kernels_.mlp_gelu_pack,kernels_.mlp_down},
      {*l.ln2_weight,*l.ln2_bias,*l.up_weight,*l.up_bias,*l.down_weight,*l.down_bias},
      post_attention_,scratch_f32_,scratch_f16_,output_));
    residual=&output_;
  }
  ZERO_CHECK(batch.prepare()); return batch;
}
Result<const ZeBuffer*> Tower::run(VisionGrid grid,const ZeBuffer& input,bool reuse) {
  ZERO_ASSIGN(plan,plan_tower(grid));
  if(input.allocation_context()!=ctx_.context() || uintptr_t(input.mapped())%4 || input.size()<plan.input_bytes)
    return failure("invalid tower input buffer");
  const std::less<const uint8_t*> before; const auto* source=input.data<uint8_t>();
  for(const ZeBuffer* internal:{&input_,&attention_,&post_attention_,&output_,&scratch_f32_,&scratch_f16_}) {
    if(!internal->mapped()) continue;
    const auto* p=internal->data<uint8_t>();
    if(before(source,p+internal->size()) && before(p,source+input.size())) return failure("tower input overlaps internal workspace");
  }
  ZERO_CHECK(ensure(plan.rows));
  ZERO_CHECK(ctx_.copy(input_.mapped(),input.mapped(),size_t(plan.input_bytes)));
  if(reuse) {
    auto* cached=recordings_.find(grid);
    if(!cached) {
      ZERO_ASSIGN(batch,record(grid)); ZERO_CHECK(recordings_.insert(grid,std::move(batch)));
      cached=recordings_.find(grid);
      if(!cached) return failure("tower recording missing after insert",ErrorCode::internal);
    }
    ZERO_CHECK(cached->run(DispatchTrace::current()!=nullptr));
  } else {
    ZERO_ASSIGN(batch,record(grid)); ZERO_CHECK(batch.run(DispatchTrace::current()!=nullptr));
  }
  ZERO_ASSIGN(view,ZeBuffer::view(output_,0,size_t(plan.residual_bytes)));
  output_view_=std::move(view); return &output_view_;
}
}
