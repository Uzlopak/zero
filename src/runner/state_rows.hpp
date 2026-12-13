#pragma once
// What state.cpp keeps of a sequence, apart from the GPU: the bytes of each state buffer that are in use, and
// which prompts a held sequence may resume.
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string_view>

namespace zero {
// The bytes in use of the buffer `name`, `size` bytes, after `count` tokens. Keys, values and the DFlash 2 taps
// ring are [position][...] and the pooled indexer keys [block][...] (`blocks` of them, `pool` positions each),
// so the rows in use are a prefix; the recurrent buffers are whole. positions, blocks, pool: at least 1.
inline size_t qwen4_state_bytes(std::string_view name, size_t size, size_t count, size_t positions, size_t blocks,
                                size_t pool) {
  if (name.ends_with("keys") || name.ends_with("values") || name=="taps")
    return size/positions*std::min(count,positions);
  if (name.ends_with("index_pooled")) return size/blocks*std::min((count+pool-1)/pool,blocks);
  return size;
}
// A held sequence resumes a prompt that starts with it and goes on: one token must stay to process, since it
// gives the logits, which are not kept.
inline bool qwen4_state_resumes(std::span<const uint32_t> held, std::span<const uint32_t> input) {
  return !held.empty() && held.size()<input.size() && std::ranges::equal(held,input.first(held.size()));
}
// Of several held sequences, the longest the prompt resumes: its index, or held.size() for none.
inline size_t qwen4_state_longest(std::span<const std::span<const uint32_t>> held, std::span<const uint32_t> input) {
  size_t best=held.size();
  for (size_t i=0;i<held.size();++i)
    if (qwen4_state_resumes(held[i],input) && (best==held.size() || held[i].size()>held[best].size())) best=i;
  return best;
}
}
