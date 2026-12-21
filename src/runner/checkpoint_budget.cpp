#include "runner/checkpoint_budget.hpp"

#include <algorithm>
#include <chrono>
#include <limits>

namespace zero {
namespace {
size_t add_bytes(size_t total, size_t bytes) {
  constexpr auto max = std::numeric_limits<size_t>::max();
  return bytes > max - total ? max : total + bytes;
}

std::unexpected<Error> no_room() {
  return failure("checkpoint exceeds the available RAM budget");
}
}

CheckpointBudget::Blocks CheckpointBudget::blocks(std::span<const HostBytes> buffers) {
  Blocks result;
  for (const auto& buffer : buffers) {
    auto owner=buffer.backing_owner();
    if (!owner.expired()) result.try_emplace(owner,buffer.backing_size());
  }
  return result;
}

CheckpointBudget::Pending CheckpointBudget::pending() const {
  Pending result;
  for (const auto& reference : references_) {
    if (const auto entry = reference.entry.lock())
      for (const auto& segment : entry->segments)
        if (segment->rows.empty() && !copying_.contains(segment.get()))
          result.try_emplace(segment.get(), segment->pending);
  }
  return result;
}

CheckpointBudget::Usage CheckpointBudget::usage() const {
  Usage result{.reserved = reserved_};
  for (const auto& [owner, size] : blocks_)
    if (!owner.expired()) result.realized = add_bytes(result.realized, size);
  for (const auto& [segment, size] : pending()) result.pending = add_bytes(result.pending, size);
  return result;
}

bool CheckpointBudget::fits(size_t requested, size_t releasing) const {
  const auto current = usage();
  size_t available = limit_;
  for (size_t size : {current.realized, current.pending, current.reserved - releasing}) {
    if (size > available) return false;
    available -= size;
  }
  return requested <= available;
}

size_t CheckpointBudget::new_bytes(const Blocks& candidate) const {
  size_t total = 0;
  for (const auto& [owner, size] : candidate)
    if (!blocks_.contains(owner)) total = add_bytes(total, size);
  return total;
}

void CheckpointBudget::reconcile() {
  std::erase_if(references_, [](const auto& item) { return item.entry.expired(); });
  // External readers can outlive every slot membership and still own a block.
  std::erase_if(blocks_, [](const auto& item) { return item.first.expired(); });
}

std::vector<CheckpointBudget::Entry> CheckpointBudget::entries(Slot slot) const {
  std::vector<Entry> result;
  for (const auto& reference : references_)
    if (reference.slot == slot)
      if (auto entry = reference.entry.lock()) result.push_back(std::move(entry));
  return result;
}

void CheckpointBudget::touch(Slot slot, const Entry& entry) {
  const auto found = std::ranges::find_if(references_, [&](const auto& item) {
    return item.slot == slot && item.address == entry.get() && !item.entry.expired();
  });
  if (found != references_.end()) {
    if (policy_==serve::EvictionPolicy::recurrent_rebuild) found->last_ms=now_ms();
    std::rotate(found, found + 1, references_.end());
  }
}

void CheckpointBudget::erase(Slot slot, const Checkpoint* entry) {
  std::erase_if(references_, [&](const auto& item) { return item.slot == slot && item.address == entry; });
  reconcile();
}

bool CheckpointBudget::protected_entry(const Checkpoint& entry) const {
  return pins_.contains(&entry) || std::ranges::any_of(entry.segments, [&](const auto& segment) {
    return copying_.contains(segment.get());
  });
}

Result<size_t> CheckpointBudget::additional(const Checkpoint& entry) const {
  auto candidate=blocks(entry.whole);
  for (const auto& segment:entry.segments) {
    candidate.merge(blocks(segment->rows));
    if (segment->device) candidate.try_emplace(segment->device,segment->device_bytes);
  }
  // A non-evictable reservation reduces the largest admissible snapshot.
  size_t available=limit_-reserved_;
  for (const auto& [owner,size]:candidate) {
    if (size>available) return no_room();
    available-=size;
  }
  return new_bytes(candidate);
}

bool CheckpointBudget::evict_one(const Evict& evict,bool optional_only) {
  if (!evict) return false;
  const auto remove=[&]{return policy_==serve::EvictionPolicy::global_lru ?
      evict_lru(evict,optional_only) : evict_ranked(evict,optional_only);};
  if (!stats_) return remove();
  const auto before=usage().realized;
  const auto start=std::chrono::steady_clock::now();
  const auto removed=remove();
  stats_->elapsed_ms+=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-start).count();
  stats_->freed+=before-std::min(before,usage().realized);
  stats_->decisions+=removed;
  return removed;
}

const Checkpoint* CheckpointBudget::kept_anchor() const {
  for (auto it=references_.rbegin();it!=references_.rend();++it)
    if (const auto entry=it->entry.lock();entry && entry->retention.anchor) return it->address;
  return nullptr;
}

bool CheckpointBudget::evict_lru(const Evict& evict,bool optional_only) {
  const auto* kept=kept_anchor();
  auto oldest=references_.end();
  bool oldest_anchor=false;
  for (auto it=references_.begin();it!=references_.end();++it) {
    auto entry=it->entry.lock();
    if (!entry || (optional_only && !entry->retention.optional) || protected_entry(*entry)) continue;
    // Optional first, then the oldest entry, the kept anchor last.
    if (entry->retention.optional) {
      oldest=it;
      break;
    }
    if (oldest==references_.end() || (oldest_anchor && entry.get()!=kept)) {
      oldest=it;
      oldest_anchor=entry.get()==kept;
    }
  }
  if (oldest == references_.end()) return false;
  const auto entry = *oldest;
  references_.erase(oldest);
  evict(entry.slot, entry.address);
  reconcile();
  return true;
}

