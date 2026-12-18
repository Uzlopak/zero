// Speculation with the DFlash 2 drafter (dflash2_ze_draft.hpp) in place of the MTP block: the drafter runs one block pass
// on the pending token and the trunk's taps, its parallel walk gives the path, and the first options.drafts tokens of
// it go to the same verify trunk and acceptance as the MTP drafts (Qwen4Ze::verify_drafts). A path is a chain, so its
// prefix is as good a path as the whole.
#include "runner/ze.hpp"

#include <algorithm>

namespace zero {
Status Qwen4Ze::initialize_dflash2(const std::string& directory) {
  if (options_.drafts<1 || options_.drafts+1>Qwen4ZeVerify::max_width)
    return failure("Qwen4: drafts per step must be 1 to "+std::to_string(Qwen4ZeVerify::max_width-1));
  if (!taps_) return failure("Qwen4: the DFlash 2 drafter needs the trunk's taps");
  ZERO_ASSIGN(drafter,Dflash2ZeDraft::create(*context_,directory,options_.dflash2,*weights_,c_,*taps_));
  dflash_.emplace(std::move(drafter));
  for (uint32_t width=2;width<=options_.drafts+1;++width) {
    ZERO_ASSIGN(verify,Qwen4ZeVerify::create(*context_,directory,*weights_,c_,engram_,positions_,width,
        options_.nvfp4_kv,&*taps_,{},Qwen4ZeVerify::Mode::verify,packed_trunk()));
    verify_.push_back(std::move(verify));
  }
  return {};
}

Result<std::vector<uint32_t>> Qwen4Ze::speculate_dflash(uint32_t pending,uint32_t maximum) {
  if (failed_) return failure("Qwen4: an earlier step failed; recreate the model");
  if (pending>=c_.vocab) return failure("Qwen4: token out of range");
  const size_t position=tokens_.size();
  const uint32_t drafts=uint32_t(std::min<size_t>({options_.drafts,maximum,position+1<positions_?positions_-position-1:0}));
  if (position==0 || drafts==0) {
    ZERO_CHECK(forward(pending));
    ZERO_ASSIGN(token,selected());
    return std::vector<uint32_t>{uint32_t(token)};
  }
  // A repeat of the last options.ngram tokens: the drafter does not run (it catches up on the taps it missed at its next pass).
  ZERO_ASSIGN(stacked,speculate_ngram(pending,position,maximum));
  if (stacked) return *std::move(stacked);
  selected_=false;
  std::vector<uint32_t> path;
  std::vector<float> confidence;
  dflash_->set_profile(profiling_?&profile_:nullptr);
  std::vector<float> draws;
  if (options_.dflash2_sampled && temperature_!=0)
    for (uint32_t r=0;r<dflash_->config().block-1;++r) draws.push_back(float(double(draft_rng_()>>11)*0x1.0p-53));
  if (const Status drafted=dflash_->draft(pending,uint32_t(position),path,confidence,draws);!drafted) {
    failed_=true;
    return std::unexpected(drafted.error());
  }
  const uint32_t kept=options_.adaptive?width_.choose(std::span<const float>(confidence).first(std::min<size_t>(drafts,confidence.size()))):drafts;
  if (kept==0) {
    ZERO_CHECK(forward(pending));
    ZERO_ASSIGN(token,selected());
    return std::vector<uint32_t>{uint32_t(token)};
  }
  std::vector<uint32_t> row_tokens{pending};
  row_tokens.insert(row_tokens.end(),path.begin(),path.begin()+kept);
  const uint64_t before=hits_;
  ZERO_ASSIGN(known,verify_drafts(row_tokens,position,{}));
  if (options_.adaptive) width_.observe(std::span<const float>(confidence).first(std::min<size_t>(kept,confidence.size())),kept,uint32_t(hits_-before));
  return known;
}
}

namespace zero {
Status Qwen4Ze::dflash_path(uint32_t pending, std::vector<uint32_t>& ids, std::vector<float>& confidence) {
  if (!dflash_) return failure("Qwen4: the DFlash 2 drafter is not loaded (options.dflash2)");
  if (tokens_.empty()) return failure("Qwen4: no context to draft from");
  return dflash_->draft(pending,uint32_t(tokens_.size()),ids,confidence);
}
}
