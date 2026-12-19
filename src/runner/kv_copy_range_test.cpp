#include "runner/kv_copy_range.hpp"

#include "core/test_support.hpp"

#include <limits>

namespace {
using zero::StateRows;
using zero::kv_copy_range;
using zero::test_require;
using zero::test_value;

constexpr size_t kPage = 2 * 1024 * 1024;
constexpr size_t kCapacity = 16384 * 288;

void check_nvfp4_prefix() {
  const auto rows = zero::qwen4_state_rows("attention.keys", kCapacity, 16384, 4096, 4);
  test_require(rows.row == 288 && rows.per == 1, "derive the KV row stride from the state layout");
  const auto short_prefix = test_value(kv_copy_range(rows, 0, 4096, kCapacity, kCapacity, kPage));
  test_require(short_prefix.offset == 0 && short_prefix.bytes == 1179648 &&
                   short_prefix.full_pages == 0 && short_prefix.leading_bytes == 0 &&
                   short_prefix.trailing_bytes == 1179648,
               "4096 tokens occupy 1.125 MiB without a full page");

  const auto long_prefix = test_value(kv_copy_range(rows, 0, 16384, kCapacity, kCapacity, kPage));
  test_require(long_prefix.offset == 0 && long_prefix.bytes == 4718592 &&
                   long_prefix.full_pages == 2 && long_prefix.leading_bytes == 0 &&
                   long_prefix.trailing_bytes == 524288,
               "16384 tokens occupy two complete pages and a 0.5 MiB tail");
}

void check_split_row() {
  constexpr StateRows rows{288, 1};
  const auto before = test_value(kv_copy_range(rows, 0, 7281, kCapacity, kPage, kPage));
  test_require(before.offset == 0 && before.bytes == kPage - 224 && before.full_pages == 0 &&
                   before.leading_bytes == 0 && before.trailing_bytes == kPage - 224,
               "prefix ending before the split row does not include that row's first 224 bytes");

  const auto after = test_value(kv_copy_range(rows, 0, 7282, kCapacity, kCapacity, kPage));
  test_require(after.offset == 0 && after.bytes == kPage + 64 && after.full_pages == 1 &&
                   after.leading_bytes == 0 && after.trailing_bytes == 64,
               "prefix containing the split row includes exactly its 64 bytes on the second page");

  const auto split = test_value(kv_copy_range(rows, 7281, 7282, kCapacity, kCapacity, kPage));
  test_require(split.offset == kPage - 224 && split.bytes == 288 && split.full_pages == 0 &&
                   split.leading_bytes == 224 && split.trailing_bytes == 64,
               "a single row split across pages remains one exact copy range");
  test_require(!kv_copy_range(rows, 0, 7282, kCapacity, kPage, kPage) &&
                   !kv_copy_range(rows, 0, 7282, kPage, kCapacity, kPage),
               "both allocations must cover the complete split row");
}

void check_ranges() {
  const auto middle = test_value(kv_copy_range({4, 1}, 1, 9, 41, 36, 10));
  test_require(middle.offset == 4 && middle.bytes == 32 && middle.leading_bytes == 6 &&
                   middle.full_pages == 2 && middle.trailing_bytes == 6,
               "unaligned span covers a partial page on either side of two complete pages");
  const auto one_page = test_value(kv_copy_range({4, 1}, 1, 2, 8, 8, 10));
  test_require(one_page.offset == 4 && one_page.bytes == 4 && one_page.leading_bytes == 4 &&
                   one_page.full_pages == 0 && one_page.trailing_bytes == 0,
               "range wholly inside an unaligned page counts its partial bytes once");

  const auto pooled = test_value(kv_copy_range({12, 4}, 6, 13, 60, 48, 24));
  test_require(pooled.offset == 12 && pooled.bytes == 36 && pooled.leading_bytes == 12 &&
                   pooled.full_pages == 1 && pooled.trailing_bytes == 0,
               "pooled stride includes exactly the rows intersecting the token interval");
  const auto empty = test_value(kv_copy_range({12, 4}, 7, 7, 60, 48, 24));
  test_require(empty.offset == 12 && empty.bytes == 0 && empty.leading_bytes == 0 &&
                   empty.full_pages == 0 && empty.trailing_bytes == 0,
               "empty token interval never copies a pooled row");
  test_require(test_value(kv_copy_range({4, 1}, 0, 0, 0, 0, 2)).bytes == 0,
               "empty allocation can represent an empty prefix");
  test_require(!kv_copy_range({12, 4}, 17, 17, 60, 48, 24),
               "empty interval still has a bounded token offset");
}

void check_invalid_ranges() {
  test_require(!kv_copy_range({0, 1}, 0, 1, 16, 16, 2), "reject whole-state buffers");
  test_require(!kv_copy_range({4, 0}, 0, 1, 16, 16, 2), "reject zero positions per row");
  test_require(!kv_copy_range({4, 1}, 0, 1, 16, 16, 0), "reject zero page size");
  test_require(!kv_copy_range({4, 1}, 3, 2, 16, 16, 2), "reject inverted interval");
  test_require(!kv_copy_range({4, 1}, 0, 5, 16, 32, 2), "reject out-of-bounds source");
  test_require(!kv_copy_range({4, 1}, 0, 5, 32, 16, 2), "reject out-of-bounds destination");

  constexpr auto max = std::numeric_limits<size_t>::max();
  test_require(!kv_copy_range({max, 1}, 0, 2, max, max, max), "reject overflowing row byte range");
  const auto wide_pool = test_value(kv_copy_range({1, 2}, 0, max, max, max, max));
  test_require(wide_pool.bytes == max / 2 + 1, "ceiling division avoids overflowing token addition");
  const auto whole_page = test_value(kv_copy_range({max, 1}, 0, 1, max, max, max));
  test_require(whole_page.bytes == max && whole_page.full_pages == 1 &&
                   whole_page.leading_bytes == 0 && whole_page.trailing_bytes == 0,
               "largest representable exact page remains valid");
}
}

int main() {
  check_nvfp4_prefix();
  check_split_row();
  check_ranges();
  check_invalid_ranges();
}
