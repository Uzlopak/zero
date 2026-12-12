#pragma once
#include "dflash2/dflash2_model.hpp"

#include <span>
#include <vector>

namespace zero {
// Standalone FP32 DFlash 2 drafter on the CPU, after the checkpoint's graph (llama.cpp's dflash2 and granit's
// drafter). It shares no code with the GPU drafter and exists for tests and for checking the GPU against.
class Dflash2Reference {
 public:
  [[nodiscard]] static Result<Dflash2Reference> create(Dflash2Weights weights);
  const Dflash2Config& config() const { return w_.config; }
  // Context: `rows` consecutive target positions from `start`, each with every tap side by side
  // (rows x targets x hidden, taps in the checkpoint's order). `start` may not leave a gap after the last
  // position held; ingesting a position again replaces it.
  [[nodiscard]] Status ingest(std::span<const float> taps, uint32_t rows, uint32_t start);
  // One draft block: `embeddings` are the target's embeddings of the block's tokens (the anchor, then the mask
  // token), rows x hidden, at positions pos .. pos+rows-1, rows <= config().block. A prefix of the full block
  // yields the same first rows when attention inside the block is causal. Returns the normed hidden rows.
  [[nodiscard]] Result<std::vector<float>> forward(std::span<const float> embeddings, uint32_t rows,
                                                  uint32_t pos) const;
  // The selector's gate for each normed row: rows x rank.
  [[nodiscard]] Result<std::vector<float>> gates(std::span<const float> normed, uint32_t rows) const;
  uint32_t positions() const { return held_; }

 private:
  explicit Dflash2Reference(Dflash2Weights weights) : w_(std::move(weights)) {}
  Dflash2Weights w_;
  uint32_t held_ = 0;
  // Per layer: held positions x kv_heads x head_dim, K already normed and rotated.
  std::vector<std::vector<float>> keys_, values_;
};
}
