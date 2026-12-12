#pragma once
#include "format/gguf.hpp"
#include "core/status.hpp"
#include <cstdint>
#include <string>
#include <vector>

namespace zero {
// The dense Qwen3.5 hybrid: gated delta-net layers with full attention every
// few layers. Trailing next-token-prediction blocks are not part of the trunk.
struct Qwen35Config {
  uint32_t hidden, blocks, intermediate, heads, kv_heads, head_dim, rope_dims;
  uint32_t conv_taps, state_size, key_heads, value_heads, inner, vocab, context;
  float epsilon, rope_base;
  std::vector<bool> recurrent;  // one entry per trunk block
  bool draft_block=false;       // block `blocks` predicts the next token
  // Tied models carry no output matrix and project with the token embedding.
  std::string output_weight="token_embd.weight";
  [[nodiscard]] static Result<Qwen35Config> create(const GgufFile&);
};
}
