#include "runner/ze.hpp"
#include "core/memory.hpp"

namespace zero {
bool Qwen4Ze::can_share_kv() const {
  return options_.share_kv!=KvSharing::disabled && !device_kv_copy_ && prefill_group() && sequence_group() &&
         packed_trunk() && weights_->paged_state() && !dflash_ && !options_.ngram && !taps_ &&
         !options_.max_expert_cache && !options_.trace;
}

// Keep the first mapping for recorded pointer arguments. Reused slots may
// still have private backing from a much longer, unrelated conversation.
Status Qwen4Ze::trim_private_kv(size_t rows) {
  // Keep pages already counted as backing for the protected private tail.
  if (auto* guard=weights_->growth_guard_;guard && guard->end>weights_->prefix_rows_)
    rows=std::max(rows,guard->end-weights_->prefix_rows_);
  for (auto& item:weights_->paged_) if (item.attention) {
    const size_t keep=std::max(item.memory->first_mapping_bytes(),rows*item.rows.row);
    if (item.memory->committed()>keep) ZERO_CHECK(item.memory->trim(keep));
  }
  return {};
}

// All users have drained before a slot changes layout. Drop the graphs before the old
// owner. Other slots can still use their own graphs over the same immutable prefix.
void Qwen4Ze::bind_prefix(std::shared_ptr<Segment> next) {
  if (next==bound_prefix_) return;
  invalidate_joint();
  split_chunks_={};
  combined_={};
  bound_prefix_=std::move(next);
  weights_->prefix_=bound_prefix_?bound_prefix_->device:nullptr;
  weights_->prefix_rows_=bound_prefix_?bound_prefix_->to:0;
}

// A diagnostic switch to scalar execution restores absolute KV addressing.
// The old graph and its immutable allocation stay pinned through capture.
Status Qwen4Ze::ensure_private_layout() {
  if (!bound_prefix_ || packed_trunk()) return {};
  ZERO_ASSIGN(saved,capture(false));
  ZERO_CHECK(materialize(*saved));
  if (!saved->materialized()) return failure("not enough memory to restore contiguous KV");
  return apply(*saved);
}

bool Qwen4Ze::shareable_length(size_t count) const {
  // Sub-page forks work, but rebuilding their graphs costs time and
  // cannot release any of the first mapping required by each slot.
  return options_.share_kv==KvSharing::always ||
      std::ranges::any_of(weights_->paged_,[&](const auto& item) {
        return item.attention && count*item.rows.row>item.memory->first_mapping_bytes();
      });
}

Status Qwen4Ze::publish_prefix(Checkpoint& entry) {
  const size_t count=entry.tokens.size();
  if (!entry.retention.fork || bound_prefix_ || count>=positions_ || !can_share_kv() || !shareable_length(count)) return {};
  size_t need=0;
  for (const auto& [name,buffer]:weights_->states()) {
    const auto rows=state_rows(name,buffer->size());
    if (rows.row) need+=qwen4_state_range(rows,0,count,buffer->size()).bytes;
  }
  ZERO_ASSIGN(free,available_memory());
  // Leave room to restore privately if a consumer cannot attach the publication.
  const auto reserve=checkpoint_reserve();
  if (free<reserve || (free-reserve)/2<need) return {};
  if (!weights_->kv_kernels_) {
    ZERO_ASSIGN(kernels,KvKernels::create(*context_,kernel_directory_));
    weights_->kv_kernels_=std::move(kernels);
  }
  auto prefix=KvPrefix::capture(context_,group_,checkpoint_layout_,weights_->states(),positions_,
                                c_.kv_heads,uint32_t(count),checkpoint_copies_);
  if (!prefix) {
    if (prefix.error().code==ErrorCode::unsupported) return {};
    return std::unexpected(prefix.error());
  }
  auto segment=std::make_shared<Segment>();
  segment->to=uint32_t(count);
  segment->device=std::move(*prefix);
  segment->device_bytes=segment->device->bytes();
  ZERO_CHECK(fetch_rows(*segment));
  entry.segments={std::move(segment)};
  return {};
}

// Named saves get a temporary host-only view. Keep the published entry immutable
// and copy each device allocation once even if multiple snapshots reference it.
Status Qwen4Ze::host_snapshots(std::vector<std::shared_ptr<const Checkpoint>>& entries) const {
  std::map<const Segment*,std::shared_ptr<Segment>> copies;
  struct Export { uint32_t rows=0; std::vector<HostBytes> buffers; };
  std::map<const KvPrefix*,Export> roots;
  for (const auto& entry:entries) if (!entry->segments.empty()) {
    const auto& first=entry->segments.front();
    if (!first->device) continue;
    auto& rows=roots[first->device.get()].rows;
    rows=std::max(rows,first->to);
  }
  for (auto& entry:entries) {
    if (entry->segments.empty() || !entry->segments.front()->device) continue;
    auto clone=std::make_shared<Checkpoint>(*entry);
    auto& first=clone->segments.front();
    auto& host=copies[first.get()];
    if (!host) {
      host=std::make_shared<Segment>(*first);
      auto& root=roots[first->device.get()];
      std::vector<const ZeBuffer*> views;
      std::vector<size_t> sizes;
      size_t i=0;
      for (const auto& [name,buffer]:weights_->states()) {
        const auto row=state_rows(name,buffer->size()).row;
        if (!row) continue;
        if (const auto* view=first->device->find(name)) {
          if (i>=host->rows.size() || row*root.rows>view->size()) return failure("truncated device checkpoint");
          views.push_back(view);
          sizes.push_back(row*root.rows);
        }
        ++i;
      }
      if (root.buffers.empty()) {
        ZERO_ASSIGN(block,host_block(sizes,checkpoints_.memory()));
        std::vector<ZeCopyRegion> transfers;
        for (size_t j=0;j<views.size();++j)
          transfers.push_back({block[j].span(),{views[j]->data<uint8_t>(),sizes[j]},sizes[j]});
        ZERO_CHECK(checkpoint_copies_.run(*context_,transfers));
        root.buffers=std::move(block);
      }
      i=0;
      size_t j=0;
      for (const auto& [name,buffer]:weights_->states()) {
        const auto row=state_rows(name,buffer->size()).row;
        if (!row) continue;
        if (first->device->find(name)) {
          ZERO_ASSIGN(slice,root.buffers[j++].slice(0,row*first->to));
          host->rows[i]=std::move(slice);
        }
        ++i;
      }
      host->device.reset();
      host->device_bytes=0;
    }
    first=host;
    entry=std::move(clone);
  }
  return {};
}
}
