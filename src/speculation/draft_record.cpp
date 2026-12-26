// One block of the MTP layer recorded into a batch (draft.cpp sets it up and runs it).
#include "runner/group.hpp"
#include "runner/shared.hpp"
#include "layers/dense.hpp"

#include <algorithm>

namespace zero {
Status Qwen4Ze::record_draft(ZeBatch& batch, bool head, bool chained, const DraftIo& io,bool defer_screen) {
  batch.set_section("mtp block");
  auto& w=*weights_;
  const Shared& s=*s_;
  const auto p="blk."+std::to_string(c_.layers)+".";
  const uint32_t hidden=c_.hidden, wide=hidden*c_.hc_count, d=c_.head_dim;
  const Qwen4ZeHcShape shape{hidden,c_.hc_count,c_.hc_rank,c_.epsilon};
  const auto q5k=[&](const std::string& name, size_t rows, size_t width) {
    return w.packed(name,GgufType::Q5_K,rows,width);
  };
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  // mtp_join_m produces identical embedding halves. Decode each EH weight block once
  // and continue the shared embedding's lane sums with each stream's own residual.
  ZERO_ASSIGN(table,q5k("token_embd.weight",c_.vocab,hidden));
  ZERO_ASSIGN(enorm,w.plain(p+"nextn.enorm.weight",GgufType::F32,1,hidden));
  ZERO_ASSIGN(hnorm,w.plain(p+"nextn.hnorm.weight",GgufType::F32,1,wide));
  ZERO_ASSIGN(eh,q5k(p+"nextn.eh_proj.weight",hidden,2*size_t(hidden)));
  ZERO_CHECK(head_->embed(batch,*io.ids,*table,*s.draft_embedding,hidden,1,c_.vocab));
  ZERO_CHECK(batch.add("mtp_join_m",mtp_join_->kernel,{c_.hc_count,1,1},{128,1,1},
      {*s.draft_embedding,chained?*s.draft_residual:*s.residual,*enorm,*hnorm,*s.joined,u(hidden),ZeArg::f32(c_.epsilon)}));
  for (uint32_t t=0;t<c_.hc_count;t+=8) {
    const uint32_t streams=std::min(8u,c_.hc_count-t);
    const ZeArg out(*s.draft_residual,size_t(t)*hidden*4);
    ZERO_CHECK(batch.add("eh_proj",dense_q5k_->kernel,{(hidden+15)/16,1,1},{128,1,1},
        {ZeArg(*s.joined,size_t(t)*2*hidden*4),*eh,out,out,u(2*hidden),u(hidden),u(hidden),
         u(streams|qwen4_shared_embedding)},t+streams==c_.hc_count));
  }
  const auto connect=[&](const std::string& prefix, auto&& block)->Status {
    ZERO_ASSIGN(norm,w.plain(prefix+"_norm.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(down,q5k(prefix+"_down_inject.weight",c_.hc_rank+c_.hc_count,wide));
    ZERO_ASSIGN(up,q5k(prefix+"_up.weight",wide,c_.hc_rank));
    ZERO_CHECK(hc_->mix(batch,shape,*s.draft_residual,{*norm,Qwen4ZeMatrix::q5k(*down),Qwen4ZeMatrix::q5k(*up)},
        {*s.normed,*s.low,*s.gate,*s.mixed,*s.norms},true));
    ZERO_CHECK(block());
    return hc_->combine(batch,shape,*s.draft_residual,*s.block,*s.low);
  };
  const auto attention=[&]()->Status {
    ZERO_ASSIGN(q,q5k(p+"attn_q.weight",2*d*c_.heads,hidden));
    ZERO_ASSIGN(k,q5k(p+"attn_k.weight",d*c_.kv_heads,hidden));
    ZERO_ASSIGN(v,q5k(p+"attn_v.weight",d*c_.kv_heads,hidden));
    ZERO_ASSIGN(out,q5k(p+"attn_output.weight",hidden,d*c_.heads));
    ZERO_ASSIGN(qn,w.plain(p+"attn_q_norm.weight",GgufType::F32,1,d));
    ZERO_ASSIGN(kn,w.plain(p+"attn_k_norm.weight",GgufType::F32,1,d));
    // The block's own cache, one entry per draft position; reset leaves it, as the trunk's.
    ZERO_ASSIGN(keys,w.state(p+"keys",size_t(positions_)*c_.kv_heads*qwen4_kv_row_bytes(options_.nvfp4_kv)));
    ZERO_ASSIGN(values,w.state(p+"values",size_t(positions_)*c_.kv_heads*qwen4_kv_row_bytes(options_.nvfp4_kv)));
    // Its indexer runs the sparse path every draft: a chained draft is behind the chain's GPU gate already.
    ZERO_ASSIGN(qsa,indexer(p,false));
    return attn_->record(batch,{hidden,c_.heads,c_.kv_heads,c_.rope_dims},*s.mixed,*s.block,
        {Qwen4ZeMatrix::q5k(*q),Qwen4ZeMatrix::q5k(*k),Qwen4ZeMatrix::q5k(*v),Qwen4ZeMatrix::q5k(*out),*qn,*kn},
        {*keys,*values},
        {*s.qg,*s.k,*s.v,*s.q,*s.partials,*s.attended},qsa,*io.step);
  };
  const auto experts=[&]()->Status {
    const size_t rows=size_t(c_.experts)*c_.expert_width;
    ZERO_ASSIGN(router,w.router(p+"ffn_gate_inp.weight",c_.experts,hidden));
    ZERO_ASSIGN(shared_row,w.router(p+"ffn_gate_inp_shexp.weight",1,hidden));
    ZERO_ASSIGN(gate,q5k(p+"ffn_gate_exps.weight",rows,hidden));
    ZERO_ASSIGN(up,q5k(p+"ffn_up_exps.weight",rows,hidden));
    ZERO_ASSIGN(down,q5k(p+"ffn_down_exps.weight",size_t(c_.experts)*hidden,c_.expert_width));
    ZERO_ASSIGN(sg,q5k(p+"ffn_gate_shexp.weight",c_.shared_width,hidden));
    ZERO_ASSIGN(su,q5k(p+"ffn_up_shexp.weight",c_.shared_width,hidden));
    ZERO_ASSIGN(sd,q5k(p+"ffn_down_shexp.weight",hidden,c_.shared_width));
    return moe_->record(batch,{hidden,c_.experts,c_.experts_used,c_.expert_width,c_.shared_width},*s.mixed,
        *s.block,{*router,*shared_row,*gate,*up,*down,Qwen4ZeMatrix::q5k(*sg),Qwen4ZeMatrix::q5k(*su),
         Qwen4ZeMatrix::q5k(*sd),true},
        {*s.logits,*s.routes,*s.gate_sum,*s.e_act,*s.outputs,*s.s_gate,*s.s_up,*s.s_act,*s.shared},*io.step);
  };
  ZERO_CHECK(connect(p+"hc_attn",attention));
  ZERO_CHECK(connect(p+"hc_ffn",experts));
  if (!head) return {};
  // The block's head mixer (no inject rows), the trunk's output matrix and the greedy choice, into the draft's
  // own logits and state so the trunk's selected token stays. With the screen, only the rows it ranks near
  // its best are scored.
  ZERO_ASSIGN(norm,w.plain(p+"nextn.hc_head_norm.weight",GgufType::F32,1,wide));
  ZERO_ASSIGN(down,q5k(p+"nextn.hc_head_down.weight",c_.hc_rank,wide));
  ZERO_ASSIGN(up,q5k(p+"nextn.hc_head_up.weight",wide,c_.hc_rank));
  if (screen_) {
    ZERO_CHECK(hc_->mix(batch,shape,*s.draft_residual,{*norm,Qwen4ZeMatrix::q5k(*down),Qwen4ZeMatrix::q5k(*up)},
        {*s.normed,*s.low,*s.gate,*s.mixed,*s.norms},false));
    if (defer_screen) return screen_->pack(batch,*s.mixed);
    return screen_->record(batch,{*s.mixed,*s.output,*s.draft_logits,*io.state});
  }
  return head_->record(batch,*hc_,shape,*s.draft_residual,{*norm,Qwen4ZeMatrix::q5k(*down),Qwen4ZeMatrix::q5k(*up)},
      {*s.normed,*s.low,*s.gate,*s.mixed,*s.norms},{*s.output,*s.draft_logits,*s.draft_partials,*io.state},
      c_.vocab);
}
}
