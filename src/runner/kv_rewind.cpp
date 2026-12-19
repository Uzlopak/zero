#include "runner/ze.hpp"
#include <algorithm>

namespace zero {
namespace {
size_t matching_rows(std::span<const uint32_t> current,std::span<const uint32_t> saved,size_t boundary) {
  const auto limit=std::min({current.size(),saved.size(),boundary});
  const auto same=std::ranges::mismatch(current.first(limit),saved.first(limit));
  return size_t(same.in1-current.begin());
}
}

Result<std::optional<GrowthTrace>> Qwen4Ze::predict_growth(std::span<const uint32_t> input,size_t drafts) const {
  if (!weights_->paged_state() || input.empty() || input.size()>positions_) return std::nullopt;
  size_t shared=0;
  if (can_share_kv()) {
    // Admission can only estimate the winning boundary. A publication
    // can disappear before restore, so the estimate grants no write access.
    const bool live=!failed_ && tokens_.size()<input.size() && std::ranges::equal(input.first(tokens_.size()),tokens_);
    auto saved=registry_->find(checkpoint_layout_,input,live?tokens_.size():0);
    if (saved && fits_state(*saved)) {
      if (saved->segments.front()->device) shared=saved->segments.front()->to;
      else if (bound_prefix_ && !failed_) {
        const auto retained=matching_rows(tokens_,saved->tokens,bound_prefix_->to);
        if (shareable_length(retained)) shared=retained;
      }
    } else if (live && bound_prefix_) shared=bound_prefix_->to;
  }
  ZERO_ASSIGN(forecast,weights_->predict_growth(input.size(),shared,drafts));
  return forecast;
}

// A token match alone cannot rewind recurrent state. Only apply() calls this
// with an exact checkpoint for the target branch. Its divergent KV rows will
// replace the private tail starting at offset zero.
Result<std::shared_ptr<Segment>> Qwen4Ze::retain_prefix(const Checkpoint& saved) const {
  if (!bound_prefix_ || failed_ || !can_share_kv() || !saved.materialized())
    return nullptr;
  const auto count=matching_rows(tokens_,saved.tokens,bound_prefix_->to);
  if (!count || !shareable_length(count)) return nullptr;
  if (!fits_state(saved)) return failure("invalid checkpoint for shared KV rewind");
  if (count==bound_prefix_->to) return bound_prefix_;

  auto retained=std::make_shared<Segment>();
  retained->device=bound_prefix_->device;
  retained->device_bytes=bound_prefix_->device_bytes;
  retained->to=uint32_t(count);
  // Raw index keys are immutable here. A partial pooled row is never read
  // before the completing token replaces it. The exact checkpoint restores
  // the writable index buffers, including any such row, independently.
  for (const auto& [name,buffer]:weights_->states()) {
    const auto rows=state_rows(name,buffer->size());
    if (!rows.row) continue;
    const auto i=retained->rows.size();
    if (i>=bound_prefix_->rows.size()) return failure("missing published index rows");
    if (KvCopyPin::attention(name)) retained->rows.emplace_back();
    else {
      const auto bytes=qwen4_state_range(rows,0,count,buffer->size()).bytes;
      ZERO_ASSIGN(slice,bound_prefix_->rows[i].slice(0,bytes));
      retained->rows.push_back(std::move(slice));
    }
  }
  return retained;
}
}
