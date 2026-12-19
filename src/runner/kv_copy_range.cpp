#include "runner/kv_copy_range.hpp"

#include <algorithm>

namespace zero {

Result<KvCopyRange> kv_copy_range(StateRows rows, size_t from, size_t to,
                                  size_t source_size, size_t destination_size,
                                  size_t page_size) {
  if (!rows.row || !rows.per) return failure("invalid KV row stride");
  if (!page_size) return failure("invalid KV page size");
  if (from > to) return failure("inverted KV token range");

  const size_t first_row = from / rows.per;
  const size_t end_row = to / rows.per + (to % rows.per != 0);
  // Check in row units before multiplying, so a range cannot overflow or
  // consume the partial row at the end of either allocation.
  if (end_row > std::min(source_size, destination_size) / rows.row)
    return failure("KV token range exceeds the source or destination buffer");
  const size_t offset = first_row * rows.row;
  if (from == to) return KvCopyRange{offset, 0, 0, 0, 0};

  const size_t bytes = (end_row - first_row) * rows.row;
  const size_t within_page = offset % page_size;
  const size_t leading = within_page ? std::min(bytes, page_size - within_page) : 0;
  const size_t remaining = bytes - leading;
  return KvCopyRange{offset, bytes, remaining / page_size, leading, remaining % page_size};
}

}
