#include "serve/growth_reservations.hpp"
#include "core/test_support.hpp"
#include <array>
#include <barrier>
#include <limits>
#include <thread>

namespace {
using namespace zero;
using namespace zero::serve;
using Ledger = GrowthReservations;
using enum Ledger::Availability;

Ledger::Claim claim(Ledger& ledger, Ledger::Owner owner, size_t bytes) {
  auto decision = test_value(ledger.reserve(owner, bytes));
  test_require(decision.availability == admitted && decision.claim && !decision.shortfall,
               "reservation must be granted");
  return std::move(*decision.claim);
}

void check_usage(const Ledger& ledger, size_t committed, size_t reserved, size_t available) {
  const auto usage = ledger.usage();
  test_require(usage.committed == committed && usage.reserved == reserved && usage.available == available,
               "growth ledger balances");
}

void limits() {
  test_require(!Ledger::create(100, 101), "reserve larger than capacity is invalid");
  test_require(!Ledger::create(100, 10, 91), "fixed commitment must fit after the reserve");
  auto ledger = test_value(Ledger::create(100, 10, 20));
  check_usage(*ledger, 20, 0, 70);
  {
    auto almost = claim(*ledger, 1, 69);
    auto last = claim(*ledger, 2, 1);
    check_usage(*ledger, 20, 70, 0);
    const auto blocked = test_value(ledger->reserve(3, 1));
    test_require(blocked.availability == temporarily_blocked && !blocked.claim && blocked.shortfall == 1,
                 "an owner that can fit alone is temporarily blocked");
  }
  check_usage(*ledger, 20, 0, 70);
  auto exact = claim(*ledger, 3, 70);
  exact.cancel();
  const auto too_large = test_value(ledger->reserve(3, 71));
  test_require(too_large.availability == permanent_shortfall && !too_large.claim && too_large.shortfall == 1,
               "one byte over the capacity available to an isolated owner cannot fit");
}

void active_decoders() {
  auto ledger = test_value(Ledger::create(1000, 100, 400));
  auto first = claim(*ledger, 1, 100);
  auto second = claim(*ledger, 2, 120);
  test_ok(first.commit(80));
  test_ok(second.commit(60));
  check_usage(*ledger, 540, 80, 280);
  const auto blocked = test_value(ledger->reserve(3, 281));
  test_require(blocked.availability == temporarily_blocked && blocked.shortfall == 1,
               "active decode claims protect their uncommitted growth");
  auto arrival = claim(*ledger, 3, 280);
  test_ok(arrival.commit(240));
  check_usage(*ledger, 780, 120, 0);
  arrival.cancel();
  first.cancel();
  second.cancel();
  check_usage(*ledger, 780, 0, 120);
  const auto same_owner = test_value(ledger->reserve(3, 261));
  test_require(same_owner.availability == permanent_shortfall && same_owner.shortfall == 1,
               "the requesting owner's existing bytes remain live when it runs alone");
  test_require(!ledger->retire(1, 81) && !ledger->retire(4, 1), "retire is checked per owner");
  check_usage(*ledger, 780, 0, 120);
  test_ok(ledger->retire(1, 80));
  test_ok(ledger->retire(2, 60));
  test_ok(ledger->retire(3, 240));
  check_usage(*ledger, 400, 0, 500);
}

void claim_lifetime() {
  auto ledger = test_value(Ledger::create(40, 10));
  {
    auto original = claim(*ledger, 55, 30);
    auto moved = std::move(original);
    test_require(!original.commit(1) && !moved.commit(31), "moved and oversized commits fail");
    original.cancel();
    check_usage(*ledger, 0, 30, 0);
    test_ok(moved.commit(10));
    test_ok(moved.commit(0));
    check_usage(*ledger, 10, 20, 0);
  }
  check_usage(*ledger, 10, 0, 20);
  auto retry = claim(*ledger, 55, 20);
  retry.cancel();
  retry.cancel();
  test_require(!retry.commit(0), "a cancelled claim cannot be committed");
  auto already_resident = claim(*ledger, 42, 0);
  test_ok(already_resident.commit(0));
  test_ok(ledger->retire(55, 10));
  check_usage(*ledger, 0, 0, 30);
}

void competing_claims() {
  auto ledger = test_value(Ledger::create(100, 0));
  std::array<std::optional<Ledger::Decision>, 2> outcomes;
  std::barrier<> start(3);
  auto compete = [&](size_t owner) {
    start.arrive_and_wait();
    outcomes[owner].emplace(test_value(ledger->reserve(owner, 60)));
  };
  std::jthread first(compete, 0);
  std::jthread second(compete, 1);
  start.arrive_and_wait();
  first.join();
  second.join();
  const size_t winner = outcomes[0]->availability == admitted ? 0u : 1u;
  const size_t loser = 1u - winner;
  test_require(outcomes[winner]->claim && outcomes[loser]->availability == temporarily_blocked &&
               !outcomes[loser]->claim && outcomes[loser]->shortfall == 20,
               "competing admissions cannot promise the same bytes");
  check_usage(*ledger, 0, 60, 40);
  outcomes[winner]->claim.reset();
  auto retry = claim(*ledger, loser, 60);
  retry.cancel();
  check_usage(*ledger, 0, 0, 100);
}

void maximum_capacity() {
  constexpr auto max = std::numeric_limits<size_t>::max();
  auto ledger = test_value(Ledger::create(max, 1, 1));
  auto reservation = claim(*ledger, 1, max - 2);
  test_ok(reservation.commit(max - 2));
  check_usage(*ledger, max - 1, 0, 0);
  const auto overflow = test_value(ledger->reserve(1, max));
  test_require(overflow.availability == permanent_shortfall && overflow.shortfall == max,
               "shortfall computation cannot wrap large byte counts");
  test_ok(ledger->retire(1, max - 2));
  check_usage(*ledger, 1, 0, max - 2);
}
}

int main() {
  limits();
  active_decoders();
  claim_lifetime();
  competing_claims();
  maximum_capacity();
}
