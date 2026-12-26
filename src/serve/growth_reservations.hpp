#pragma once
#include "runner/growth_guard.hpp"
#include <functional>
#include <cstddef>
#include <map>
#include <memory>
#include <mutex>

namespace zero::serve {

class GrowthReservations {
 public:
  using Owner = size_t;
  enum class Availability { admitted, temporarily_blocked, permanent_shortfall };

  using Headroom=std::function<Result<size_t>()>;
  // A live sample already excludes mapped pages. Only outstanding promises
  // are subtracted from it, even while several owners are growing.
  explicit GrowthReservations(Headroom headroom,std::function<void()> changed={})
      :limit_(SIZE_MAX),fixed_committed_(0),committed_(0),
       headroom_(std::move(headroom)),changed_(std::move(changed)) {}

  class Claim final : public GrowthGuard {
   public:
    Claim(const Claim&) = delete;
    Claim& operator=(const Claim&) = delete;
    Claim(Claim&& other) noexcept;
    Claim& operator=(Claim&&) = delete;
    ~Claim();

    [[nodiscard]] Status commit(size_t bytes);
    void cancel();
    [[nodiscard]] Status resize(size_t bytes) override;
    [[nodiscard]] Status consume(size_t bytes) override;
    size_t remaining() const override { return remaining_; }
    size_t protected_bytes() const override { return ledger_->usage().reserved; }

   private:
    friend class GrowthReservations;
    Claim(GrowthReservations& ledger, Owner owner, size_t remaining)
        : ledger_(&ledger), owner_(owner), remaining_(remaining) {}

    GrowthReservations* ledger_;
    Owner owner_;
    size_t remaining_;
  };

  struct Decision {
    Availability availability;
    size_t shortfall;
    std::optional<Claim> claim;
  };

  struct Usage {
    size_t committed, reserved, available;
  };

  [[nodiscard]] static Result<std::unique_ptr<GrowthReservations>> create(
      size_t capacity, size_t fixed_reserve, size_t fixed_committed = 0);

  // The caller supplies deduplicated incremental physical bytes, including any
  // overlap. Each claim has one caller and the ledger must outlive all claims.
  [[nodiscard]] Result<Decision> reserve(Owner owner, size_t bytes);
  [[nodiscard]] Status retire(Owner owner, size_t bytes);
  [[nodiscard]] Usage usage() const;

 private:
  GrowthReservations(size_t limit, size_t fixed_committed)
      : limit_(limit), fixed_committed_(fixed_committed), committed_(fixed_committed) {}

  const size_t limit_, fixed_committed_;
  size_t committed_, reserved_ = 0;
  std::map<Owner, size_t> committed_by_owner_;
  Headroom headroom_;
  std::function<void()> changed_;
  mutable std::mutex mutex_;
};
}
