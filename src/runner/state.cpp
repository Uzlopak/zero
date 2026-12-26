#include "runner/cache_trace.hpp"
// Sequence checkpoints can retain an immutable device prefix. Files contain host rows only.
#include "core/memory.hpp"
#include "runner/disk_cache.hpp"
#include "runner/identity.hpp"
#include "runner/shared.hpp"
#include "runner/ze.hpp"

#include <algorithm>
#include <iostream>
#include <mutex>

namespace zero {
namespace {
// Version 5 is the original mixed path. Version 6 was used by the all-scalar
// parity experiment. Packed NVFP4 has a different recurrent state from both.
constexpr uint64_t layout_version=5, packed_layout_version=7;

// Host allocations, which the GPU copies to and from directly and far faster than the heap. Allocating one costs
// more than copying it, so the last freed block of `reused` bytes (a checkpoint's recurrent state) waits for the next.
HostAlloc host_allocations(ZeContext& context, size_t reused, const auto& spare) {
  return [&context,spare,reused](size_t size) -> Result<std::shared_ptr<uint8_t>> {
    auto buffer=std::make_shared<ZeBuffer>();
    {
      std::lock_guard lock(spare->mutex);
      if (spare->enabled && spare->block.size()==size) *buffer=std::move(spare->block);
    }
    if (!buffer->size()) {
      auto made=ZeBuffer::create(context,size,ZeMemory::host);
      // No memory: the checkpoint is left out, the device goes on.
      if (!made) return failure(made.error().message,ErrorCode::internal);
      *buffer=std::move(*made);
    }
    return std::shared_ptr<uint8_t>(buffer->data<uint8_t>(),[buffer,spare,reused](uint8_t*) mutable {
      {
        std::lock_guard lock(spare->mutex);
        if (spare->enabled && buffer->size()==reused && !spare->block.size()) spare->block=std::move(*buffer);
      }
      // Weak budget keys can outlive the last slice and its custom deleter.
      buffer.reset();
    });
  };
}

[[nodiscard]] Result<std::vector<HostBytes>> capture_block(ZeContext& context,ZeCopyBatch& batch,const HostAlloc& allocator,
                                            std::span<const std::pair<const void*,size_t>> sources) {
  std::vector<size_t> sizes;
  sizes.reserve(sources.size());
  for(const auto& [source,size]:sources) sizes.push_back(size);
  ZERO_ASSIGN(block,host_block(sizes,allocator));
  std::vector<ZeCopyRegion> transfers;
  transfers.reserve(sources.size());
  for(size_t i=0;i<sources.size();++i) {
    const auto [source,size]=sources[i];
    if (!size) continue;
    transfers.push_back({block[i].span(),{static_cast<const uint8_t*>(source),size},size});
  }
  ZERO_CHECK(batch.run(context,transfers));
  return block;
}
}

StateRows Qwen4Ze::state_rows(const std::string& name, size_t size) const noexcept {
  return qwen4_state_rows(name,size,positions_,qsa_stride(),c_.pool);
}

// What must match for a saved sequence to mean the same thing: the model file, the shapes the buffers were sized
// by, and the options that change their layout or contents.
Result<uint64_t> Qwen4Ze::state_identity() const {
  ZERO_ASSIGN(sources,checkpoint_source_identity(file_.descriptor(),engram_.file().descriptor(),options_.dflash2));
  if (sources!=source_identity_)
    return failure("Qwen4: model, engram or drafter changed while loaded; reload before using the prompt cache",
                   ErrorCode::validation);
  uint64_t hash=1469598103934665603ull;
  const auto version=packed_trunk()?packed_layout_version:layout_version;
  for (const uint64_t value:{version,sources,uint64_t(file_.mapped_size()),file_.tensor_count(),uint64_t(layers_),
                             uint64_t(c_.kv_heads),uint64_t(c_.value_heads),uint64_t(c_.state_size),uint64_t(c_.pool),
                             uint64_t(positions_),uint64_t(options_.nvfp4_kv),uint64_t(options_.qsa),
                             uint64_t(options_.draft),uint64_t(weights_->states().size()),
                             uint64_t(options_.batched),uint64_t(options_.draft_prefill),
                             uint64_t(options_.qsa_pair),
                             uint64_t(options_.taps.size()),uint64_t(options_.dflash2_exact_tail),
                             uint64_t(engram_.file().mapped_size()),engram_.rows(),uint64_t(engram_.row_bytes())})
    hash=(hash^value)*1099511628211ull;
  for (const auto layer:options_.taps) hash=(hash^layer)*1099511628211ull;
  if (!options_.taps.empty()) hash=(hash^qwen4_tap_rows(positions_))*1099511628211ull;
  return hash;
}

void Qwen4Ze::keep_checkpoints_in_host_memory() {
  size_t recurrent=0;
  for (const auto& [source,size]:whole_buffers()) recurrent+=size;
  checkpoints_=CheckpointStore(options_.checkpoints,host_allocations(*context_,recurrent,spare_),options_.checkpoint_metrics);
}

std::vector<std::pair<const void*,size_t>> Qwen4Ze::whole_buffers() const {
  std::vector<std::pair<const void*,size_t>> out;
  for (const auto& [name,buffer]:weights_->states())
    if (!state_rows(name,buffer->size()).row) out.emplace_back(buffer->mapped(),buffer->size());
  if (options_.draft) out.emplace_back(s_->residual->mapped(),size_t(c_.hidden)*c_.hc_count*4);
  return out;
}

Status Qwen4Ze::fetch_rows(Segment& segment) const {
  if (!segment.rows.empty()) return {};
  std::vector<std::pair<const void*,size_t>> sources;
  for (const auto& [name,buffer]:weights_->states()) {
    const StateRows rows=state_rows(name,buffer->size());
    if (!rows.row) continue;
    auto range=qwen4_state_range(rows,segment.from,segment.to,buffer->size());
    if (KvCopyPin::attention(name)) {
      if (segment.device) {
        sources.emplace_back(nullptr,0);
        continue;
      }
      if (bound_prefix_) {
        if (segment.from<bound_prefix_->to) return failure("checkpoint overlaps shared KV");
        range.offset-=rows.row*bound_prefix_->to;
      }
    }
    sources.emplace_back(buffer->data<uint8_t>()+range.offset,range.bytes);
  }
  ZERO_ASSIGN(copied,capture_block(*context_,checkpoint_copies_,checkpoints_.memory(),sources));
  segment.rows=std::move(copied);
  return {};
}

Status Qwen4Ze::rewind(size_t position) {
  kv_source_.retire();
  size_t kept=0;
  while (kept<live_.size() && live_[kept]->to<=position) ++kept;
  Status out;
  for (size_t i=kept;i<live_.size();++i) {
    Segment& segment=*live_[i];
    if (!segment.rows.empty()) continue;
    Status status;
    if (failed_ || !out) status=failure("Qwen4: rows lost",ErrorCode::internal);
    // The oldest make room when memory is short; only live_ holds a segment nothing shares any more.
    while (status && live_[i].use_count()>1) {
      const auto free=available_memory();
      if (!free) status=std::unexpected(free.error());
      else if (*free>=segment.pending+checkpoint_reserve()) break;
      else if (!checkpoints_.evict()) status=failure("Qwen4: not enough memory",ErrorCode::internal);
    }
    // Without a pool, rows left in the state were not charged to the RAM cache until now.
    if (status && live_[i].use_count()>1 && (pool_ || checkpoints_.make_room(segment))) status=fetch_rows(segment);
    if (segment.rows.empty()) checkpoints_.drop(&segment);
    if (!status && status.error().code==ErrorCode::level_zero) out=status;
  }
  live_.resize(kept);
  return out;
}

// whole: the buffers of whole_buffers(), in order; a segment's rows: the split buffers of weights_->states().
Result<std::shared_ptr<const Checkpoint>> Qwen4Ze::capture(bool end,CheckpointRetention retention) {
  if (failed_ || tokens_.empty()) return failure("Qwen4: no sequence to keep");
  ZERO_CHECK(settle());
  if (bound_prefix_ && live_.empty()) live_.push_back(bound_prefix_);
  const size_t count=tokens_.size(), covered=live_.empty()?0:live_.back()->to;
  // One position before the last segment's end: the MTP block's row there is written after the segment is made.
  const size_t from=covered && !bound_prefix_?covered-1:covered;
  const auto whole=whole_buffers();
  uint64_t need=0;
  for (const auto& [source,size]:whole) need+=size;
  // The oldest make room when memory is short.
  for (;;) {
    ZERO_ASSIGN(free,available_memory());
    if (free>=need+checkpoint_reserve()) break;
    if (retention.optional || !(pool_?pool_->evict():checkpoints_.evict())) return failure("Qwen4: not enough memory for a checkpoint",ErrorCode::unsupported);
  }
  const auto made=std::make_shared<Checkpoint>();
  made->tokens=tokens_;
  made->end=end;
  made->retention=retention;
  made->draft_position=draft_position_;
  ZERO_ASSIGN(copied,capture_block(*context_,checkpoint_copies_,checkpoints_.memory(),whole));
  made->whole=std::move(copied);
  ZERO_CHECK(publish_prefix(*made));
  if (!made->segments.empty()) return std::shared_ptr<const Checkpoint>(made);
  if (covered<count) {
    auto segment=std::make_shared<Segment>();
    segment->from=uint32_t(from);
    segment->to=uint32_t(count);
    for (const auto& [name,buffer]:weights_->states()) {
      const StateRows rows=state_rows(name,buffer->size());
      if (rows.row) segment->pending+=qwen4_state_range(rows,from,count,buffer->size()).bytes;
    }
    live_.push_back(std::move(segment));
  }
  made->segments=live_;
  if (device_kv_copy_ && prefill_group() && sequence_group() && !dflash_ && !options_.ngram)
    made->device_rows=kv_source_.publish({context_.get(),sequence_group(),checkpoint_layout_},
                                         weights_->states(),count);
  return std::shared_ptr<const Checkpoint>(made);
}

// Whether the checkpoint's buffers are the ones this model would capture at its length.
bool Qwen4Ze::fits_state(const Checkpoint& saved) const noexcept {
  const size_t count=saved.tokens.size();
  if (!count || count>positions_ || saved.segments.empty()) return false;
  size_t covered=0;
  for (const auto& segment:saved.segments) {
    if (!segment || segment->from>covered || segment->to<=covered || segment->to>count) return false;
    if (segment->device && (covered || segment->from || segment->device->boundary()<segment->to ||
        segment->device_bytes!=segment->device->bytes() || !segment->device->matches(
            {context_.get(),sequence_group(),checkpoint_layout_}))) return false;
    if (covered && saved.segments.front()->device && segment->from<saved.segments.front()->to) return false;
    size_t at=0;
    // Rows not copied out are good only while the state still holds them.
    if (segment->rows.empty()) {
      if (segment->device || std::ranges::find(live_,segment)==live_.end()) return false;
      covered=segment->to;
      continue;
    }
    for (const auto& [name,buffer]:weights_->states()) {
      const StateRows rows=state_rows(name,buffer->size());
      if (!rows.row) continue;
      if (at>=segment->rows.size()) return false;
      const auto bytes=qwen4_state_range(rows,segment->from,segment->to,buffer->size()).bytes;
      if (segment->device && KvCopyPin::attention(name)) {
        const auto* view=segment->device->find(name);
        if (!view || view->size()!=rows.row*segment->device->boundary() || segment->rows[at].size()) return false;
      } else if (segment->rows[at].size()!=bytes) return false;
      ++at;
    }
    if (at!=segment->rows.size()) return false;
    covered=segment->to;
  }
  if (covered!=count) return false;
  size_t at=0;
  for (const auto& [name,buffer]:weights_->states())
    if (!state_rows(name,buffer->size()).row && (at>=saved.whole.size() || saved.whole[at++].size()!=buffer->size()))
      return false;
  if (options_.draft) {
    if (at>=saved.whole.size() || saved.whole[at++].size()!=size_t(c_.hidden)*c_.hc_count*4) return false;
    if (saved.draft_position>count) return false;
  }
  return at==saved.whole.size();
}

Status Qwen4Ze::apply(const Checkpoint& saved,size_t* copied,size_t* device_bytes) {
  if (saved.segments.empty() || !saved.segments.front()) return failure("missing checkpoint segments");
  auto next=saved.segments.front()->device && can_share_kv()?saved.segments.front():nullptr;
  if (saved.segments.front()->device && !fits_state(saved)) return failure("invalid shared KV checkpoint");
  if (!saved.segments.front()->device && bound_prefix_) {
    ZERO_ASSIGN(retained,retain_prefix(saved));
    next=std::move(retained);
  }
  const bool rebased=next && next!=saved.segments.front();
  if (next && !weights_->kv_kernels_) {
    ZERO_ASSIGN(kernels,KvKernels::create(*context_,kernel_directory_));
    weights_->kv_kernels_=std::move(kernels);
  }
  ZERO_CHECK(weights_->prepare_restore(saved.tokens.size(),next?next->to:0));
  // The rows of the segments the state already shares with it stay where they are.
  size_t shared=0;
  if (!failed_ && next==bound_prefix_)
    while (shared<live_.size() && shared<saved.segments.size() && live_[shared]==saved.segments[shared]) ++shared;
  if (const Status status=rewind(shared?live_[shared-1]->to:0);!status) {
    reset();
    return status;
  }
  // The batch replaces every whole buffer. A failed transfer drains before
  // reset clears recurrent state, and only success publishes a new position.
  clear_sequence_metadata();
  size_t total=0,direct=0;
  const auto restore=[&]()->Status {
    std::vector<ZeCopyRegion> transfers;
    transfers.reserve(saved.whole.size()+weights_->states().size());
    // The pin spans submission and synchronization. All other state, including
    // mutable pooled keys and the exact recurrent snapshot, stays host-backed.
    auto pin=device_kv_copy_ && shared<saved.segments.size()
        ?KvCopyPin::acquire(saved.device_rows,{context_.get(),sequence_group(),checkpoint_layout_})
        :std::nullopt;
    for (const auto& segment:std::span(saved.segments).subspan(shared)) {
      if (segment->rows.empty()) return failure("Qwen4: a checkpoint's rows are gone",ErrorCode::internal);
      size_t at=0;
      // Neighboring segments may share an MTP or pooled row. The later
      // segment must win, even on a queue that reorders independent copies.
      bool boundary=!transfers.empty();
      for (const auto& [name,buffer]:weights_->states()) {
        const StateRows rows=state_rows(name,buffer->size());
        if (!rows.row) continue;
        if (pin && KvCopyPin::attention(name)) { ++at; continue; }
        auto range=qwen4_state_range(rows,segment->from,segment->to,buffer->size());
        if(at>=segment->rows.size() || range.offset>buffer->size()) return failure("invalid checkpoint row");
        auto source=segment->rows[at++].span();
        if (KvCopyPin::attention(name)) {
          if (next) {
            if (segment->to<=next->to) continue;
            const auto first=std::max(segment->from,next->to);
            const auto skip=(first-segment->from)*rows.row;
            if (skip>source.size() || skip>range.bytes) return failure("invalid shared KV tail");
            source=source.subspan(skip);
            range.bytes-=skip;
            range.offset=(first-next->to)*rows.row;
          } else if (segment->device) {
            const auto* view=segment->device->find(name);
            if (!view) return failure("missing device checkpoint rows");
            source={view->data<uint8_t>(),range.bytes};
            direct+=range.bytes;
          }
        }
        auto target=std::span(buffer->data<uint8_t>(),buffer->size()).subspan(range.offset);
        transfers.push_back({target,source,range.bytes,boundary});
        if(range.bytes) boundary=false;
      }
    }
    if (pin) {
      const auto from=shared?saved.segments[shared-1]->to:0;
      ZERO_ASSIGN(bytes,pin->append(weights_->states(),positions_,from,saved.tokens.size(),transfers));
      direct=bytes;
    }
    size_t at=0;
    for (const auto& [name,buffer]:weights_->states()) {
      if (state_rows(name,buffer->size()).row) continue;
      if(at>=saved.whole.size()) return failure("missing whole checkpoint buffer");
      transfers.push_back({{buffer->data<uint8_t>(),buffer->size()},saved.whole[at++].span(),buffer->size()});
    }
    if (options_.draft) {
      if(at>=saved.whole.size()) return failure("missing draft checkpoint buffer");
      transfers.push_back({{s_->residual->data<uint8_t>(),s_->residual->size()},saved.whole[at].span(),
                           size_t(c_.hidden)*c_.hc_count*4});
    }
    if (copied) for (const auto& region:transfers) total+=region.bytes;
    return checkpoint_copies_.run(*context_,transfers);
  };
  if (const Status status=restore();!status) {
    reset();
    return status;
  }
  // The old binding stays pinned through the last copy. No graph can
  // observe the new boundary until the entire restore has drained.
  bind_prefix(std::move(next));
  if (auto status=release_abandoned(saved.tokens.size());!status) {
    reset();
    return status;
  }
  failed_=false;
  tokens_=saved.tokens;
  // A contiguous fallback has copied the device root into private KV.
  // Future checkpoints must describe that layout even after a mode switch.
  if (rebased) live_={bound_prefix_};
  else if (!bound_prefix_ && saved.segments.front()->device) live_.clear();
  else live_=saved.segments;
  draft_position_=saved.draft_position;
  if (copied) *copied=total;
  if (device_bytes) *device_bytes=direct;
  return {};
}

Status Qwen4Ze::checkpoint(bool end,CheckpointRetention retention) {
  auto* trace=CacheTrace::current;
  const auto started=trace?CacheTrace::Clock::now():CacheTrace::Clock::time_point{};
  if (vision_) return {};
  if (failed_ || tokens_.empty()) return {};
  if (!options_.disk_cache && (!checkpoints_.limits().bytes || !checkpoints_.limits().count)) return {};
  // One that alone exceeds the limit would not be kept: its rows are not copied, or held, either.
  size_t bytes=0,kept_whole=0;
  for (const auto& [name,buffer]:weights_->states()) {
    const StateRows rows=state_rows(name,buffer->size());
    bytes+=rows.row?qwen4_state_range(rows,0,tokens_.size(),buffer->size()).bytes:buffer->size();
    if (!rows.row) kept_whole+=buffer->size();
  }
  // One slot without a disk cache leaves the rows in the state until something overwrites them: they take no
  // host memory yet. A pool or a disk cache copies them at once.
  const size_t charged=pool_ || options_.disk_cache?bytes:kept_whole;
  if (!options_.disk_cache && charged>checkpoints_.limits().bytes) {
    if(trace) {trace->miss="size_limit";trace->capture_ms+=CacheTrace::elapsed(started);}
    live_.clear();
    return {};
  }
  if (retention.optional) {
    // Leave room for the regular end snapshot. An optional copy must never
    // displace a required entry, even when the host headroom guard fires.
    const auto limit=checkpoints_.limits();
    const auto used=pooled_checkpoint_bytes().value_or(checkpoints_.bytes());
    if (limit.count<=1 || used>limit.bytes || charged>(limit.bytes-used)/2 ||
        !checkpoints_.accepts_tail(tokens_)) return {};
  }
  // Under memory pressure the anchor is an ordinary checkpoint: not protected and not written.
  if (retention.anchor) {
    const auto free=available_memory();
    if (!anchor_fits(bytes,free?*free:0,checkpoint_reserve())) retention.anchor=false;
  }
  // With a start cache the disk copy serves later restores, so the RAM copy is an ordinary entry.
  const bool anchor=retention.anchor && options_.start_cache;
  if (anchor) retention.anchor=false;
  const auto made=capture(end,retention);
  if (!made) {
    // No memory for a copy: no checkpoint, the sequence goes on.
    if (made.error().code==ErrorCode::level_zero) return std::unexpected(made.error());
    if(trace) {trace->miss="capture_failed";trace->capture_ms+=CacheTrace::elapsed(started);}
    return {};
  }
  if (trace) for (const auto& buffer:(*made)->whole) trace->recurrent_bytes+=buffer.size();
  // A full publication supersedes this slot's periodic row snapshots.
  // Let the pool reclaim them before reserving the replacement. The
  // contiguous GPU state remains valid even if admission is denied.
  if (!bound_prefix_ && (*made)->segments.front()->device) live_.clear();
  ZERO_CHECK(keep_checkpoint(*made));
  if (anchor) {
    // Written once, streamed from the live and prefix rows before the sequence moves on: no host copy of the
    // whole. A failed write is reported and never fails the request; a device failure still does.
    ZERO_ASSIGN(identity,state_identity());
    const auto& start=options_.start_cache;
    if (!start->holds(identity,(*made)->tokens)) {
      auto stream=anchor_stream(**made);
      Status stored=stream?start->store(identity,*stream):Status(std::unexpected(stream.error()));
      if (!stored && stored.error().code==ErrorCode::level_zero) return stored;
      if (!stored) std::cerr<<"start cache: "<<stored.error().message<<std::endl;
    }
  }
  if (!bound_prefix_ && (*made)->segments.front()->device && std::ranges::contains(checkpoints_.entries(),*made)) {
    live_=(*made)->segments;
    bind_prefix(live_.front());
    if (auto status=release_abandoned(tokens_.size());!status) { reset();return status; }
  }
  if(trace) trace->capture_ms+=CacheTrace::elapsed(started);
  if (pool_ && !std::ranges::contains(checkpoints_.entries(),*made)) {
    if (trace) trace->miss="size_limit";
    live_.clear();
  } else if (options_.disk_cache && (!checkpoints_.limits().count || (*made)->bytes()>checkpoints_.limits().bytes))
    live_.clear();
  return {};
}

Status Qwen4Ze::save_state(const std::string& path) {
  if (vision_) return failure("cannot save image state in a token-only cache");
  ZERO_ASSIGN(identity,state_identity());
  ZERO_ASSIGN(current,capture(true));
  ZERO_CHECK(keep_checkpoint(current));
  // A file needs the rows themselves. They stay in the state as well.
  for (const auto& segment:live_) ZERO_CHECK(fetch_rows(*segment));
  // The sequence as it stands is written even when the limits keep no checkpoints.
  auto entries=checkpoints_.entries();
  if (std::ranges::find(entries,current)==entries.end()) {
    entries.push_back(current);
    if (pool_) live_.clear();
  }
  ZERO_CHECK(host_snapshots(entries));
  return write_checkpoints(path,identity,entries);
}

Result<size_t> Qwen4Ze::load_state(const std::string& path, std::span<const uint32_t> input) {
  if (failed_) return size_t(0);
  ZERO_ASSIGN(identity,state_identity());
  // The file's longest for this prompt is restored even when the limits keep none of them.
  std::shared_ptr<const Checkpoint> best;
  CheckpointStore loaded({SIZE_MAX,SIZE_MAX},checkpoints_.memory());
  const Status read=read_checkpoints(path,identity,loaded,
      [](const Checkpoint& c, const void* model) { return static_cast<const Qwen4Ze*>(model)->fits_state(c); },this);
  // Without the memory for the file's checkpoints the prompt is read as without a cache.
  if (!read && read.error().code!=ErrorCode::internal) return std::unexpected(read.error());
  best=loaded.find(input);
  for (const auto& entry:loaded.entries()) ZERO_CHECK(keep_checkpoint(entry));
  if (!best) return size_t(0);
  ZERO_CHECK(apply(*best));
  if (pool_ && !std::ranges::contains(checkpoints_.entries(),best)) live_.clear();
  return best->tokens.size();
}
}
