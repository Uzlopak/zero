#include "runner/group.hpp"
#include "runner/shared.hpp"
#include <algorithm>

namespace zero {
// Record both proposal chains by depth. A stopped slot's indirect grids
// stay closed, including its rescore, probability sum and KV writes.
Status Qwen4Ze::record_pair(ZeBatch& batch,std::deque<ZeGate>& gates,Qwen4Ze& peer,uint32_t a,uint32_t b) {
  Qwen4Ze* slots[]{this,&peer};
  const uint32_t caps[]{a,b};
  ZeGate* gate[2]{};
  for (uint32_t depth=0;depth<std::max(a,b);++depth) {
    const bool paired=depth<std::min(a,b);
    const ZeBuffer* choices[2]{};
    for (unsigned i:{0u,1u}) {
      if (depth>=caps[i]) continue;
      auto& s=*slots[i];
      choices[i]=depth?&s.chain_states_[depth-1]:&s.draft_state_;
      const DraftIo io{!depth?&s.draft_ids_:depth==1?&s.draft_state_:&s.chain_states_[depth-2],
                       depth?&s.chain_steps_[depth-1]:&s.draft_step_,choices[i]};
      batch.set_gate(gate[i]);
      ZERO_CHECK(s.record_draft(batch,true,depth!=0,io,paired));
    }
    if (paired) {
      batch.set_gate(nullptr);
      ZERO_CHECK(screen_->score_pair(batch,group_->screen_pair->kernel,*peer.screen_,gate[0],gate[1]));
    }
    for (unsigned i:{0u,1u}) {
      if (depth>=caps[i]) continue;
      auto& s=*slots[i];
      const auto& buffers=*s.s_;
      if (paired) {
        batch.set_gate(gate[i]);
        ZERO_CHECK(s.screen_->finish(batch,{*buffers.mixed,*buffers.output,*buffers.draft_logits,
                                             *buffers.draft_partials,*choices[i]}));
      }
      ZeGate* next=nullptr;
      if (depth+1<caps[i]) {
        ZERO_ASSIGN(created,ZeGate::create(*context_,true));
        next=&gates.emplace_back(std::move(created));
      }
      ZERO_CHECK(s.draft_gate_->record(batch,depth,s.screen_->scores(),*buffers.draft_logits,*choices[i],next));
      gate[i]=next;
    }
  }
  return batch.prepare();
}

Result<std::vector<Qwen4Ze::Proposal>> Qwen4Ze::propose_joint(std::span<const BatchStep> steps) {
  std::vector<Proposal> proposals(steps.size());
  const auto cap=[](const BatchStep& step) {
    const auto& s=*step.sequence;
    if (!s.draft_ || !s.screen_ || s.dflash_ || s.ngram_batch_ || s.tokens_.empty()) return 0u;
    return std::min({step.maximum,s.options_.drafts,uint32_t(s.positions_-s.tokens_.size()-1)});
  };
  auto& group=*steps.front().sequence->group_;
  for (size_t i=0;i<steps.size();++i) {
    if (!proposals[i].tokens.empty()) continue;
    auto& left=*steps[i].sequence;
    const auto a=cap(steps[i]);
    size_t j=i+1;
    while (j<steps.size() && (!a || !cap(steps[j]) || !proposals[j].tokens.empty())) ++j;
    std::optional<DispatchTrace::Scope> stage;
    if (auto* trace=left.profiling_?DispatchTrace::current():nullptr) {
      auto name=std::string(trace->context())+" | proposal segment "+std::to_string(i);
      if (j<steps.size()) name+="+"+std::to_string(j);
      stage.emplace(*trace,name);
    }
    if (j==steps.size()) {
      ZERO_ASSIGN(single,left.propose(steps[i].pending,steps[i].maximum));
      proposals[i]=std::move(single);
      continue;
    }
    const auto b=cap(steps[j]);
    auto& right=*steps[j].sequence;
    if (!group.screen_pair) {
      ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(*left.context_,left.kernel_directory_,"screen_pair"));
      group.screen_pair.emplace(std::move(kernel));
    }
    auto& cache=group.drafts;
    auto found=std::ranges::find_if(cache,[&](const auto& entry) {
      return (entry->left==&left && entry->right==&right && entry->a==a && entry->b==b) ||
             (entry->left==&right && entry->right==&left && entry->a==b && entry->b==a);
    });
    if (found==cache.end()) {
      ZERO_ASSIGN(batch,ZeBatch::create(*left.context_,80*(a+b)));
      auto entry=std::make_unique<Group::DraftPair>(Group::DraftPair{&left,&right,a,b,0,{},std::move(batch)});
      ZERO_CHECK(left.record_pair(entry->batch,entry->gates,right,a,b));
      if (cache.size()>=8) cache.erase(std::ranges::min_element(cache,{},&Group::DraftPair::used));
      cache.push_back(std::move(entry));
      found=cache.end()-1;
    }
    auto& graph=**found;
    graph.used=++group.clock;
    // speculate_batch reserved both complete chains before any proposal.
    for (const size_t index:{i,j}) {
      auto& s=*steps[index].sequence;
      if (s.draft_position_+1!=s.tokens_.size()) return failure("Qwen4: MTP is behind the batched sequence");
      s.drafted_=false;
      s.draft_gate_->state().threshold=s.options_.adaptive?s.threshold_.value():0.f;
      s.prepare_draft(steps[index].pending,cap(steps[index]));
    }
    ZERO_CHECK(graph.batch.run(left.profiling_));
    ZERO_CHECK(left.collect(graph.batch,"draft "));
    for (const size_t index:{i,j}) {
      auto& s=*steps[index].sequence;
      ZERO_ASSIGN(proposal,s.read_proposal(steps[index].pending,cap(steps[index])));
      proposals[index]=std::move(proposal);
    }
  }
  return proposals;
}
}
