#include "runner/kv_write_transaction.hpp"

#include "core/test_support.hpp"

#include <algorithm>
#include <array>
#include <memory>

namespace {
using namespace zero;
using Bytes = std::array<uint8_t, 8>;
constexpr Bytes kPrefix{0, 1, 2, 3, 4, 5, 6, 7};
constexpr Bytes kPrivate{8, 9, 10, 11, 0xee, 0xee, 0xee, 0xee};
constexpr Bytes kRebuilt{4, 0xee, 0xee, 0xee, 0xee, 9, 10, 11};
constexpr KvWriteRequest kRequest{12, 8, 4, 5, 9, 4, 4, true};
constexpr std::array kRequests{kRequest, kRequest, kRequest};

enum class Step { none, reserve, allocate, copy, bind, publish, drain, count };

class Backend final : public KvWriteBackend {
 public:
  Backend() {
    for (size_t i = 0; i < slots.size(); ++i) {
      slots[i] = {std::make_shared<Bytes>(kPrefix), std::make_shared<Bytes>(kPrivate), 8};
      siblings[i] = slots[i].shared;
    }
  }

  [[nodiscard]] Status check_current() override {
    if (cancelled || epoch != expected_epoch) return failure("ownership changed or request cancelled");
    return {};
  }

  [[nodiscard]] Status reserve(const KvWritePlan& plan) override {
    ZERO_CHECK(check_current());
    test_require(reserved == 0 && plan.allocation_bytes <= free, "reserve the entire write set once");
    calls.fill(0);
    reserved = plan.allocation_bytes;
    free -= reserved;
    pinned = slots;
    return event(Step::reserve);
  }

  [[nodiscard]] Status allocate(size_t i, size_t bytes) override {
    test_require(reserved == 24 && bytes == 8 && i < staged.size(), "allocate within full reservation");
    staged[i].tail = std::make_shared<Bytes>();
    staged[i].tail->fill(0xee);
    return event(Step::allocate);
  }

  [[nodiscard]] Status copy(size_t i, const KvWriteCopy& copy) override {
    test_require(count(Step::allocate) == slots.size(), "allocate all replacements before copying");
    queued.push_back({i, copy});
    auto status = event(Step::copy);
    if (cancel_after_first_copy) cancelled = true;
    return status;
  }

  [[nodiscard]] Status drain() override {
    ZERO_CHECK(event(Step::drain));
    for (const auto& pending : queued) {
      const auto i = pending.buffer;
      test_require(i < staged.size(), "copy buffer index");
      const auto& copy = pending.span;
      const auto& source = copy.source == KvWriteSource::shared_prefix
          ? pinned[i].shared : pinned[i].tail;
      test_require(source && staged[i].tail && copy.source_offset <= source->size() &&
                       copy.bytes <= source->size() - copy.source_offset &&
                       copy.destination_offset <= staged[i].tail->size() &&
                       copy.bytes <= staged[i].tail->size() - copy.destination_offset,
                   "queued span fits the pinned source and staged destination");
      std::ranges::copy(std::span(*source).subspan(copy.source_offset, copy.bytes),
                        staged[i].tail->begin() + copy.destination_offset);
    }
    queued.clear();
    return {};
  }

  [[nodiscard]] Status stage_binding(size_t i, const KvBufferWritePlan& plan) override {
    test_require(i < staged.size() && queued.empty() && staged[i].tail &&
                     plan.retained_prefix_bytes == 4 && plan.private_capacity == 8,
                 "stage bindings after draining copies");
    staged[i].shared = pinned[i].shared;
    staged[i].prefix = plan.retained_prefix_bytes;
    auto status = event(Step::bind);
    if (stale_after_binding && count(Step::bind) == slots.size()) ++epoch;
    return status;
  }

  [[nodiscard]] Status publish() override {
    ZERO_CHECK(check_current());
    ZERO_CHECK(event(Step::publish));
    test_require(count(Step::bind) == slots.size() && queued.empty(), "publish after staging every binding");
    slots = std::move(staged);
    pinned = {};
    free += slots.size() * kRequest.private_capacity;
    reserved = 0;
    return {};
  }

  [[nodiscard]] Status rollback(bool drained) noexcept override {
    ++rollbacks;
    if (!drained) {
      quarantined = true;
      return {};
    }
    test_require(queued.empty(), "drain queued work before releasing its backing");
    staged = {};
    pinned = {};
    free += reserved;
    reserved = 0;
    quarantined = false;
    return {};
  }

  struct Binding {
    std::shared_ptr<Bytes> shared, tail;
    size_t prefix = 0;
  };
  struct Copy {
    size_t buffer;
    KvWriteCopy span;
  };

  size_t count(Step step) const { return calls[static_cast<size_t>(step)]; }

  size_t free = 24, reserved = 0, rollbacks = 0, epoch = 0, expected_epoch = 0;
  bool cancelled = false, cancel_after_first_copy = false, stale_after_binding = false, quarantined = false;
  Step fail = Step::none;
  size_t fail_at = 0;
  std::array<Binding, 3> slots{}, pinned{}, staged{};
  std::array<std::shared_ptr<Bytes>, 3> siblings{};
  std::vector<Copy> queued;