Status CheckpointBudget::make_room(size_t bytes, const Evict& evict) {
  if (!limit_ || bytes > limit_ || reserved_ > limit_ - bytes) return no_room();
  reconcile();
  while (!fits(bytes)) if (!evict_one(evict)) return no_room();
  return {};
}

Result<CheckpointBudget::Reservation> CheckpointBudget::reserve(size_t bytes, const Evict& evict) {
  ZERO_CHECK(make_room(bytes, evict));
  return Reservation(*this, bytes);
}

Result<CheckpointBudget::Reservation> CheckpointBudget::reserve_pending(
    const std::shared_ptr<Segment>& segment, size_t bytes, const Evict& evict) {
  const auto promises = pending();
  const auto found = promises.find(segment.get());
  if (found == promises.end()) return failure("checkpoint segment has no available copy promise");

  // Move the existing promise into the reservation before checking capacity.
  copying_.insert(segment.get());
  const size_t requested = std::max(bytes, found->second);
  if (auto room = make_room(requested, evict); !room) {
    copying_.erase(segment.get());
    return std::unexpected(std::move(room.error()));
  }
  return Reservation(*this, requested, segment);
}

Status CheckpointBudget::publish(Slot slot, const Entry& entry, size_t releasing) {
  if (!entry) return failure("cannot publish an empty checkpoint");
  auto candidate = blocks(entry->whole);
  auto promises = pending();
  size_t added = 0;
  for (const auto& segment : entry->segments) {
    if (!segment) return failure("checkpoint contains an empty segment");
    if (segment->rows.empty()) {
      if (!copying_.contains(segment.get()) && promises.try_emplace(segment.get(), segment->pending).second) {
        if (segment->pending > limit_ - added) return no_room();
        added += segment->pending;
      }
    } else {
      candidate.merge(blocks(segment->rows));
      if (segment->device) candidate.try_emplace(segment->device,segment->device_bytes);
    }
  }
  const size_t realized = new_bytes(candidate);
  if (realized > limit_ - added || !fits(added + realized, releasing)) return no_room();
  blocks_.merge(candidate);
  const auto existing = std::ranges::find_if(references_, [&](const auto& item) {
    return item.slot == slot && item.address == entry.get() && !item.entry.expired();
  });
  if (existing == references_.end()) {
    references_.push_back({slot, entry.get(), entry});
    if (policy_==serve::EvictionPolicy::recurrent_rebuild) references_.back().last_ms=now_ms();
  }
  else std::rotate(existing, existing + 1, references_.end());
  return {};
}

Status CheckpointBudget::materialize(Segment& segment, std::vector<HostBytes> rows, size_t releasing) {
  if (rows.empty() || !segment.rows.empty()) return failure("invalid checkpoint copy result");
  auto candidate = blocks(rows);
  if (!fits(new_bytes(candidate), releasing)) return no_room();
  blocks_.merge(candidate);
  segment.rows = std::move(rows);
  return {};
}

CheckpointBudget::Reservation::Reservation(CheckpointBudget& budget, size_t bytes,
                                            std::shared_ptr<Segment> pending)
    : budget_(&budget), bytes_(bytes), pending_(std::move(pending)) {
  budget_->reserved_ += bytes_;
}

CheckpointBudget::Reservation::Reservation(Reservation&& other) noexcept
    : budget_(std::exchange(other.budget_, nullptr)), bytes_(other.bytes_),
      pending_(std::move(other.pending_)) {}

CheckpointBudget::Reservation::~Reservation() { cancel(); }

void CheckpointBudget::Reservation::cancel() {
  if (!budget_) return;
  budget_->reserved_ -= bytes_;
  if (pending_) budget_->copying_.erase(pending_.get());
  pending_.reset();
  budget_->reconcile();
  budget_ = nullptr;
}

Status CheckpointBudget::Reservation::publish(Slot slot, const Entry& entry) {
  if (!budget_ || pending_) return failure("invalid checkpoint publication reservation");
  ZERO_CHECK(budget_->publish(slot, entry, bytes_));
  cancel();
  return {};
}

Status CheckpointBudget::Reservation::materialize(std::vector<HostBytes> rows) {
  if (!budget_ || !pending_) return failure("invalid checkpoint copy reservation");
  ZERO_CHECK(budget_->materialize(*pending_, std::move(rows), bytes_));
  cancel();
  return {};
}

CheckpointBudget::Pin CheckpointBudget::pin(Entry entry) {
  return Pin(*this, std::move(entry));
}

CheckpointBudget::Pin::Pin(CheckpointBudget& budget, Entry entry)
    : budget_(&budget), entry_(std::move(entry)) {
  if (entry_) ++budget_->pins_[entry_.get()];
}

CheckpointBudget::Pin::Pin(Pin&& other) noexcept
    : budget_(std::exchange(other.budget_, nullptr)), entry_(std::move(other.entry_)) {}

CheckpointBudget::Pin::~Pin() {
  if (!budget_ || !entry_) return;
  auto pinned = budget_->pins_.find(entry_.get());
  if (--pinned->second == 0) budget_->pins_.erase(pinned);
  entry_.reset();
  budget_->reconcile();
}
}
