#include "runner/group.hpp"
#include "runner/shared.hpp"
#include "model/ple_hash.hpp"
#include <algorithm>
#include <iostream>

namespace zero {
void Qwen4Ze::initialize_group() {if(!group_)group_=std::make_shared<Group>();}
Qwen4Ze::~Qwen4Ze() {
  if (options_.disk_cache || options_.start_cache) {
    if (const Status saved=flush_disk_cache();!saved)
      std::cerr<<"disk cache: "<<saved.error().message<<std::endl;
  }
  if (pool_) pool_->detach(pool_slot_);
  invalidate_joint();
  if (bound_prefix_) weights_->prefix_.reset();
}
void Qwen4Ze::invalidate_joint() {
  if (group_) std::erase_if(group_->drafts,[this](const auto& d){return d->left==this || d->right==this;});
  if (group_ && (group_->prompt.first==this || group_->prompt.second==this)) group_->prompt={};
  if(group_)std::erase_if(group_->entries,[&](const auto& entry){
    return std::ranges::any_of(entry.key,[&](const auto& p){return p.first==reinterpret_cast<uintptr_t>(this);});
  });
}
Result<DecodeBatch> Qwen4Ze::speculate_batch(std::span<const BatchStep> steps) {
  if(steps.empty()||steps.size()>Qwen4ZeVerify::max_width)return failure("invalid decode batch size");
  auto* first=steps.front().sequence;
  if(!first)return failure("null decode sequence");
  uint32_t bound=0;
  std::array<Qwen4ZeWeights::StateWrite,Qwen4ZeVerify::max_width> writes{};
  for(size_t i=0;i<steps.size();++i) {
    const auto& input=steps[i];auto* s=input.sequence;
    if (input.prompt && input.maximum) return failure("a prompt row cannot propose drafts");
    if(!s||s->group_!=first->group_||s->failed_||s->profiling_!=first->profiling_||s->options_.trace||s->layers_!=s->c_.layers||input.pending>=s->c_.vocab||s->tokens_.size()>=s->positions_)
      return failure("incompatible or invalid decode sequence");
    for(size_t j=0;j<i;++j)if(steps[j].sequence==s)return failure("duplicate decode sequence");
    const auto cap=s->draft_||s->dflash_||s->ngram_batch_?std::min(input.maximum,s->options_.drafts):0u;
    const auto count=1+std::min<uint32_t>(cap,uint32_t(s->positions_-s->tokens_.size()-1));
    const auto position=s->tokens_.size();
    writes[i]={s->weights_.get(),s->draft_block_ && position?position-1:position,position+count};
    bound+=count;
    if(bound>Qwen4ZeVerify::max_width)return failure("decode batch exceeds eight rows");
  }
  for (const auto& step:steps) ZERO_CHECK(step.sequence->ensure_private_layout());
  // Reserve every participant's full proposal before any RNG draw, draft
  // dispatch or token insertion. Rejected rows remain private scratch.
  if (steps.size()>1) ZERO_CHECK(Qwen4ZeWeights::prepare_writes(std::span(writes).first(steps.size())));
  // A diagnostic caller can disable batching on an individual sibling.
  // Never mix projection arithmetic within one target pass.
  auto* packed=first->packed_trunk();
  if (steps.size()>1 && std::ranges::any_of(steps,[&](auto s){
        return s.sequence->vision_ || bool(s.sequence->packed_trunk())!=bool(packed);
      })) {
    std::vector<std::vector<uint32_t>> results;
    for (const auto& step:steps) {
      ZERO_ASSIGN(one,speculate_batch({&step,1}));
      results.push_back(std::move(one.tokens.front()));
    }
    return DecodeBatch{std::move(results)};
  }
  if(steps.size()==1) {
    if (steps[0].prompt) {
      ZERO_CHECK(first->prefill({&steps[0].pending,1}));
      ZERO_ASSIGN(token,first->selected());
      return DecodeBatch{{{uint32_t(token)}}};
    }
    auto& s=*first;
    if(steps[0].maximum&&!s.verify_.empty()) {
      ZERO_ASSIGN(known,s.speculate(steps[0].pending,steps[0].maximum));return DecodeBatch{{std::move(known)}};
    }
    ZERO_CHECK(s.forward(steps[0].pending));ZERO_ASSIGN(token,s.selected());
    return DecodeBatch{{{uint32_t(token)}}};
  }
  struct Plan {
    Qwen4Ze* seq;Proposal proposal;size_t position;uint32_t first=0,accepted=0;
    std::vector<double> uniforms;std::vector<SampleParams> draws;std::vector<uint32_t> known;
  };
  std::vector<Plan> plans;plans.reserve(steps.size());uint32_t width=0;
  const auto work=[&]()->Result<std::vector<std::vector<uint32_t>>> {
    ZERO_ASSIGN(proposals,propose_joint(steps));
    for(const auto& input:steps) {
      auto& s=*input.sequence;const size_t pos=s.tokens_.size();
      auto& proposal=proposals[plans.size()];
      Plan p{&s,std::move(proposal),pos,width,0,{},{},{}};
      if (p.proposal.tokens.size()>writes[plans.size()].end-pos)
        return failure("proposal exceeded reserved joint rows",ErrorCode::internal);
      if(s.temperature_!=0)for(size_t row=0;row<p.proposal.tokens.size();++row) {
        p.uniforms.push_back(s.draw());ZERO_ASSIGN(params,sample_params(s.temperature_,s.top_p_,p.uniforms.back()));p.draws.push_back(params);
      }
      s.tokens_.insert(s.tokens_.end(),p.proposal.tokens.begin(),p.proposal.tokens.end());
      width+=uint32_t(p.proposal.tokens.size());plans.push_back(std::move(p));
    }
    if(width<2)return failure("a joint verifier needs at least two rows");
    std::vector<std::pair<uintptr_t,uint32_t>> key;
    std::vector<Qwen4ZeVerify::SegmentSpec> specs;
    std::vector<Qwen4ZeVerify::SegmentRun> runs;
    for(auto& p:plans) {
      auto& s=*p.seq;const auto rows=uint32_t(p.proposal.tokens.size());
      key.emplace_back(reinterpret_cast<uintptr_t>(&s),rows);
      specs.push_back({s.weights_.get(),s.taps_?&*s.taps_:nullptr,rows});
      ZERO_ASSIGN(penalties,s.penalty_history(rows));
      runs.push_back({p.proposal.tokens,uint32_t(p.position),p.draws,
          s.grammar_select_&&s.grammar_&&s.grammar_->enabled()?s.grammar_.get():nullptr,penalties});
    }
    // set_batched() can change the projection layout between replays.
    if (packed) key.emplace_back(reinterpret_cast<uintptr_t>(packed),0);
    auto& group=*first->group_;
    auto found=std::ranges::find(group.entries,key,&Group::Entry::key);
    if(found==group.entries.end()) {
      if(group.entries.size()>=16)group.entries.erase(std::ranges::min_element(group.entries,{},&Group::Entry::used));
      // A joint call completes acceptance and the MTP follow before another
      // entry can run. Cached lists keep their addresses across layout changes.
      if (!group.joint_scratch) {
        ZERO_ASSIGN(arena,ZeArena::create(*first->context_,size_t(8)<<20));
        group.joint_scratch.emplace(std::move(arena));
      }
      group.joint_scratch->rewind_scratch();
      ZERO_ASSIGN(verify,Qwen4ZeVerify::create(*first->context_,first->kernel_directory_,*first->weights_,first->c_,
        first->engram_,first->positions_,width,first->options_.nvfp4_kv,nullptr,specs,Qwen4ZeVerify::Mode::verify,
        packed,&*group.joint_scratch));
      group.entries.push_back({std::move(key),std::move(verify),0});found=group.entries.end()-1;
    }
    found->used=++group.clock;auto& verify=*found->verify;
    const auto read=[&]()->Status {
      for(const auto& p:plans)for(uint32_t row=0;row<p.proposal.tokens.size();++row) {
        std::vector<uint32_t> ids;auto& s=*p.seq;
        ZERO_CHECK(qwen4_ple_rows(s.c_.ple,std::span<const uint32_t>(s.tokens_).first(p.position+row+1),p.position+row,ids));
        ZERO_CHECK(s.engram_.read(ids,verify.rows(p.first+row)));
      }
      return {};
    };
    auto* profile=first->profiling_?&first->profile_:nullptr;
    {
      std::optional<DispatchTrace::Scope> stage;
      if(auto* trace=profile?DispatchTrace::current():nullptr)
        stage.emplace(*trace,std::string(trace->context())+" | shared target");
      ZERO_CHECK(verify.run_joint(runs,read,profile));
      if (first->activity_) {
        uint32_t mask=0;
        for (size_t i=0;i<plans.size();++i) if (steps[i].prompt) mask|=1u<<plans[i].first;
        ZERO_CHECK(first->collect_experts(width,mask));
      }
    }
    std::vector<uint32_t> accepted;
    for(size_t i=0;i<plans.size();++i) {
      auto& p=plans[i];auto& s=*p.seq;const uint32_t kept=uint32_t(p.proposal.tokens.size()-1);
      if (runs[i].grammar && s.synthetic_) return failure("synthetic acceptance cannot run constrained verification");
      if(runs[i].grammar) {ZERO_ASSIGN(n,verify.constrained_acceptance(uint32_t(i)));p.accepted=n;}
      else if(s.synthetic_) p.accepted=s.synthetic_->data<uint8_t>()[size_t(p.position)*8+kept];
      else while(p.accepted<kept&&verify.pick(p.first+p.accepted)==int32_t(p.proposal.tokens[p.accepted+1]))++p.accepted;
      if(p.accepted>kept) return failure("invalid synthetic prefix");
      const auto pick=verify.pick(p.first+p.accepted);
      if(pick<0||uint32_t(pick)>=s.c_.vocab)return failure("invalid joint selected token",ErrorCode::validation);
      p.known.assign(p.proposal.tokens.begin()+1,p.proposal.tokens.begin()+1+p.accepted);p.known.push_back(uint32_t(pick));
      accepted.push_back(1+p.accepted);
    }
    {
      std::optional<DispatchTrace::Scope> stage;
      if(auto* trace=profile?DispatchTrace::current():nullptr)
        stage.emplace(*trace,std::string(trace->context())+" | shared commit");
      ZERO_CHECK(verify.commit_joint(accepted,profile));
    }
    std::vector<std::vector<uint32_t>> result;
    for(auto& p:plans) {
      auto& s=*p.seq;const auto kept=uint32_t(p.proposal.tokens.size()-1);
      s.drafts_+=kept;s.hits_+=p.accepted;
      for(uint32_t i=0;i<kept;++i){++s.drafts_at_[i];if(i<p.accepted)++s.hits_at_[i];}
      if(s.draft_block_)s.threshold_.observe(p.proposal.chances,p.accepted);
      if(p.proposal.dflash&&s.options_.adaptive)s.width_.observe(p.proposal.chances,kept,p.accepted);
      if(p.uniforms.size()>p.accepted+1)s.pending_draws_.insert(s.pending_draws_.begin(),p.uniforms.begin()+p.accepted+1,p.uniforms.end());
      s.tokens_.resize(p.position+1+p.accepted);
      if (s.penalty_state_) s.penalty_state_->rewind(s.tokens_.size());
      if(s.draft_block_) {
        std::optional<DispatchTrace::Scope> stage;
        if(auto* trace=s.profiling_?DispatchTrace::current():nullptr)
          stage.emplace(*trace,std::string(trace->context())+" | MTP follow segment "+std::to_string(result.size()));
        const auto bytes=size_t(s.c_.hidden)*s.c_.hc_count*4;
        for(uint32_t i=0;i<p.accepted;++i) {
          ZERO_CHECK(s.context_->copy(s.s_->residual->mapped(),verify.residual(p.first+i),bytes));
          ZERO_CHECK(s.run_block(*s.draft_block_,p.proposal.tokens[i+1]));
        }
        ZERO_CHECK(s.context_->copy(s.s_->residual->mapped(),verify.residual(p.first+p.accepted),bytes));
      }
      *s.state_.data<int32_t>()=int32_t(p.known.back());s.sampled_=false;s.speculated_=true;s.selected_=true;s.last_verify_=nullptr;
      result.push_back(std::move(p.known));
    }
    return result;
  };
  auto result=work();
  if (!result) {
    for (const auto& s:steps) s.sequence->failed_=true;
    return std::unexpected(result.error());
  }
  return DecodeBatch{std::move(*result),true};
}
}
