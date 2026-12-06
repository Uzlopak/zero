// Graphs of the draft block, which follows the trunk. Pairing follows llama.cpp's driver: draft position p
// takes token p and the trunk's hidden row p-1. Counterpart of qwen35_gpu_draft_record.cpp.
#include "qwen35_ze.hpp"
#include "qwen35_step.hpp"
#include "specialization_ids.hpp"

#include <algorithm>

namespace zero {
Status Qwen35Ze::draft_pass(Graph& g, const std::string& name, uint32_t mode, uint32_t groups, const DraftArgs& a) {
  const auto p="blk."+std::to_string(c_.blocks)+".";
  ZERO_ASSIGN(table,matrix("token_embd.weight",c_.hidden,c_.vocab));
  ZERO_ASSIGN(enorm,floats(p+"nextn.enorm.weight",c_.hidden));
  ZERO_ASSIGN(hnorm,floats(p+"nextn.hnorm.weight",c_.hidden));
  ZERO_ASSIGN(carry,state("draft.state",c_.hidden));
  const ZeBuffer& unused=*carry;
  return g.batch->add(name,k_.draft,{groups,1,1},{128,1,1},
      {a.ids?*a.ids:unused,*table.payload,*table.scales,a.joined?*a.joined:unused,*enorm,*hnorm,*carry,
       a.rows?*a.rows:unused,a.result?*a.result:unused,a.commit?*a.commit:unused,a.step?*a.step:*g.step,
       a.redo?*a.redo:unused,ZeArg::u32(c_.hidden),ZeArg::u32(c_.vocab),ZeArg::u32(a.extra),ZeArg::u32(a.flags),ZeArg::u32(mode)});
}

// The block predicts the next token from a joined token and state row, with its own attention cache.
// Its output rows are the state for the following step.
Status Qwen35Ze::append_draft(Graph& g, bool head) {
  const auto p="blk."+std::to_string(c_.blocks)+".";
  const size_t rows=size_t(g.width)*c_.hidden;
  ZERO_ASSIGN(stream,zeros(rows)); g.stream=stream;
  ZERO_ASSIGN(x,zeros(rows));
  ZERO_ASSIGN(mixed,zeros(rows));
  ZERO_ASSIGN(hidden,zeros(rows)); g.hidden=hidden;
  ZERO_ASSIGN(project,matrix(p+"nextn.eh_proj.weight",2*c_.hidden,c_.hidden));
  ZERO_CHECK(dense(g,*g.joined,{{p+"eh_proj",project,stream}}));
  ZERO_CHECK(record_norm(g,p+"attn_norm.weight",nullptr,*x));
  ZERO_CHECK(record_attention(g,p,*x,*mixed));
  ZERO_CHECK(record_norm(g,p+"post_attention_norm.weight",mixed,*x));
  ZERO_CHECK(record_feed_forward(g,p,*x,*mixed));
  ZERO_CHECK(record_norm(g,p+"nextn.shared_head_norm.weight",mixed,*hidden));
  if (!head) return {};
  if (g.width!=1) return failure("the draft head takes one row");
  ZERO_ASSIGN(output,matrix(c_.output_weight,c_.hidden,c_.vocab));
  ZERO_ASSIGN(logits,zeros(c_.vocab)); g.logits=logits;
  return g.batch->add("draft lm_head",k_.dense,{(output.n+15)/16,1,1},{128,1,1},
      {*hidden,*output.payload,*output.scales,*logits,ZeArg::u32(output.k),ZeArg::u32(output.n)});
}

// After a trunk graph: join its rows with the carried state, run the draft block over them and
// keep the last trunk row as the next carry. The trunk's id list has no header, hence the extra of -3.
Status Qwen35Ze::append_follow(Graph& trunk) {
  Graph g;
  g.width=trunk.width; g.batch=trunk.batch; g.step=trunk.step;
  ZERO_ASSIGN(joined,zeros(size_t(g.width)*2*c_.hidden)); g.joined=joined;
  ZERO_CHECK(draft_pass(g,"draft join",0,g.width,{trunk.ids,joined,trunk.hidden,nullptr,nullptr,trunk.step,nullptr,uint32_t(-3),0}));
  ZERO_CHECK(append_draft(g,false));
  return draft_pass(g,"draft carry",2,(c_.hidden+127)/128,{nullptr,nullptr,trunk.hidden,nullptr,nullptr,trunk.step,nullptr,1,0});
}

// Draft stopping: after each proposal the GPU computes its probability and clears the next step's
// launch arguments when it falls below the minimum. Modes of draft_gate: 0 sums a tile, 1 decides, 2 finishes.
// `draft` counts from 1; the last decision writes arguments nothing reads.
Status Qwen35Ze::append_gate(Graph& g, uint32_t draft, const ZeBuffer& proposal, uint32_t mode) {
  const uint32_t tiles=(c_.vocab+1023)/1024;
  const char* names[]={"draft probability","draft decide next","draft finish"};
  const ZeGate& next=gates_[std::min<size_t>(draft,gates_.size()-1)];
  return g.batch->add(names[mode],k_.draft_gate,{mode?1:tiles,1,1},{128,1,1},
      {g.screen?*g.screen:*g.logits,*g.logits,proposal,*gate_partials_,*gate_state_,next.args,next.grids,*verify_.step,*verify_.ids,
       ZeArg::u32(draft),ZeArg::u32(c_.vocab),ZeArg::u32(mode)});
}
}
