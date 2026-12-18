#include "core/cache_trace.hpp"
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
  // Only the owning sequence may copy live rows. Once registered, sibling slots can read this immutable host state.
  size_t need=0;
  for (const auto& segment:entry.segments) if (segment->rows.empty()) need+=segment->pending;
  if (need && need>cache_headroom(reserve_)) return {};
  for (const auto& segment:entry.segments) {
    const Status copied=fetch_rows(*segment);
    if (!copied) return copied.error().code==ErrorCode::level_zero?copied:Status{};
  }
  return {};
}

Status Qwen4Ze::keep_checkpoint(std::shared_ptr<const Checkpoint> entry) {
  const auto& disk=options_.disk_cache;
  if (!disk && registry_.use_count()==1) {
    checkpoints_.add(std::move(entry));
    return {};
  }
  ZERO_ASSIGN(identity,state_identity());
  ZERO_CHECK(materialize(*entry));
  if (!entry->materialized() && disk) return {};
  const auto before=disk?checkpoints_.entries():std::vector<CheckpointRegistry::Entry>{};
  checkpoints_.add(entry);
  const auto& kept=checkpoints_.entries();
  if (std::ranges::find(kept,entry)!=kept.end()) registry_->remember(identity,entry);
  else if (disk) report(disk->spill(identity,*entry,cache_headroom(reserve_)));
  if (!disk) return {};
  for (const auto& old:before)
    if (old->tokens!=entry->tokens && std::ranges::find(kept,old)==kept.end())
      report(disk->spill(identity,*old,cache_headroom(reserve_)));
  return {};
}

Status Qwen4Ze::flush_disk_cache() {
  const auto& disk=options_.disk_cache;
  if (!disk) return {};
  // Disk-only mode can have a write in flight even when the sequence holds no entries. This path also runs
  // when model initialization failed before the runner could capture state.
  if (checkpoints_.entries().empty()) return disk->flush();
  ZERO_ASSIGN(identity,state_identity());
  Status result;
  for (const auto& entry:checkpoints_.entries()) {
    auto spilled=disk->spill(identity,*entry,cache_headroom(reserve_));
    if (!spilled && result) result=std::move(spilled);
  }
  auto flushed=disk->flush();
  return result?flushed:result;
}

Result<size_t> Qwen4Ze::restore_checkpoint(std::span<const uint32_t> input, size_t beyond) {
  const auto start=std::chrono::steady_clock::now();
  auto source=&CheckpointMetrics::local;
  auto found=checkpoints_.find(input,beyond);
  if (found && !fits_state(*found)) found.reset();
  if (registry_.use_count()>1 || options_.disk_cache) {
    ZERO_ASSIGN(identity,state_identity());
    auto peer=registry_->find(identity,input,found?found->tokens.size():beyond);
    if (peer && fits_state(*peer)) {
      found=std::move(peer);
      source=&CheckpointMetrics::shared;
    }
    if (const auto& disk=options_.disk_cache) {
      bool pending=false;
      const auto candidate=disk->find(identity,input,found?found->tokens.size():beyond,
                                      checkpoints_.memory(),cache_headroom(reserve_),&pending);
      if (!candidate) report(std::unexpected(candidate.error()));
      else if (*candidate && fits_state(**candidate)) {
        found=*candidate;
        source=pending?&CheckpointMetrics::pending:&CheckpointMetrics::disk;
      }
    }
    if (source!=&CheckpointMetrics::local) ZERO_CHECK(keep_checkpoint(found));
  }
  auto* trace=CacheTrace::current;
  if(trace) trace->lookup_ms=CacheTrace::elapsed(start);
  if (!found) return size_t(0);
  size_t copied=0;
  ZERO_CHECK(apply(*found,&copied));
  if(trace) {
    trace->apply_ms=CacheTrace::elapsed(start)-trace->lookup_ms;
    trace->copied=copied;
    trace->source=source==&CheckpointMetrics::local?"local":source==&CheckpointMetrics::shared?"shared":
                  source==&CheckpointMetrics::pending?"pending":"disk";
  }
  if (auto* metrics=options_.checkpoint_metrics.get()) {
    const auto elapsed=std::chrono::steady_clock::now()-start;
    (metrics->*source).record(copied,uint64_t(std::chrono::duration_cast<std::chrono::nanoseconds>(elapsed).count()));
  }
  if (options_.disk_cache && (!checkpoints_.limits().count || found->bytes()>checkpoints_.limits().bytes))
    live_.clear();
  return found->tokens.size();
}
}
