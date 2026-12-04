#include "model_chat_draft.hpp"

#include "model_runner.hpp"
#include "model_speculative.hpp"

#include <algorithm>

namespace zero {
ChatDrafting::ChatDrafting(ModelRunner& runner, size_t vocab, Source source, uint32_t drafts)
    : runner_(runner), vocab_(vocab), source_(source), drafts_(drafts) {}

ChatControls ChatDrafting::attach(ChatControls controls) {
  controls.advance = [this](uint32_t token, uint32_t limit) { return advance(token, limit); };
  if (source_ == Source::ngram) {
    controls.observe = [this](uint32_t token) { history_.append(token); };
    controls.forget = [this] { history_ = NgramDraft{}; };
  }
  return controls;
}

Result<std::vector<int32_t>> ChatDrafting::advance(uint32_t token, uint32_t limit) {
  // The pending token takes one of the limit's positions.
  const size_t count = std::min<size_t>(drafts_, limit ? limit - 1 : 0);
  if (source_==Source::mtp && runner_.mtp_adaptive()) {
    ZERO_ASSIGN(round,runner_.mtp_round(token,uint32_t(count),vocab_));
    ++rounds_; accepted_+=round.accepted;
    return round.tokens;
  }
  std::vector<uint32_t> proposals;
  if (count && source_ == Source::mtp) {
    ZERO_ASSIGN(drafted, runner_.mtp_draft(token));
    proposals.assign(drafted.begin(), drafted.begin() + ptrdiff_t(std::min(count, drafted.size())));
  } else if (count) {
    // The history already ends with `token`; its proposal borrows the history.
    const auto found = history_.propose(count);
    proposals.assign(found.begin(), found.end());
  }
  ZERO_ASSIGN(selected, verify_selected(runner_, token, proposals, vocab_));
  if (!proposals.empty()) {
    ++rounds_;
    accepted_ += selected.size() - 1;
  }
  return selected;
}

std::optional<double> ChatDrafting::accepted_per_round() const {
  if (!rounds_) return {};
  return double(accepted_) / double(rounds_);
}
}
