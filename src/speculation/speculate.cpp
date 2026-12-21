// One speculative step with the MTP block: the block drafts up to options.drafts tokens after the selected one
// (the first from the trunk's residual, each next from the block's own output) and, with options.adaptive, stops
// at a draft that granit's rule finds unlikely to be kept (draft_rule.hpp). The verify trunk runs the drafts
// that stay in one pass (with none, one plain step runs), and the sequence keeps what one-token decoding would have
// produced. Each verify row is bit-identical to decoding its token alone, and with sampling each row takes the draw
// the token would take one at a time (the rows past a rejected draft leave their draws to the next tokens), so the
// output equals one-token decoding's for the same seed, however many drafts stay. With greedy drafts this accepts
// as often as rejection sampling: draft i with probability p(draft i), given the ones before it.
// verify_drafts is the part after the drafts are known; the DFlash 2 drafter (dflash.cpp) shares it.
#include "runner/ze.hpp"
#include "model/ple_hash.hpp"
#include "runner/shared.hpp"

#include <algorithm>

namespace zero {
Result<std::vector<uint32_t>> Qwen4Ze::speculate(uint32_t pending,uint32_t maximum) {
  if (verify_.empty()) return failure("Qwen4: speculation needs a drafter (options.draft, options.dflash2 or options.ngram)");
  if (failed_) return failure("Qwen4: an earlier step failed; recreate the model");
  if (pending>=c_.vocab) return failure("Qwen4: token out of range");
  if (!maximum) {
    ZERO_CHECK(forward(pending));ZERO_ASSIGN(token,selected());return std::vector<uint32_t>{uint32_t(token)};
  }
  const size_t position=tokens_.size();
  if (position>=positions_) return failure("Qwen4: no room for a pending token");
  // The n-gram verifier can be wider than the model drafter. Reserve before
  // either consumes draws or changes draft state, including MTP's previous row.
  const auto lookahead=position?std::min<size_t>({maximum,verify_.size(),positions_-position-1}):0;
  ZERO_CHECK(weights_->prepare_write(draft_block_ && position?position-1:position,position+1+lookahead));
  if (dflash_) return speculate_dflash(pending,maximum);
  // Stacked draftless lookup first (ngram.cpp); without the MTP block it is the only drafter.
  if (position>0) {
    ZERO_ASSIGN(stacked,speculate_ngram(pending,position,maximum));
    if (stacked) return *std::move(stacked);
  }
  if (!draft_) {
    ZERO_CHECK(forward(pending));
    ZERO_ASSIGN(token,selected());
    return std::vector<uint32_t>{uint32_t(token)};
  }
  // The drafts that fit: the pending token and each draft take a position.
  uint32_t drafts=uint32_t(std::min<size_t>({options_.drafts,maximum,position+1<positions_?positions_-position-1:0}));
  if (vision_) drafts=Qwen4ZePrefill::exact_width(uint32_t(position),drafts+1,qsa_blocks())-1;
  // An empty sequence, or no room for a draft: one plain step.
  if (position==0 || drafts==0) {
    ZERO_CHECK(forward(pending));
    ZERO_ASSIGN(token,selected());
    return std::vector<uint32_t>{uint32_t(token)};
  }
  if (draft_position_+1!=position) return failure("Qwen4: the MTP block fell behind the sequence");
  const auto failed=[&](Status status) { failed_=!status; return status; };
  selected_=false;
  // Block position P - 1: the pending token with the residual after position P - 1, and the block's guess;
  // then block positions P, P + 1, ...: each guess with the block's own output, chained on the GPU in one
  // submission. Those later positions are rewritten below with the trunk's residuals for the drafts that are
  // accepted.
  std::vector<uint32_t> row_tokens{pending};
  drafted_=false;
  Qwen4DraftGate& gate=draft_gate_->state();
  gate.threshold=options_.adaptive?threshold_.value():0.f;
  ZERO_CHECK(failed(run_block(drafts==1?*draft_:draft_chains_[drafts-2],pending,drafts)));
  // The drafts that stayed; the GPU made draft i + 1 only after draft i stayed.
  const uint32_t kept=std::min(gate.kept,drafts);
  const std::vector<float> chances(gate.probability,gate.probability+kept);
  for (uint32_t i=0;i<kept;++i) {
    const int32_t guess=*(i==0?draft_state_:chain_states_[i-1]).data<int32_t>();
    if (guess<0) ZERO_CHECK(failed(failure("Qwen4: invalid or empty draft logits",ErrorCode::validation)));
    row_tokens.push_back(uint32_t(guess));
  }
  drafted_=true;
  draft_position_=uint32_t(position);
  // None stayed: a plain step on the pending token (the block has seen its position).
  if (kept==0) {
    ZERO_CHECK(forward(pending));
    ZERO_ASSIGN(token,selected());
    return std::vector<uint32_t>{uint32_t(token)};
  }
  return verify_drafts(row_tokens,position,chances);
}

Result<std::vector<uint32_t>> Qwen4Ze::verify_drafts(const std::vector<uint32_t>& row_tokens, size_t position,
                                                    const std::vector<float>& chances) {
  const auto failed=[&](Status status) { failed_=!status; return status; };
  const uint32_t kept=uint32_t(row_tokens.size()-1), width=kept+1;
  ZERO_CHECK(weights_->prepare_write(position,position+width));
  auto* graph=verify_[width-2].get();
  if (vision_) {
    ZERO_ASSIGN(visual,vision_verifier(width));
    graph=visual;
  }
  Qwen4ZeVerify& verify=*graph;
  last_verify_=&verify;
  // The draws of the rows, in sequence order.
  std::vector<SampleParams> draws;
  std::vector<double> row_draw;
  if (temperature_!=0)
    for (uint32_t t=0;t<width;++t) {
      row_draw.push_back(draw());
      ZERO_ASSIGN(params,sample_params(temperature_,top_p_,row_draw.back()));
      draws.push_back(params);
    }
  tokens_.insert(tokens_.end(),row_tokens.begin(),row_tokens.end());
  // Each token's engram rows depend on the tokens before it; the host reads them while the GPU runs the
  // layers before the engram.
  const auto read_rows=[&]()->Status {
    std::vector<uint32_t> rows;
    for (uint32_t t=0;t<width;++t) {
      rows.clear();
      ZERO_CHECK(qwen4_ple_rows(c_.ple,std::span<const uint32_t>(tokens_).first(position+t+1),position+t,rows));
      ZERO_CHECK(engram_.read(rows,verify.rows(t)));
    }
    return {};
  };
  Qwen4ZeGrammar* grammar=grammar_select_ && grammar_ && grammar_->enabled()?grammar_.get():nullptr;
  if (grammar && synthetic_) {
    tokens_.resize(position);
    return failure("synthetic acceptance cannot run constrained verification");
  }
  auto penalties=penalty_history(width);
  if (!penalties) {
    tokens_.resize(position);
    ZERO_CHECK(failed(std::unexpected(penalties.error())));
  }
  if (const Status ran=verify.run(row_tokens,uint32_t(position),read_rows,draws,profiling_?&profile_:nullptr,grammar,*penalties);!ran) {
    tokens_.resize(position);
    ZERO_CHECK(failed(ran));
  }
  if (activity_) ZERO_CHECK(failed(collect_experts(width,0)));
  // Row t's choice is the token after row t's token: draft t + 1 stands while every row before agrees.
  std::vector<uint32_t> picks;
  uint32_t accepted=0;
  if (grammar) {
    ZERO_ASSIGN(prefix,verify.constrained_acceptance()); accepted=prefix;
    const int32_t pick=verify.pick(accepted);
    if (pick<0 || uint32_t(pick)>=c_.vocab) ZERO_CHECK(failed(failure("Qwen4: invalid constrained logits",ErrorCode::validation)));
    picks.resize(width); picks[accepted]=uint32_t(pick);
  } else {
    for (uint32_t t=0;t<width;++t) {
      const int32_t pick=verify.pick(t);
      if (pick<0) ZERO_CHECK(failed(failure("Qwen4: invalid or empty logits",ErrorCode::validation)));
      picks.push_back(uint32_t(pick));
    }
    // Benchmark-only GPU table indexed by absolute position and offered draft count.
    if (synthetic_) accepted=synthetic_->data<uint8_t>()[position*8+kept];
    else while (accepted<kept && picks[accepted]==row_tokens[accepted+1]) ++accepted;
    if (accepted>kept) ZERO_CHECK(failed(failure("invalid synthetic prefix",ErrorCode::validation)));
  }
  drafts_+=kept;
  hits_+=accepted;
  for (uint32_t i=0;i<kept && i<drafts_at_.size();++i) { ++drafts_at_[i]; if (i<accepted) ++hits_at_[i]; }
  if (draft_block_) threshold_.observe(chances,accepted);
  // The rejected drafts leave the sequence; their rows' draws go to the next tokens, in order.
  tokens_.resize(position+1+accepted);
  if (*penalties) (*penalties)->rewind(tokens_.size());
  // They go in front of any draws left over from a wider step: a narrower step may not have used them all.
  if (row_draw.size()>accepted+1) pending_draws_.insert(pending_draws_.begin(),row_draw.begin()+accepted+1,row_draw.end());
  ZERO_CHECK(failed(verify.commit(accepted+1,profiling_?&profile_:nullptr)));
  // The block follows each accepted draft (block position P + i takes draft i + 1 with the residual after
  // P + i), then the residual after the last accepted token stays for the next step. A rejected draft's keys
  // and values stay in the caches until its position comes again.
  if (draft_block_) {
    const size_t bytes=size_t(c_.hidden)*c_.hc_count*4;
    for (uint32_t i=0;i<accepted;++i) {
      ZERO_CHECK(failed(context_->copy(s_->residual->mapped(),verify.residual(i),bytes)));
      ZERO_CHECK(failed(run_block(*draft_block_,row_tokens[i+1])));
    }
    ZERO_CHECK(failed(context_->copy(s_->residual->mapped(),verify.residual(accepted),bytes)));
  }
  std::vector<uint32_t> known(row_tokens.begin()+1,row_tokens.begin()+1+accepted);
  known.push_back(picks[accepted]);
  *state_.data<int32_t>()=int32_t(known.back());
  sampled_=false;
  speculated_=true;
  selected_=true;
  return known;
}
}

namespace zero {
Qwen4Ze::RouteLog Qwen4Ze::route_log() const {
  const ZeBuffer* log=last_verify_?last_verify_->route_log():nullptr;
  if (!log) return {};
  RouteLog r;
  r.words={static_cast<const uint32_t*>(log->mapped()),log->size()/4};
  r.width=last_verify_->width; r.layers=c_.layers; r.used=c_.experts_used;
  r.gate_up_bytes=2*size_t(c_.hidden)*c_.expert_width/256*136;  // IQ4_XS: 136 bytes per 256 values
  r.down_bytes=size_t(c_.hidden)*c_.expert_width/256*144;      // Q4_K: 144
  return r;
}
}
