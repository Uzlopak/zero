#include "runner/cache_trace.hpp"
#include "core/memory.hpp"
#include "runner/disk_cache.hpp"
#include "runner/ze.hpp"
#include <algorithm>
#include <chrono>
#include <iostream>

namespace zero {
namespace {
uint64_t cache_headroom(uint64_t reserve) {
  const auto free=available_memory();
  return free && *free>reserve?*free-reserve:0;
}

void report(const Status& status) {
  if (!status) std::cerr<<"disk cache: "<<status.error().message<<std::endl;
}
}

Status Qwen4Ze::materialize(const Checkpoint& entry) const {
  // Only the owning sequence may copy live rows. Published host rows
  // and any attached device prefix are immutable for all siblings.
  size_t need=0;
  for (const auto& segment:entry.segments) if (segment->rows.empty()) need+=segment->pending;
  if (need && need>cache_headroom(checkpoint_reserve())) return {};
  for (const auto& segment:entry.segments) {
    const Status copied=fetch_rows(*segment);
    if (!copied) return copied.error().code==ErrorCode::level_zero?copied:Status{};
  }
  return {};
}

void Qwen4Ze::join_checkpoint_pool(std::shared_ptr<CheckpointPool> pool) {
  // A spare per idle slot would escape the group ceiling.
  {
    std::lock_guard lock(spare_->mutex);
    spare_->enabled=false;
    spare_->block={};
  }
  pool_=std::move(pool);
  pool_slot_=pool_->attach(checkpoints_,[this](const Checkpoint& old) {
    if (const auto& disk=options_.disk_cache)
      report(disk->spill(checkpoint_layout_,old,cache_headroom(checkpoint_reserve())));
  });
}

std::optional<size_t> Qwen4Ze::pooled_checkpoint_bytes() const {
  if (!pool_) return {};
  const auto use=pool_->usage();
  return use.realized+use.reserved+use.pending;
}

Status Qwen4Ze::keep_checkpoint(std::shared_ptr<const Checkpoint> entry) {
  const auto& disk=options_.disk_cache;
  if (!disk && !pool_) {
    checkpoints_.add(std::move(entry));
    return {};
  }
  ZERO_ASSIGN(identity,state_identity());
  ZERO_CHECK(materialize(*entry));
  if (!entry->materialized()) return {};
  if (pool_) {
    if (pool_->add(pool_slot_,entry)) registry_->remember(identity,entry);
    else if (disk) report(disk->spill(identity,*entry,cache_headroom(checkpoint_reserve())));
    return {};
  }
  const auto before=disk?checkpoints_.entries():std::vector<CheckpointRegistry::Entry>{};
  checkpoints_.add(entry);
  const auto& kept=checkpoints_.entries();
  if (std::ranges::find(kept,entry)!=kept.end()) registry_->remember(identity,entry);
  else if (disk) report(disk->spill(identity,*entry,cache_headroom(checkpoint_reserve())));
  if (!disk) return {};
  for (const auto& old:before)
    if (old->tokens!=entry->tokens && std::ranges::find(kept,old)==kept.end())
      report(disk->spill(identity,*old,cache_headroom(checkpoint_reserve())));
  return {};
}

void Qwen4Ze::forget_removed() {
  const auto take=[&](const std::shared_ptr<DiskCache>& disk,uint64_t& seen) {
    if (!disk) return;
    for (const auto& gone:disk->removed_since(seen)) {
      if (gone.identity!=checkpoint_layout_) continue;
      // Of the same conversation: either begins the other.
      const auto same=[&](const Checkpoint& entry) {
        const auto n=std::min(entry.tokens.size(),gone.tokens.size());
        return std::ranges::equal(std::span(entry.tokens).first(n),std::span(gone.tokens).first(n));
      };
      if (pool_) pool_->forget(pool_slot_,same);
      else checkpoints_.forget(same);
    }
  };
  take(options_.disk_cache,removed_seen_);
  take(options_.start_cache,removed_starts_seen_);
}

Status Qwen4Ze::write_through() {
  const auto& disk=options_.disk_cache;
  if (!disk || failed_ || vision_ || tokens_.empty()) return {};
  forget_removed();
  const auto started=std::chrono::steady_clock::now();
  WriteThrough::Choice choice;
  {
    auto lock=pool_?pool_->guard():std::unique_lock<std::mutex>{};
    choice=write_through_.choose(checkpoints_.entries(),tokens_);
  }
  // Too short is not a write skipped for being busy: nothing is recorded or counted.
  if (!choice.entry || choice.entry->tokens.size()<disk->min_tokens()) return {};
  ZERO_ASSIGN(identity,state_identity());
  const auto queued=disk->offer(identity,*choice.entry,cache_headroom(checkpoint_reserve()),choice.replaces);
  if (!queued) {
    report(std::unexpected(queued.error()));
    return {};
  }
  if (*queued) write_through_.wrote(choice.entry->tokens);
  if (auto* metrics=options_.checkpoint_metrics.get()) {
    ++(*queued?metrics->write_throughs:metrics->write_throughs_skipped);
    metrics->write_through_nanoseconds+=uint64_t(std::chrono::duration_cast<std::chrono::nanoseconds>(
        std::chrono::steady_clock::now()-started).count());
  }
  return {};
}

Status Qwen4Ze::flush_disk_cache() {
  const auto& disk=options_.disk_cache;
  forget_removed();
  // Anchors are written as they are captured; this waits for the last write.
  Status started=options_.start_cache?options_.start_cache->flush():Status{};
  if (!disk) return started;
  // Disk-only mode can have a write in flight even when the sequence holds no entries. This path also runs
  // when model initialization failed before the runner could capture state.
  if (checkpoints_.entries().empty()) {
    auto flushed=disk->flush();
    return started?flushed:started;
  }
  ZERO_ASSIGN(identity,state_identity());
  Status result;
  for (const auto& entry:checkpoints_.entries()) {
    auto spilled=disk->spill(identity,*entry,cache_headroom(checkpoint_reserve()));
    if (!spilled && result) result=std::move(spilled);
  }
  auto flushed=disk->flush();
  auto both=result?std::move(flushed):std::move(result);
  return started?both:started;
}

size_t Qwen4Ze::shared_checkpoint(SharedCheckpointProbe& view) const {
  // Admission uses the layout verified at load. Restore checks the files again.
  if (options_.disk_cache || registry_.use_count()==1) return 0;
  return registry_->probe(checkpoint_layout_,view);
}

std::optional<size_t> Qwen4Ze::local_checkpoint(std::span<const uint32_t> input) const {
  if (options_.disk_cache) return {};
  size_t best=0;
  auto lock=pool_?pool_->guard():std::unique_lock<std::mutex>{};
  for (const auto& entry:checkpoints_.entries()) {
    const auto n=entry->tokens.size();
    if (n>best && n<input.size() && std::ranges::equal(entry->tokens,input.first(n)) && fits_state(*entry))
      best=n;
  }
  return best;
}

Result<size_t> Qwen4Ze::restore_checkpoint(std::span<const uint32_t> input, size_t beyond,
                                               const RestoreSelector& choose) {
  forget_removed();
  const auto start=std::chrono::steady_clock::now();
  auto source=&CheckpointMetrics::local;
  auto found=pool_?pool_->find(pool_slot_,input,beyond):checkpoints_.find(input,beyond);
  if (found && !fits_state(*found)) found.reset();
  CheckpointRegistry::Entry peer;
  if (registry_.use_count()>1 || options_.disk_cache || options_.start_cache) {
    ZERO_ASSIGN(identity,state_identity());
    peer=registry_->find(identity,input,found?found->tokens.size():beyond);
    if (peer && !fits_state(*peer)) peer.reset();
    if (peer && options_.disk_cache) {
      found=std::move(peer);
      source=&CheckpointMetrics::shared;
    }
    if (const auto& disk=options_.disk_cache) {
      bool pending=false;
      const auto candidate=disk->find(identity,input,found?found->tokens.size():beyond,
                                      checkpoints_.memory(),cache_headroom(checkpoint_reserve()),&pending);
      if (!candidate) report(std::unexpected(candidate.error()));
      else if (*candidate && fits_state(**candidate)) {
        found=*candidate;
        source=pending?&CheckpointMetrics::pending:&CheckpointMetrics::disk;
      }
    }
    // Conversation-start checkpoints last, after RAM, siblings and the disk cache. Any failure is a miss.
    if (const auto& opening=options_.start_cache) {
      const auto known=std::max({beyond,found?found->tokens.size():size_t(0),peer?peer->tokens.size():size_t(0)});
      const auto candidate=opening->find(identity,input,known,checkpoints_.memory(),
                                       cache_headroom(checkpoint_reserve()));
      if (!candidate) report(std::unexpected(candidate.error()));
      else if (*candidate && fits_state(**candidate)) {
        found=*candidate;
        peer.reset();
        source=&CheckpointMetrics::start;
      }
    }
    if (source!=&CheckpointMetrics::local) ZERO_CHECK(keep_checkpoint(found));
  }
  if (!options_.disk_cache) {
    if (choose && (found || peer)) {
      const auto local=found?found->tokens.size():0;
      const auto shared=peer?peer->tokens.size():0;
      ZERO_ASSIGN(selected,choose(local,shared));
      if (selected && selected!=local && selected!=shared)
        return failure("unavailable resume boundary",ErrorCode::internal);
      if (selected!=shared) peer.reset();
      if (!selected) found.reset();
    }
    if (peer) {
      found=std::move(peer);
      source=&CheckpointMetrics::shared;
      ZERO_CHECK(keep_checkpoint(found));
    }
  }
  if (found && (source==&CheckpointMetrics::local || source==&CheckpointMetrics::shared) &&
      (options_.disk_cache || options_.start_cache)) {
    ZERO_ASSIGN(identity,state_identity());
    for (const auto& disk:{options_.disk_cache,options_.start_cache})
      if (disk) disk->touch(identity,found->tokens);
  }
  auto* trace=CacheTrace::current;
  if(trace) trace->lookup_ms=CacheTrace::elapsed(start);
  if (!found) {
    // A predicted publication may have expired since admission. Protect a
    // private replay before Session can reset the previous conversation.
    ZERO_CHECK(weights_->protect_growth(beyond,beyond?weights_->prefix_rows_:0));
    return size_t(0);
  }
  size_t copied=0;
  ZERO_CHECK(apply(*found,&copied));
  const auto elapsed=std::chrono::steady_clock::now()-start;
  const auto restore_ms=std::chrono::duration<double,std::milli>(elapsed).count();
  if (pool_) pool_->restored(*found,restore_ms);
  if(trace) {
    trace->apply_ms=restore_ms-trace->lookup_ms;
    trace->copied=copied;
    trace->source=source==&CheckpointMetrics::local?"local":source==&CheckpointMetrics::shared?"shared":
                  source==&CheckpointMetrics::pending?"pending":source==&CheckpointMetrics::start?"start":"disk";
  }
  if (auto* metrics=options_.checkpoint_metrics.get()) {
    (metrics->*source).record(copied,uint64_t(std::chrono::duration_cast<std::chrono::nanoseconds>(elapsed).count()));
  }
  if (pool_ && !std::ranges::contains(checkpoints_.entries(),found)) live_.clear();
  else if (options_.disk_cache && (!checkpoints_.limits().count || found->bytes()>checkpoints_.limits().bytes))
    live_.clear();
  return found->tokens.size();
}
}
