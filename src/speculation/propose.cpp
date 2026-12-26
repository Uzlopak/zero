#include "runner/ze.hpp"
#include <algorithm>

namespace zero {
Result<Qwen4Ze::Proposal> Qwen4Ze::propose(uint32_t pending,uint32_t maximum) {
  Proposal out{{pending},{},false};
  const auto position=tokens_.size();
  const uint32_t cap=uint32_t(std::min<size_t>({maximum,options_.drafts,positions_-position-1}));
  if(ngram_batch_&&cap&&position) {
    uint32_t matched=0;
    ZERO_ASSIGN(ids,ngram_draft(pending,cap,matched));
    if(!ids.empty()) {
      ZERO_CHECK(follow(pending,position));
      out.tokens.insert(out.tokens.end(),ids.begin(),ids.end());
      return out;
    }
  }
  if(dflash_&&cap&&position) {
    dflash_->set_profile(profiling_?&profile_:nullptr);
    std::vector<uint32_t> path;
    std::vector<float> confidence,draws;
    if(options_.dflash2_sampled&&temperature_!=0)
      for(uint32_t i=0;i<dflash_->config().block-1;++i)draws.push_back(float(double(draft_rng_()>>11)*0x1.0p-53));
    ZERO_CHECK(dflash_->draft(pending,uint32_t(position),path,confidence,draws));
    const uint32_t kept=options_.adaptive?width_.choose(std::span<const float>(confidence).first(cap)):cap;
    out.tokens.insert(out.tokens.end(),path.begin(),path.begin()+kept);
    out.chances.assign(confidence.begin(),confidence.begin()+kept);
    out.dflash=true;
    return out;
  }
  if(!draft_||!cap||!position) {
    ZERO_CHECK(follow(pending,position));
    return out;
  }
  if(draft_position_+1!=position)return failure("Qwen4: MTP is behind the batched sequence");
  drafted_=false;
  draft_gate_->state().threshold=options_.adaptive?threshold_.value():0.f;
  ZERO_CHECK(run_block(cap==1?*draft_:draft_chains_[cap-2],pending,cap));
  return read_proposal(pending,cap);
}

Result<Qwen4Ze::Proposal> Qwen4Ze::read_proposal(uint32_t pending,uint32_t cap) {
  Proposal out{{pending},{},false};
  const uint32_t kept=std::min(draft_gate_->state().kept,cap);
  out.chances.assign(draft_gate_->state().probability,draft_gate_->state().probability+kept);
  for(uint32_t i=0;i<kept;++i) {
    const auto token=*(i?chain_states_[i-1]:draft_state_).data<int32_t>();
    if(token<0)return failure("Qwen4: invalid batched draft token",ErrorCode::validation);
    out.tokens.push_back(uint32_t(token));
  }
  drafted_=true;
  draft_position_=uint32_t(tokens_.size());
  return out;
}
}
