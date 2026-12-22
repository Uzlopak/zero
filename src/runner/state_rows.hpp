#pragma once
// What state.cpp keeps of a sequence, apart from the GPU: how each state buffer splits into rows by position.
#include <algorithm>
#include <cstddef>
#include <string_view>

namespace zero {
// Keys and values are [position][...] and the pooled indexer keys [block][...] (`blocks` of them, `pool` positions
// each); the recurrent buffers and the DFlash 2 taps ring are kept whole (row 0). positions, blocks, pool: at least 1.
struct StateRows {
  size_t row=0;   // bytes; 0: the buffer is not split
  size_t per=1;   // positions a row covers
};
inline StateRows qwen4_state_rows(std::string_view name, size_t size, size_t positions, size_t blocks, size_t pool) {
  if (name.ends_with("keys") || name.ends_with("values")) return {size/positions,1};
  if (name.ends_with("index_pooled")) return {size/blocks,pool};
  return {};
}
// Positions the DFlash 2 taps ring holds. The drafter reads at most its window (2048, the widest it accepts) behind
// the position it drafts at, and a verify pass writes a few rows past that position, which must not reach the window.
// The ring wraps, so a checkpoint keeps it whole: a restore far back gets the window of that time again.
inline size_t qwen4_tap_rows(size_t positions) { return std::min<size_t>(positions,2048+64); }
// The bytes of a buffer of `size` that positions [from, to) use; a row counts as soon as one of its positions does.
struct StateRange { size_t offset=0, bytes=0; };
inline StateRange qwen4_state_range(StateRows rows, size_t from, size_t to, size_t size) {
  const size_t first=std::min(from/rows.per*rows.row,size);
  const size_t end=std::min((to+rows.per-1)/rows.per*rows.row,size);
  return {first,end>first?end-first:0};
}
}
