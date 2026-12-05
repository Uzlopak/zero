// Graphs of the draft block, which follows the trunk, and of the drafting step.
// Pairing follows llama.cpp's driver: draft position p takes token p and the
// trunk's hidden row p-1.
#include "qwen35_gpu.hpp"
#include "qwen35_step.hpp"
#include "specialization_ids.hpp"

namespace zero {
// The block predicts the next token from a joined token and state row, with its
// own attention cache. Its output rows are the state for the following step.
Status Qwen35Gpu::append_draft(Graph& g, bool head) {
  const auto p="blk."+std::to_string(c_.blocks)+".";
  const size_t rows=size_t(g.width)*c_.hidden;
  ZERO_ASSIGN(stream,zeros(rows)); g.stream=stream;
  ZERO_ASSIGN(x,zeros(rows));
  ZERO_ASSIGN(mixed,zeros(rows));
  ZERO_ASSIGN(hidden,zeros(rows)); g.hidden=hidden;
  ZERO_ASSIGN(project,matrix(p+"nextn.eh_proj.weight",2*c_.hidden,c_.hidden));
  ZERO_CHECK(g.batch->set_scope({"draft block"}));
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
  return g.batch->add("draft lm_head","dense_proj",{1,output.k,output.n,1,uint32_t(GgufType::Q8_0)},
      {(output.n+7)/8,1,1},{{0,*hidden},{1,*output.payload},{2,*output.scales},{3,*logits,true}});
}

// Greedy token of each live row (g.step's token count) of `logits`.
Status Qwen35Gpu::append_argmax(Graph& g, const Buffer& logits, uint32_t rows, const Buffer& partials,
    const Buffer& result) {
  const uint32_t visible=options_.visible?std::min(options_.visible,c_.vocab):c_.vocab;
  const uint32_t tiles=(visible+INKLING_GREEDY_CHUNK-1)/INKLING_GREEDY_CHUNK;
  ZERO_CHECK(g.batch->add("argmax partials","inkling_greedy",{rows,c_.vocab,visible,1,0},{tiles,rows,1},
      {{0,logits},{1,partials,true},{10,*g.step}}));
  return g.batch->add("argmax merge","inkling_greedy",{rows,c_.vocab,visible,1,1},{1,rows,1},
      {{1,partials},{2,result,true},{10,*g.step}});
}

Status Qwen35Gpu::append_follow(Graph& trunk) {
  ZERO_ASSIGN(table,matrix("token_embd.weight",c_.hidden,c_.vocab));
  const auto p="blk."+std::to_string(c_.blocks)+".";
  ZERO_ASSIGN(enorm,floats(p+"nextn.enorm.weight",c_.hidden));
  ZERO_ASSIGN(hnorm,floats(p+"nextn.hnorm.weight",c_.hidden));
  ZERO_ASSIGN(carry,state("draft.state",c_.hidden));
  Graph g;
  g.width=trunk.width; g.batch=trunk.batch; g.step=trunk.step;
  ZERO_ASSIGN(joined,zeros(size_t(g.width)*2*c_.hidden)); g.joined=joined;
  ZERO_CHECK(g.batch->add("draft join","qwen35_draft",{g.width,c_.hidden,c_.vocab,1,0},{g.width,1,1},
      {{0,*trunk.ids},{1,*table.payload},{2,*table.scales},{3,*joined,true},{4,*enorm},{5,*hnorm},
       {6,*carry},{7,*trunk.hidden},{10,*g.step}}));
  ZERO_CHECK(append_draft(g,false));
  return g.batch->add("draft carry","qwen35_draft",{1,c_.hidden,c_.vocab,1,2},{(c_.hidden+127)/128,1,1},
      {{6,*carry,true},{7,*trunk.hidden},{10,*g.step}});
}

Status Qwen35Gpu::record_drafting() {
  ZERO_ASSIGN(table,matrix("token_embd.weight",c_.hidden,c_.vocab));
  const auto p="blk."+std::to_string(c_.blocks)+".";
  ZERO_ASSIGN(enorm,floats(p+"nextn.enorm.weight",c_.hidden));
  ZERO_ASSIGN(hnorm,floats(p+"nextn.hnorm.weight",c_.hidden));
  ZERO_ASSIGN(carry,state("draft.state",c_.hidden));
  const uint32_t visible=options_.visible?std::min(options_.visible,c_.vocab):c_.vocab;
  const uint32_t tiles=(visible+INKLING_GREEDY_CHUNK-1)/INKLING_GREEDY_CHUNK;
  // Probe: one draft step from the carried row, with logits.
  ZERO_CHECK(open(probe_,1,64));
  ZERO_ASSIGN(probe_ids,zeros(8)); probe_.ids=probe_ids;
  ZERO_ASSIGN(probe_joined,zeros(size_t(2)*c_.hidden)); probe_.joined=probe_joined;
  ZERO_CHECK(probe_.batch->add("draft join","qwen35_draft",{1,c_.hidden,c_.vocab,1,0},{1,1,1},
      {{0,*probe_ids},{1,*table.payload},{2,*table.scales},{3,*probe_joined,true},{4,*enorm},{5,*hnorm},
       {6,*carry},{7,*carry},{10,*probe_.step}}));
  ZERO_CHECK(append_draft(probe_,true));
  ZERO_CHECK(close(probe_));
  // The step: `draft` proposals, a trunk check of pending + proposals, the
  // decision, the commit and the draft block's redo over accepted tokens.
  const uint32_t limit=options_.draft, width=(limit+4)/4*4, redo_width=(limit+3)/4*4;
  verify_.deferred=verify_.every_row=verify_.exact=true;
  ZERO_CHECK(open(verify_,width,48*c_.blocks+2*c_.blocks+(limit+1)*64+32));
  // The check's ID list is also where proposals are written and read back.
  ZERO_ASSIGN(ids,zeros(4+(width+3)/4*4)); verify_.ids=ids;
  ZERO_ASSIGN(proposal,zeros(1));
  ZERO_ASSIGN(partials,zeros(size_t(tiles)*2));
  if (options_.screen) ZERO_CHECK(record_screen());
  const bool stops=options_.draft_p_min>0.f;
  if (stops) {
    ZERO_ASSIGN(state,zeros(sizeof(Qwen35DraftGate)/4));
    ZERO_ASSIGN(sums,zeros((visible+1023)/1024));
    gate_state_=state; gate_partials_=sums;
    auto& limits=*state->data<Qwen35DraftGate>();
    limits.p_min=options_.draft_p_min; limits.n_min=options_.draft_min;
    // One past the last step takes the arguments of the final decision.
    for (uint32_t i=0;i<=limit;++i) {
      ZERO_ASSIGN(gate,KernelGate::create(*ctx_));
      gates_.push_back(std::move(gate));
    }
  }
  chain_.resize(limit);
  const Buffer* previous=nullptr;
  for (uint32_t i=0;i<limit;++i) {
    Graph& g=chain_[i];
    g.width=1; g.batch=verify_.batch;
    // The first step always runs.
    if (stops && i) g.batch->set_gate(&gates_[i]);
    ZERO_ASSIGN(step,zeros(4)); g.step=step;
    ZERO_ASSIGN(joined,zeros(size_t(2)*c_.hidden)); g.joined=joined;
    // The first step reads the real carried row; later ones the previous draft's.
    ZERO_CHECK(g.batch->add("draft join","qwen35_draft",{1,c_.hidden,c_.vocab,i+1,i?4u:0u},{1,1,1},
        {{0,*ids},{1,*table.payload},{2,*table.scales},{3,*joined,true},{4,*enorm},{5,*hnorm},
         {6,*carry},{7,previous?*previous:*carry},{10,*step}}));
    ZERO_CHECK(append_draft(g,!options_.screen));
    if (options_.screen) ZERO_CHECK(append_screened_argmax(g,*partials,*proposal));
    else ZERO_CHECK(append_argmax(g,*g.logits,1,*partials,*proposal));
    ZERO_CHECK(g.batch->add("draft store","qwen35_draft",{1,c_.hidden,c_.vocab,i+2,1},{1,1,1},
        {{0,*ids,true},{8,*proposal}}));
    if (stops) {
      ZERO_CHECK(append_gate(g,i+1,*proposal,0));
      g.batch->set_gate(nullptr);
      ZERO_CHECK(append_gate(g,i+1,*proposal,1));
    }
    previous=g.hidden;
  }
  if (stops) ZERO_CHECK(append_gate(chain_.back(),limit,*proposal,2));
  ZERO_CHECK(record(verify_,width));
  ZERO_ASSIGN(checked,zeros(width)); checked_=checked;
  ZERO_ASSIGN(check_partials,zeros(size_t(width)*tiles*2));
  // Every checked row is selected with its own draw, as a plain step would.
  ZERO_ASSIGN(best,zeros(width));
  ZERO_CHECK(append_argmax(verify_,*verify_.logits,width,*check_partials,*best));
  ZERO_ASSIGN(draws,zeros(size_t(limit+1)*sizeof(SampleParams)/4)); check_draws_=draws;
  check_samplers_.reserve(limit+1);
  for (uint32_t row=0;row<=limit;++row) {
    ZERO_ASSIGN(sampler,GpuSampler::create(*ctx_,visible));
    check_samplers_.push_back(std::move(sampler));
    ZERO_CHECK(check_samplers_.back().record(*verify_.batch,*verify_.logits,*draws,*checked,{row,c_.vocab,best}));
  }
  ZERO_ASSIGN(commit_step,zeros(4)); commit_step_=commit_step;
  ZERO_ASSIGN(redo_step,zeros(4)); redo_step_=redo_step;
  ZERO_CHECK(verify_.batch->add("draft decide","qwen35_draft",{width,c_.hidden,c_.vocab,1,3},{1,1,1},
      {{0,*ids},{8,*checked},{9,*commit_step,true},{10,*verify_.step},{11,*redo_step,true}}));
  for (const auto& commit:verify_.commits) ZERO_CHECK(commit(*verify_.batch,*commit_step));
  // Accepted drafts redo their draft rows with the checked trunk rows.
  redo_.width=redo_width; redo_.batch=verify_.batch; redo_.step=redo_step; redo_.exact=true;
  ZERO_ASSIGN(joined,zeros(size_t(redo_width)*2*c_.hidden)); redo_.joined=joined;
  ZERO_CHECK(redo_.batch->add("draft join","qwen35_draft",{redo_width,c_.hidden,c_.vocab,2,4},{redo_width,1,1},
      {{0,*ids},{1,*table.payload},{2,*table.scales},{3,*joined,true},{4,*enorm},{5,*hnorm},
       {6,*carry},{7,*verify_.hidden},{10,*redo_step}}));
  ZERO_CHECK(append_draft(redo_,false));
  // The commit step counts the pending token and the accepted drafts.
  ZERO_CHECK(verify_.batch->add("draft carry","qwen35_draft",{1,c_.hidden,c_.vocab,1,2},{(c_.hidden+127)/128,1,1},
      {{6,*carry,true},{7,*verify_.hidden},{10,*commit_step}}));
  return close(verify_);
}
}
