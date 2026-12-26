// Draftless drafting (ze.hpp, options.ngram): when the last N tokens, the pending one included, occurred before, the
// tokens that followed them then are the draft. The kernel (ngram_draft) scans the sequence on the GPU; the host writes the
// tokens into shared USM and reads back the few ids. Verification is exact for any draft, so only the speed depends on it.
#include "runner/ze.hpp"

#include <algorithm>

namespace zero {
Status Qwen4Ze::initialize_ngram(const std::string& directory) {
  // A repeat can continue for more tokens than the model drafter proposes: verify trunks up to the widest.
  for (uint32_t width=uint32_t(verify_.size())+2;width<=Qwen4ZeVerify::max_width;++width) {
    ZERO_ASSIGN(verify,Qwen4ZeVerify::create(*context_,directory,*weights_,c_,engram_,positions_,width,
        options_.nvfp4_kv,taps_?&*taps_:nullptr,{},Qwen4ZeVerify::Mode::verify,packed_trunk()));
    verify_.push_back(std::move(verify));
  }
  ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(*context_,directory,"ngram_draft"));
  ngram_kernel_.emplace(std::move(kernel));
  ZERO_ASSIGN(history,ZeBuffer::create(*context_,size_t(positions_)*4));
  ZERO_ASSIGN(out,ZeBuffer::create(*context_,size_t(2+Qwen4ZeVerify::max_width)*4));
  ZERO_ASSIGN(params,ZeBuffer::create(*context_,16));
  ngram_history_.emplace(std::move(history));
  ngram_out_.emplace(std::move(out));
  ngram_params_.emplace(std::move(params));
  ZERO_ASSIGN(batch,ZeBatch::create(*context_,1));
  ZERO_CHECK(batch.add("ngram_draft",ngram_kernel_->kernel,{1,1,1},{128,1,1},{*ngram_history_,*ngram_out_,*ngram_params_}));
  ZERO_CHECK(batch.prepare());
  ngram_batch_.emplace(std::move(batch));
  return {};
}

Result<std::vector<uint32_t>> Qwen4Ze::ngram_draft(uint32_t pending, uint32_t limit, uint32_t& matched) {
  matched=0;
  if (!ngram_batch_ || tokens_.size()+1>positions_) return std::vector<uint32_t>{};
  uint32_t* history=ngram_history_->data<uint32_t>();
  std::copy(tokens_.begin(),tokens_.end(),history);
  history[tokens_.size()]=pending;
  uint32_t* params=ngram_params_->data<uint32_t>();
  limit=std::min(limit,Qwen4ZeVerify::max_width);   // the ids ngram_out_ holds
  params[0]=uint32_t(tokens_.size()+1), params[1]=options_.ngram, params[2]=limit;
  ZERO_CHECK(ngram_batch_->run());
  const uint32_t* out=ngram_out_->data<uint32_t>();
  matched=out[1];
  return std::vector<uint32_t>(out+2,out+2+std::min(out[0],limit));
}
}

namespace zero {
// The step of a stacked draftless lookup (llama.cpp's ngram-mod before a model drafter): the draft is the repeat's
// continuation; with the MTP block loaded, the block still takes the pending token's position so it stays level with the sequence.
Result<std::optional<std::vector<uint32_t>>> Qwen4Ze::speculate_ngram(uint32_t pending, size_t position,uint32_t maximum) {
  if (!ngram_batch_) return std::optional<std::vector<uint32_t>>{};
  uint32_t matched=0;
  const uint32_t room=position+1<positions_?uint32_t(positions_-position-1):0;
  ZERO_ASSIGN(found,ngram_draft(pending,std::min<uint32_t>({room,uint32_t(verify_.size()),maximum}),matched));
  if (found.empty()) return std::optional<std::vector<uint32_t>>{};
  selected_=false;
  if (draft_block_) {
    const auto failed=[&](Status status) { failed_=!status; return status; };
    if (draft_position_+1!=position) return failure("Qwen4: the MTP block fell behind the sequence");
    draft_gate_->state().threshold=0.f;
    ZERO_CHECK(failed(run_block(*draft_,pending,1)));
    drafted_=true;
    draft_position_=uint32_t(position);
  }
  std::vector<uint32_t> row_tokens{pending};
  row_tokens.insert(row_tokens.end(),found.begin(),found.end());
  auto known=verify_drafts(row_tokens,position,{});
  if (!known) {
    // As in speculate(): a step refused before it ran gives the block its position back.
    if (!failed_ && draft_block_) draft_position_=uint32_t(position)-1;
    return std::unexpected(known.error());
  }
  return std::optional<std::vector<uint32_t>>{std::move(*known)};
}
}
