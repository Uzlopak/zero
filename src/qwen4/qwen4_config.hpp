#pragma once
#include "format/gguf.hpp"
#include "core/status.hpp"
#include <cstdint>
#include <vector>

namespace zero {
// The n-gram hash embedding (PLE, "engram") that feeds one trunk layer.
struct Qwen4Ple {
  uint32_t layer, ngram, heads_per_gram, conv_taps, eos, image, width;
  std::vector<uint64_t> multipliers;            // one per n-gram position
  std::vector<uint64_t> offsets, sizes;         // table row range of each head
  uint32_t heads() const { return uint32_t(offsets.size()); }
  uint64_t rows() const;                        // rows the head ranges address
};

// The trunk of a Qwen4 (qwen4exp) model. Trailing next-token-prediction blocks
// are not part of it.
struct Qwen4Config {
  uint32_t hidden, layers, heads, kv_heads, head_dim, rope_dims, context, vocab;
  uint32_t experts, experts_used, expert_width, shared_width;
  uint32_t conv_taps, state_size, key_heads, value_heads, inner;
  uint32_t hc_count, hc_rank;
  uint32_t indexer_heads, indexer_dim, indexer_top_k, pool;
  float epsilon, rope_base;
  std::vector<bool> recurrent;                  // gated delta-net layer, else attention
  Qwen4Ple ple;
  // Accepts a whole file or the first shard of a split one.
  [[nodiscard]] static Result<Qwen4Config> create(const GgufFile&);
};

// Every trunk tensor is present with its shape and a known format.
[[nodiscard]] Status qwen4_check_tensors(const GgufFile&, const Qwen4Config&);
}
