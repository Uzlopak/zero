#include "serve/growth_reservations.hpp"
#include <new>

namespace zero::serve {

Result<std::unique_ptr<GrowthReservations>> GrowthReservations::create(
    size_t capacity, size_t fixed_reserve, size_t fixed_committed) {
  if (fixed_reserve > capacity || fixed_committed > capacity - fixed_reserve)
    return failure("fixed memory commitments and reserve exceed growth capacity");
  auto ledger = std::unique_ptr<GrowthReservations>(
      new (std::nothrow) GrowthReservations(capacity - fixed_reserve, fixed_committed));
  if (!ledger) return failure("could not allocate growth reservation ledger", ErrorCode::internal);
  return ledger;
}

Result<GrowthReservations::Decision> GrowthReservations::reserve(Owner owner, size_t bytes) {
  const std::lock_guard lock(mutex_);
  if (headroom_ && bytes) {
    ZERO_ASSIGN(free,headroom_());
    if (bytes>free) return Decision{Availability::permanent_shortfall,bytes-free,{}};
    const auto unclaimed=free-std::min(free,reserved_);
    if (bytes>unclaimed) return Decision{Availability::temporarily_blocked,bytes-unclaimed,{}};
    reserved_+=bytes;
    return Decision{Availability::admitted,0,Claim(*this,owner,bytes)};
  }
  const auto current = committed_by_owner_.find(owner);
  const auto owner_bytes = current == committed_by_owner_.end() ? 0 : current->second;
  const auto alone = limit_ - fixed_committed_ - owner_bytes;
  if (bytes > alone) return Decision{Availability::permanent_shortfall, bytes - alone, {}};

  const auto available = limit_ - committed_ - reserved_;
  if (bytes > available) return Decision{Availability::temporarily_blocked, bytes - available, {}};
  reserved_ += bytes;
  return Decision{Availability::admitted, 0, Claim(*this, owner, bytes)};
}

GrowthReservations::Claim::Claim(Claim&& other) noexcept
    : GrowthGuard(other), ledger_(std::exchange(other.ledger_, nullptr)), owner_(other.owner_),
      remaining_(std::exchange(other.remaining_, 0)) {}

GrowthReservations::Claim::~Claim() { cancel(); }

Status GrowthReservations::Claim::resize(size_t bytes) {
  if (!ledger_ || !ledger_->headroom_) return failure("expected a live growth claim");
  if (bytes==remaining_) return {};
  const bool shrinking=bytes<remaining_;
  {
    const std::lock_guard lock(ledger_->mutex_);
    const auto others=ledger_->reserved_-remaining_;
    if (!shrinking) {
      ZERO_ASSIGN(free,ledger_->headroom_());
      const auto available=free-std::min(free,others);
      if (bytes>available)
        return failure("sequence growth short by "+std::to_string(bytes-available)+" bytes",ErrorCode::unsupported);
    }
    ledger_->reserved_=others+bytes;
    remaining_=bytes;
  }
  if (shrinking && ledger_->changed_) ledger_->changed_();
  return {};
}

Status GrowthReservations::Claim::consume(size_t bytes) {
  if (bytes>remaining_) return failure("mapping exceeds growth reservation",ErrorCode::internal);
  return resize(remaining_-bytes);
}

Status GrowthReservations::Claim::commit(size_t bytes) {
  if (ledger_ && ledger_->headroom_) return consume(bytes);
  if (!ledger_ || bytes > remaining_) return failure("commit exceeds the active growth claim");
  if (!bytes) return {};
  const std::lock_guard lock(ledger_->mutex_);
  ledger_->committed_by_owner_[owner_] += bytes;
  ledger_->committed_ += bytes;
  ledger_->reserved_ -= bytes;
  remaining_ -= bytes;
  return {};
}

void GrowthReservations::Claim::cancel() {
  if (!ledger_) return;
  const std::lock_guard lock(ledger_->mutex_);
  ledger_->reserved_ -= remaining_;
  remaining_ = 0;
  ledger_ = nullptr;
}

Status GrowthReservations::retire(Owner owner, size_t bytes) {
  if (!bytes) return {};
  const std::lock_guard lock(mutex_);
  const auto current = committed_by_owner_.find(owner);
  if (current == committed_by_owner_.end() || bytes > current->second)
    return failure("retirement exceeds the owner's committed growth");
  committed_ -= bytes;
  current->second -= bytes;
  if (!current->second) committed_by_owner_.erase(current);
  return {};
}

GrowthReservations::Usage GrowthReservations::usage() const {
  const std::lock_guard lock(mutex_);
  return {committed_, reserved_, limit_ - committed_ - reserved_};
}
}
