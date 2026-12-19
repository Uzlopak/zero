#pragma once
#include "core/status.hpp"
#include "runner/state_rows.hpp"

namespace zero {

struct KvCopyRange {
  size_t offset, bytes;
  size_t full_pages, leading_bytes, trailing_bytes;
};

// Copy the rows intersecting [from, to) at the same offset in both buffers.
// The page counts describe exact copy bytes relative to the buffer start.
[[nodiscard]] Result<KvCopyRange> kv_copy_range(StateRows rows, size_t from, size_t to,
                                                size_t source_size, size_t destination_size,
                                                size_t page_size);

}
