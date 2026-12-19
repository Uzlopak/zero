#include "runner/ze.hpp"
#include <algorithm>

namespace zero {
// A token match alone cannot rewind recurrent state. Only apply() calls this
// with an exact checkpoint for the target branch. Its divergent KV rows will
// replace the private tail starting at offset zero.
Result<std::shared_ptr<Segment>> Qwen4Ze::retain_prefix(const Checkpoint& saved) const {
  if (!bound_prefix_ || failed_ || !can_share_kv() || !saved.materialized())
    return nullptr;
  const auto limit=std::min<size_t>({bound_prefix_->to,tokens_.size(),saved.tokens.size()});
  const auto same=std::ranges::mismatch(std::span(tokens_).first(limit),std::span(saved.tokens).first(limit));
  const size_t count=size_t(same.in1-std::span(tokens_).begin());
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
