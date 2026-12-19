#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <map>
#include <memory>
#include <mutex>

namespace zero::serve {

class GrowthReservations {
 public:
  using Owner = size_t;
  enum class Availability { admitted, temporarily_blocked, permanent_shortfall };

  class Claim {
   public:
    Claim(const Claim&) = delete;
    Claim& operator=(const Claim&) = delete;
    Claim(Claim&& other) noexcept;
    Claim& operator=(Claim&&) = delete;
    ~Claim();

    [[nodiscard]] Status commit(size_t bytes);
    void cancel();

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
  mutable std::mutex mutex_;
};
}