 private:
  [[nodiscard]] Status event(Step step) {
    auto& ordinal = calls[static_cast<size_t>(step)];
    if (ordinal++ == fail_at && fail == step) return failure("injected backend failure");
    return {};
  }
  std::array<size_t, static_cast<size_t>(Step::count)> calls{};
};

void check_unchanged(const Backend& backend) {
  test_require(backend.free == 24 && backend.reserved == 0 && backend.queued.empty(),
               "rollback restores free capacity");
  for (size_t i = 0; i < backend.slots.size(); ++i) {
    const auto& slot = backend.slots[i];
    test_require(slot.prefix == 8 && slot.shared == backend.siblings[i] &&
                     slot.shared.use_count() == 2 && slot.tail.use_count() == 1 &&
                     *slot.shared == kPrefix && *slot.tail == kPrivate &&
                     !backend.pinned[i].shared && !backend.staged[i].tail,
                 "rollback preserves bindings, source bytes and reference counts");
  }
}

void retry(Backend& backend) {
  backend.fail = Step::none;
  backend.cancelled = false;
  backend.cancel_after_first_copy = false;
  backend.stale_after_binding = false;
  backend.expected_epoch = backend.epoch;
  test_ok(prepare_kv_write_transaction(kRequests, backend.free, backend));
  test_require(backend.free == 12 && backend.reserved == 0 && backend.queued.empty(),
               "commit releases old capacity and owns the replacements");
  for (size_t i = 0; i < backend.slots.size(); ++i)
    test_require(backend.slots[i].prefix == 4 && *backend.slots[i].tail == kRebuilt &&
                     *backend.siblings[i] == kPrefix && backend.siblings[i].use_count() == 2,
                 "retry publishes correct private bytes and preserves sibling prefix");
}

void check_failures() {
  struct Failure { Step step; size_t ordinal; };
  constexpr Failure failures[] = {
      {Step::reserve, 0}, {Step::allocate, 0}, {Step::allocate, 1}, {Step::allocate, 2},
      {Step::copy, 0}, {Step::copy, 3}, {Step::copy, 5},
      {Step::bind, 0}, {Step::bind, 1}, {Step::bind, 2}, {Step::publish, 0},
  };
  for (auto [step, ordinal] : failures) {
    Backend backend;
    backend.fail = step;
    backend.fail_at = ordinal;
    test_require(!prepare_kv_write_transaction(kRequests, backend.free, backend) &&
                     backend.rollbacks == 1, "injected backend failure rolls back once");
    check_unchanged(backend);
    retry(backend);
  }
}

void check_stale_and_cancelled() {
  Backend stale;
  stale.epoch = 1;
  test_require(!prepare_kv_write_transaction(kRequests, stale.free, stale) &&
                   stale.count(Step::reserve) == 0 && stale.rollbacks == 0, "reject stale ownership before reservation");
  check_unchanged(stale);
  retry(stale);

  Backend late;
  late.stale_after_binding = true;
  test_require(!prepare_kv_write_transaction(kRequests, late.free, late) &&
                   late.rollbacks == 1, "reject stale staged bindings");
  check_unchanged(late);
  retry(late);

  Backend cancel;
  cancel.cancel_after_first_copy = true;
  test_require(!prepare_kv_write_transaction(kRequests, cancel.free, cancel) &&
                   cancel.count(Step::copy) == 1 && cancel.count(Step::drain) == 1 &&
                   cancel.count(Step::publish) == 0, "cancel stops copies and drains outstanding work");
  check_unchanged(cancel);
  retry(cancel);
}

void check_quarantine_and_headroom() {
  Backend backend;
  test_require(!prepare_kv_write_transaction(kRequests, 20, backend) &&
                   backend.count(Step::reserve) == 0, "one page short fails before backend staging");
  check_unchanged(backend);

  backend.fail = Step::drain;
  test_require(!prepare_kv_write_transaction(kRequests, backend.free, backend) &&
                   backend.quarantined && backend.reserved == 24 && backend.free == 0 &&
                   !backend.queued.empty() && backend.slots[0].prefix == 8 &&
                   backend.siblings[0].use_count() == 3 && *backend.siblings[0] == kPrefix,
               "failed drain retains pins and backing without publication");
  backend.fail = Step::none;
  test_ok(backend.drain());
  test_ok(backend.rollback(true));
  check_unchanged(backend);
  retry(backend);
}

void check_no_copy_paths() {
  Backend fitting;
  constexpr KvWriteRequest private_write{12, 8, 4, 11, 12, 4, 4, true};
  test_ok(prepare_kv_write_transaction(std::span(&private_write, 1), 0, fitting));
  test_require(fitting.count(Step::reserve) == 0 && fitting.count(Step::publish) == 0,
               "fitting private writes need no staging");
  check_unchanged(fitting);

  Backend replacement;
  constexpr KvWriteRequest overwrite{12, 8, 4, 4, 12, 4, 4, true};
  const std::array requests{overwrite, overwrite, overwrite};
  test_ok(prepare_kv_write_transaction(requests, replacement.free, replacement));
  test_require(replacement.count(Step::copy) == 0 && replacement.count(Step::drain) == 0 &&
                   replacement.count(Step::publish) == 1, "full overwrite stages a replacement without GPU copies");
}
}

int main() {
  check_failures();
  check_stale_and_cancelled();
  check_quarantine_and_headroom();
  check_no_copy_paths();
}
