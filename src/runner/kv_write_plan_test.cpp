#include "runner/kv_write_plan.hpp"

#include "core/test_support.hpp"

#include <algorithm>
#include <array>
#include <limits>

namespace {
using zero::KvBufferWritePlan;
using zero::KvWriteRequest;
using zero::KvWriteSource;
using zero::plan_kv_writes;
using zero::test_require;
using zero::test_value;

KvBufferWritePlan plan(KvWriteRequest request, size_t available) {
  return test_value(plan_kv_writes(std::span(&request, 1), available)).buffers.front();
}

bool copy_is(const zero::KvWriteCopy& copy, KvWriteSource source,
             size_t from, size_t to, size_t bytes) {
  return copy.source == source && copy.source_offset == from &&
      copy.destination_offset == to && copy.bytes == bytes;
}

void check_private_tail() {
  const auto append = plan({96, 64, 64, 96, 128, 16, 64, true}, 0);
  test_require(append.retained_prefix_bytes == 64 && append.private_capacity == 64 &&
                   append.allocation_bytes == 0 && append.copies.empty(), "append fits existing private tail");

  const auto rewrite = plan({96, 64, 64, 72, 88, 16, 64, false}, 0);
  test_require(rewrite.retained_prefix_bytes == 64 && rewrite.private_capacity == 64 &&
                   rewrite.allocation_bytes == 0 && rewrite.copies.empty(), "private rewrite keeps its backing");

  const auto no_op = plan({96, 64, 64, 32, 32, 16, 64, true}, 0);
  test_require(no_op.retained_prefix_bytes == 64 && no_op.private_capacity == 64 &&
                   no_op.allocation_bytes == 0 && no_op.copies.empty(), "empty write leaves shared backing alone");

  const auto grow = plan({96, 64, 64, 96, 144, 16, 64, true}, 128);
  test_require(grow.retained_prefix_bytes == 64 && grow.private_capacity == 128 &&
                   grow.allocation_bytes == 128 && grow.copies.size() == 1 &&
                   copy_is(grow.copies[0], KvWriteSource::prior_private, 0, 0, 32),
               "private growth charges the whole replacement and copies only valid bytes");
  const KvWriteRequest mapped{96,64,64,96,144,16,64,true,96};
  const auto extension=plan(mapped,32);
  test_require(extension.private_capacity==96 && extension.allocation_bytes==32 && extension.copies.empty(),
               "grow at the same address and cap the last mapping at the reservation");
  test_require(!plan_kv_writes(std::span(&mapped,1),31),"charge the entire mapping before extending");
  const auto detach=plan({96,64,64,48,80,16,64,true,128},64);
  test_require(detach.allocation_bytes==64 && detach.copies.size()==1,
               "changing the split still requires replacement storage");
}

void check_split_page() {
  constexpr size_t page = 2 * 1024 * 1024;
  constexpr size_t row = 288;
  constexpr size_t split_row = 7281 * row;
  static_assert(split_row == page - 224);
  constexpr size_t old_prefix = split_row + row;
  constexpr size_t valid = old_prefix + 2 * row;
  const auto partial = plan({valid, old_prefix, page, page - 20, page + 20, row, page, true}, page);
  test_require(partial.retained_prefix_bytes == split_row && partial.private_capacity == page &&
                   partial.allocation_bytes == page && partial.copies.size() == 3,
               "a write through a split page makes the entire affected row private");
  test_require(copy_is(partial.copies[0], KvWriteSource::shared_prefix, split_row, 0, 204) &&
                   copy_is(partial.copies[1], KvWriteSource::shared_prefix, page + 20, 244, 44) &&
                   copy_is(partial.copies[2], KvWriteSource::prior_private, 0, 288, 576),
               "complete overwrite skips just the proven bytes inside that row");

  const auto uncertain = plan({valid, old_prefix, page, page - 20, page + 20, row, page, false}, page);
  test_require(uncertain.copies.size() == 2 &&
                   copy_is(uncertain.copies[0], KvWriteSource::shared_prefix, split_row, 0, row) &&
                   copy_is(uncertain.copies[1], KvWriteSource::prior_private, 0, row, 2 * row),
               "possible writes preserve the whole affected row and coalesce the private rows");

  const auto exact = plan({96, 64, 64, 16, 96, 16, 64, true}, 128);
  test_require(exact.retained_prefix_bytes == 16 && exact.private_capacity == 128 &&
                   exact.copies.empty(), "rewrite of the entire new tail needs no copies");

  const auto aligned = plan({128, 64, 64, 63, 65, 16, 64, true}, 128);
  test_require(aligned.retained_prefix_bytes == 48 && aligned.copies.size() == 2 &&
                   copy_is(aligned.copies[0], KvWriteSource::shared_prefix, 48, 0, 15) &&
                   copy_is(aligned.copies[1], KvWriteSource::prior_private, 1, 17, 63),
               "write straddling old prefix and private tail preserves both uncovered sides");
}

void check_write_set() {
  constexpr std::array requests{
      KvWriteRequest{96, 64, 64, 48, 80, 16, 64, true},
      KvWriteRequest{192, 128, 64, 96, 160, 32, 64, true},
      KvWriteRequest{80, 64, 64, 64, 80, 16, 64, false}};
  test_require(!plan_kv_writes(requests, 128), "one page short fails the entire write set");
  const auto retry = test_value(plan_kv_writes(requests, 192));
  test_require(retry.allocation_bytes == 192 && retry.buffers.size() == 3,
               "retry the unchanged input after whole-set reservation failure");
  const auto& a = retry.buffers[0];
  const auto& b = retry.buffers[1];
  const auto& c = retry.buffers[2];
  test_require(a.retained_prefix_bytes == 48 && a.private_capacity == 64 &&
                   a.allocation_bytes == 64 && a.copies.size() == 1 &&
                   copy_is(a.copies[0], KvWriteSource::prior_private, 16, 32, 16),
               "first buffer keeps one uncovered row");
  test_require(b.retained_prefix_bytes == 96 && b.private_capacity == 128 &&
                   b.allocation_bytes == 128 && b.copies.size() == 1 &&
                   copy_is(b.copies[0], KvWriteSource::prior_private, 32, 64, 32),
               "second buffer uses an independent row width and capacity");
  test_require(c.retained_prefix_bytes == 64 && c.private_capacity == 64 &&
                   c.allocation_bytes == 0 && c.copies.empty(),
               "an unaffected backing carries no additional reservation");

  auto invalid = requests;
  invalid[2].row_bytes = 0;
  test_require(!plan_kv_writes(invalid, 192), "invalid last request prevents earlier plans from escaping");
  invalid[2] = requests[2];
  test_require(test_value(plan_kv_writes(invalid, 192)).allocation_bytes == 192,
               "retry after correcting the final request uses the same whole-set budget");
}

void check_rebuilt_tail() {
  const auto rewrite = plan({12, 8, 8, 5, 9, 4, 4, true}, 8);
  constexpr std::array<uint8_t, 8> shared{0, 1, 2, 3, 4, 5, 6, 7};
  constexpr std::array<uint8_t, 8> prior{8, 9, 10, 11, 12, 13, 14, 15};
  std::array<uint8_t, 8> tail{};
  tail.fill(0xee);
  for (const auto& copy : rewrite.copies) {
    const auto& source = copy.source == KvWriteSource::shared_prefix ? shared : prior;
    test_require(copy.source_offset <= source.size() && copy.bytes <= source.size() - copy.source_offset &&
                     copy.destination_offset <= tail.size() && copy.bytes <= tail.size() - copy.destination_offset,
                 "copy spans fit their buffers");
    std::ranges::copy(std::span(source).subspan(copy.source_offset, copy.bytes),
                      tail.begin() + copy.destination_offset);
  }
  test_require(tail == std::array<uint8_t, 8>{4, 0xee, 0xee, 0xee, 0xee, 9, 10, 11},
               "only proven overwritten bytes remain uninitialized");
  std::ranges::fill(std::span(tail).subspan(1, 4), 0xff);
  test_require(tail == std::array<uint8_t, 8>{4, 0xff, 0xff, 0xff, 0xff, 9, 10, 11},
               "rebuilt private tail holds the original unaffected bytes and the new write");
}

void check_invalid_ranges() {
  const auto fails = [](KvWriteRequest request) {
    return !plan_kv_writes(std::span(&request, 1), std::numeric_limits<size_t>::max());
  };
  test_require(fails({96, 64, 32, 32, 16, 16, 64, false}), "reject inverted write");
  test_require(fails({96, 64, 32, 97, 100, 16, 64, false}), "reject a gap beyond the valid extent");
  test_require(fails({96, 128, 32, 32, 64, 16, 64, false}), "reject shared extent beyond valid bytes");
  test_require(fails({96, 63, 33, 32, 64, 16, 64, false}), "reject unaligned shared extent");
  test_require(fails({97, 64, 40, 32, 64, 16, 64, false}), "reject unaligned valid extent");
  test_require(fails({96, 64, 31, 32, 64, 16, 64, false}), "reject insufficient current private backing");
  test_require(fails({96, 64, 32, 32, 64, 16, 0, false}), "reject zero page size");
  test_require(fails({96,64,64,96,144,16,64,true,70}),"reject writes past reserved bytes");
  test_require(fails({96,64,64,96,112,16,64,true,32}),"reject backing larger than reservation");

  constexpr auto max = std::numeric_limits<size_t>::max();
  test_require(fails({0, 0, 0, 0, max, 1, 2, true}), "reject page rounding overflow");
  const auto largest = plan({0, 0, 0, 0, max, 1, 1, true}, max);
  test_require(largest.allocation_bytes == max && largest.copies.empty(), "largest exact size succeeds");
  constexpr std::array overflowing{
      KvWriteRequest{0, 0, 0, 0, max, 1, 1, true},
      KvWriteRequest{0, 0, 0, 0, 1, 1, 1, true}};
  test_require(!plan_kv_writes(overflowing, max), "reject overflow across several reservations");

  const auto empty = test_value(plan_kv_writes({}, 0));
  test_require(empty.allocation_bytes == 0 && empty.buffers.empty(), "empty write set succeeds");
}
}

int main() {
  check_private_tail();
  check_split_page();
  check_write_set();
  check_rebuilt_tail();
  check_invalid_ranges();
}
