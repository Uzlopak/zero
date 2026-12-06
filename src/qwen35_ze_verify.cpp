// The drafting step as one graph: `draft` proposals from the draft block, a trunk check of pending + proposals,
// the decision, the commit and the draft block's redo over accepted tokens. Counterpart of record_drafting()
// in qwen35_gpu_draft_record.cpp; the screened head is not ported, so proposals come from the full logits.
#include "qwen35_ze.hpp"
#include "qwen35_step.hpp"
#include "specialization_ids.hpp"

#include <algorithm>

namespace zero {
// Every checked row is selected with its own draw, as a plain step would: argmax, then the sampler passes.
Status Qwen35Ze::record_check_rows() {
  const uint32_t limit=draft_.length, tiles=(c_.vocab+1023)/1024, chunks=(c_.vocab+INKLING_SAMPLE_CHUNK-1)/INKLING_SAMPLE_CHUNK;
  ZERO_ASSIGN(checked,host(verify_.width)); checked_=checked;
  ZERO_ASSIGN(draws,host(size_t(limit+1)*sizeof(SampleParams)/4)); draws_=draws;
  ZERO_ASSIGN(partials,zeros(size_t(tiles)*2));
  ZERO_ASSIGN(selection,zeros(16));  // argmax word 0, then the sampler state, reused row by row
  ZERO_ASSIGN(sample_partials,zeros(size_t(chunks)*INKLING_SAMPLE_BINS));
  for (uint32_t row=0;row<=limit;++row) {
    const size_t logits_at=size_t(row)*c_.vocab*4;
    const ZeArg logits(*verify_.logits,logits_at);
    ZERO_CHECK(verify_.batch->add("argmax partials",k_.greedy,{tiles,1,1},{128,1,1},
        {logits,*partials,*selection,ZeArg::u32(c_.vocab),ZeArg::u32(0),ZeArg::u32(tiles)}));
    // Greedy steps (temperature 0) take the argmax as the checked token; the sampler passes run only when sampling.
    ZERO_ASSIGN(greedy_gate,ZeGate::create(*ctx_)); gates_.push_back(std::move(greedy_gate)); greedy_gates_.push_back(&gates_.back());
    ZERO_ASSIGN(sample_gate,ZeGate::create(*ctx_)); gates_.push_back(std::move(sample_gate)); sample_gates_.push_back(&gates_.back());
    verify_.batch->set_gate(greedy_gates_.back());
    ZERO_CHECK(verify_.batch->add("argmax merge",k_.greedy,{1,1,1},{128,1,1},
        {logits,*partials,ZeArg(*checked,size_t(row)*4),ZeArg::u32(c_.vocab),ZeArg::u32(1),ZeArg::u32(tiles)}));
    verify_.batch->set_gate(sample_gates_.back());
    ZERO_CHECK(verify_.batch->add("argmax merge",k_.greedy,{1,1,1},{128,1,1},
        {logits,*partials,*selection,ZeArg::u32(c_.vocab),ZeArg::u32(1),ZeArg::u32(tiles)}));
    const auto pass=[&](uint32_t mode,uint32_t groups)->Status {
      return verify_.batch->add("sample",k_.sample,{groups,1,1},{128,1,1},
          {logits,*selection,*sample_partials,ZeArg(*draws,size_t(row)*sizeof(SampleParams)),ZeArg(*checked,size_t(row)*4),
           ZeArg::u32(c_.vocab),ZeArg::u32(mode)});
    };
    ZERO_CHECK(pass(0,1));
    for (int narrowing=0;narrowing<6;++narrowing) { ZERO_CHECK(pass(1,chunks)); ZERO_CHECK(pass(2,1)); }
    ZERO_CHECK(pass(3,chunks)); ZERO_CHECK(pass(4,1)); ZERO_CHECK(pass(5,1));
    verify_.batch->set_gate(nullptr);
  }
  return {};
}

Status Qwen35Ze::record_drafting() {
  ZERO_ASSIGN(carry,state("draft.state",c_.hidden)); carry_=carry;
  const uint32_t limit=draft_.length, tiles=(c_.vocab+1023)/1024;
  const uint32_t width=(limit+4)/4*4, redo_width=(limit+3)/4*4;
  verify_.deferred=verify_.every_row=verify_.exact=true;
  ZERO_CHECK(open(verify_,width,64*c_.blocks+(limit+1)*24+limit*80+400));
  const ZeBuffer& ids=*verify_.ids;
  ZERO_ASSIGN(proposal,zeros(1));
  ZERO_ASSIGN(partials,zeros(size_t(tiles)*2));
  if (draft_.screen) ZERO_CHECK(record_screen());
  const bool stops=draft_.p_min>0.f;
  if (stops) {
    ZERO_ASSIGN(gate_state,host(sizeof(Qwen35DraftGate)/4));
    ZERO_ASSIGN(sums,zeros(tiles));
    gate_state_=gate_state; gate_partials_=sums;
    auto& limits=*gate_state->data<Qwen35DraftGate>();
    limits.p_min=draft_.p_min; limits.n_min=draft_.minimum;
    // One past the last step takes the arguments of the final decision.
    for (uint32_t i=0;i<=limit;++i) { ZERO_ASSIGN(gate,ZeGate::create(*ctx_)); gates_.push_back(std::move(gate)); }
  }
  chain_.resize(limit);
  const ZeBuffer* previous=nullptr;
  for (uint32_t i=0;i<limit;++i) {
    Graph& g=chain_[i];
    g.width=1; g.batch=verify_.batch;
    if (stops && i) g.batch->set_gate(&gates_[i]);  // the first step always runs
    ZERO_ASSIGN(step,host(4)); g.step=step;
    ZERO_ASSIGN(joined,zeros(size_t(2)*c_.hidden)); g.joined=joined;
    // The first step reads the real carried row; later ones the previous draft's.
    ZERO_CHECK(draft_pass(g,"draft join",0,1,{&ids,joined,previous?previous:carry,nullptr,nullptr,step,nullptr,i+1,i?4u:0u}));
    ZERO_CHECK(append_draft(g,!draft_.screen));
    if (draft_.screen) {
      ZERO_CHECK(append_screened_argmax(g,*partials,*proposal));
    } else {
      ZERO_CHECK(g.batch->add("argmax partials",k_.greedy,{tiles,1,1},{128,1,1},
          {*g.logits,*partials,*proposal,ZeArg::u32(c_.vocab),ZeArg::u32(0),ZeArg::u32(tiles)}));
      ZERO_CHECK(g.batch->add("argmax merge",k_.greedy,{1,1,1},{128,1,1},
          {*g.logits,*partials,*proposal,ZeArg::u32(c_.vocab),ZeArg::u32(1),ZeArg::u32(tiles)}));
    }
    ZERO_CHECK(draft_pass(g,"draft store",1,1,{&ids,nullptr,nullptr,proposal,nullptr,step,nullptr,i+2,0}));
    if (stops) {
      ZERO_CHECK(append_gate(g,i+1,*proposal,0));
      g.batch->set_gate(nullptr);
      ZERO_CHECK(append_gate(g,i+1,*proposal,1));
    }
    previous=g.hidden;
  }
  if (stops) ZERO_CHECK(append_gate(chain_.back(),limit,*proposal,2));
  ZERO_CHECK(record(verify_));
  ZERO_CHECK(record_check_rows());
  ZERO_ASSIGN(commit_step,host(4)); commit_step_=commit_step;
  ZERO_ASSIGN(redo_step,zeros(4)); redo_step_=redo_step;
  ZERO_CHECK(draft_pass(verify_,"draft decide",3,1,{&ids,nullptr,nullptr,checked_,commit_step,verify_.step,redo_step,1,0}));
  for (const auto& commit:verify_.commits) ZERO_CHECK(commit(*verify_.batch,*commit_step));
  // Accepted drafts redo their draft rows with the checked trunk rows.
  redo_.width=redo_width; redo_.batch=verify_.batch; redo_.step=redo_step; redo_.exact=true;
  ZERO_ASSIGN(joined,zeros(size_t(redo_width)*2*c_.hidden)); redo_.joined=joined;
  ZERO_CHECK(draft_pass(redo_,"draft join",0,redo_width,{&ids,joined,verify_.hidden,nullptr,nullptr,redo_step,nullptr,2,4}));
  ZERO_CHECK(append_draft(redo_,false));
  // The commit step counts the pending token and the accepted drafts.
  ZERO_CHECK(draft_pass(verify_,"draft carry",2,(c_.hidden+127)/128,{nullptr,nullptr,verify_.hidden,nullptr,nullptr,commit_step,nullptr,1,0}));
  return verify_.batch->prepare();
}

Result<std::vector<uint32_t>> Qwen35Ze::speculate(uint32_t pending) {
  if (failed_) return failure("Qwen3.5: an earlier step failed; recreate the runner");
  if (!draft_.length) return failure("Qwen3.5: drafting is disabled");
  if (!position_) return failure("Qwen3.5: speculate follows a prefill");
  if (pending>=c_.vocab || position_>=positions_) return failure("Qwen3.5: token or position out of range");
  // Near the context end there is no room to check drafts: take one plain step.
  if (positions_-position_-1<draft_.length) {
    ZERO_CHECK(forward(pending));
    ZERO_ASSIGN(token,selected());
    return std::vector<uint32_t>{uint32_t(token)};
  }
  const uint32_t start=position_, limit=draft_.length;
  uint32_t* ids=verify_.ids->data<uint32_t>();
  ids[1]=limit+1; ids[4]=pending;
  *verify_.step->data<Qwen35Step>()={start,limit+1,c_.epsilon,c_.rope_base};
  for (uint32_t i=0;i<limit;++i) *chain_[i].step->data<Qwen35Step>()={start+i,1,c_.epsilon,c_.rope_base};
  const bool greedy=temperature_==0;
  for (const ZeGate* gate:greedy_gates_) { if (greedy) gate->open(); else gate->close(); }
  for (const ZeGate* gate:sample_gates_) { if (greedy) gate->close(); else gate->open(); }
  for (uint32_t row=0;row<=limit;++row) {
    const double uniform=double(rng_()>>11)*0x1.0p-53;
    ZERO_ASSIGN(draw,sample_params(greedy?1.0:temperature_,greedy?kGreedyTopP:top_p_,uniform));
    draws_->data<SampleParams>()[row]=draw;
  }
  ran_=nullptr;
  failed_=true;  // a failed submission may have partly updated the recurrent state
  ZERO_CHECK(verify_.batch->run(profiling_));
  if (profiling_) {
    ZERO_ASSIGN(times,verify_.batch->timings());
    for (size_t i=0;i<times.dispatch_ms.size();++i) profile_[verify_.batch->name(i)]+=times.dispatch_ms[i];
  }
  failed_=false;
  // The accepted drafts, then the check's own token after the last of them.
  const uint32_t count=commit_step_->data<Qwen35Step>()->tokens;
  const int32_t* checked=checked_->data<int32_t>();
  const bool valid=count && count<=limit+1 &&
      std::all_of(checked,checked+count,[&](int32_t id) { return id>=0 && uint32_t(id)<c_.vocab; });
  if (!valid) {
    failed_=true;
    return failure("Qwen3.5: invalid logits while drafting",ErrorCode::validation);
  }
  position_=start+count;
  // Stopping early, the GPU rewrites the checked row count.
  drafted_+=verify_.step->data<Qwen35Step>()->tokens-1; accepted_+=count-1;
  return std::vector<uint32_t>(checked,checked+count);
}
}
