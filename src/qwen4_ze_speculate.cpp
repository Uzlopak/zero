// One speculative step with the MTP block: the block drafts the token after the selected one, the verify
// trunk runs both in one pass, and the sequence keeps what one-token decoding would have produced. Each
// verify row is bit-identical to decoding its token alone, and with sampling each row takes the draw the token
// would take one at a time (a rejected draft's row leaves its draw to the next token), so the output equals
// one-token decoding's for the same seed. With a greedy draft this accepts as often as rejection sampling: with
// probability p(draft).
#include "qwen4_ze.hpp"
#include "qwen4_ze_shared.hpp"

namespace zero {
Result<std::vector<uint32_t>> Qwen4Ze::speculate(uint32_t pending) {
  if (!verify_) return failure("Qwen4: speculation needs the MTP block (options.draft)");
  if (failed_) return failure("Qwen4: an earlier step failed; recreate the model");
  if (pending>=c_.vocab) return failure("Qwen4: token out of range");
  const size_t position=tokens_.size();
  // An empty sequence, or no room for two more tokens: one plain step.
  if (position==0 || position+2>positions_) {
    ZERO_CHECK(forward(pending));
    ZERO_ASSIGN(token,selected());
    return std::vector<uint32_t>{uint32_t(token)};
  }
  if (draft_position_+1!=position) return failure("Qwen4: the MTP block fell behind the sequence");
  const auto failed=[&](Status status) { failed_=!status; return status; };
  selected_=false;
  // Block position P - 1: the pending token with the residual after position P - 1, and the block's guess.
  drafted_=false;
  ZERO_CHECK(failed(run_block(*draft_,pending)));
  drafted_=true;
  const int32_t guess=*draft_state_.data<int32_t>();
  if (guess<0) ZERO_CHECK(failed(failure("Qwen4: invalid or empty draft logits",ErrorCode::validation)));
  const uint32_t draft=uint32_t(guess), pair[2]{pending,draft};
  // The draws of the two rows, in sequence order.
  SampleParams draws[2]{};
  double row_draw[2]{};
  std::span<const SampleParams> sampled;
  if (temperature_!=0) {
    for (uint32_t t=0;t<2;++t) {
      row_draw[t]=draw();
      ZERO_ASSIGN(params,sample_params(temperature_,top_p_,row_draw[t]));
      draws[t]=params;
    }
    sampled=draws;
  }
  tokens_.push_back(pending);
  tokens_.push_back(draft);
  // Each token's engram rows depend on the tokens before it; the host reads them while the GPU runs the
  // layers before the engram.
  const auto read_rows=[&]()->Status {
    std::vector<uint32_t> rows;
    for (uint32_t t=0;t<2;++t) {
      rows.clear();
      ZERO_CHECK(qwen4_ple_rows(c_.ple,std::span<const uint32_t>(tokens_).first(position+t+1),position+t,rows));
      ZERO_CHECK(engram_.read(rows,verify_->rows(t)));
    }
    return {};
  };
  if (const Status ran=verify_->run(pair,uint32_t(position),read_rows,sampled,profiling_?&profile_:nullptr);!ran) {
    tokens_.resize(position);
    ZERO_CHECK(failed(ran));
  }
  const int32_t first=verify_->pick(0), second=verify_->pick(1);
  if (first<0 || second<0) ZERO_CHECK(failed(failure("Qwen4: invalid or empty logits",ErrorCode::validation)));
  ++drafts_;
  const bool hit=uint32_t(first)==draft;
  const size_t bytes=size_t(c_.hidden)*c_.hc_count*4;
  std::vector<uint32_t> known;
  if (hit) {
    ++hits_;
    ZERO_CHECK(failed(verify_->commit(2,profiling_?&profile_:nullptr)));
    // The block sees the draft too (block position P, with the residual after P), then the residual after
    // P + 1 stays for the next step.
    ZERO_CHECK(failed(context_->copy(s_->residual->mapped(),verify_->residual(0),bytes)));
    ZERO_CHECK(failed(run_block(*draft_block_,draft)));
    ZERO_CHECK(failed(context_->copy(s_->residual->mapped(),verify_->residual(1),bytes)));
    known={draft,uint32_t(second)};
  } else {
    // The draft's keys and values stay in the cache until its position comes again, and its draw is the next
    // sampled token's.
    tokens_.pop_back();
    if (temperature_!=0) pending_draw_=row_draw[1];
    ZERO_CHECK(failed(verify_->commit(1,profiling_?&profile_:nullptr)));
    ZERO_CHECK(failed(context_->copy(s_->residual->mapped(),verify_->residual(0),bytes)));
    known={uint32_t(first)};
  }
  *state_.data<int32_t>()=int32_t(known.back());
  sampled_=false;
  speculated_=true;
  selected_=true;
  return known;
}
}
