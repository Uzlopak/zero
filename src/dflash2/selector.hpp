#pragma once
#include "core/status.hpp"

#include <cstdint>
#include <span>
#include <vector>

namespace zero {
struct Dflash2Candidate { uint32_t id; float score; };

// The k best entries of one row of logits, best first; equal scores keep the lower token id first.
[[nodiscard]] Result<std::vector<Dflash2Candidate>> dflash2_top_k(std::span<const float> logits, uint32_t k);

// The selector's two codebooks: BF16 rows of `rank` values per token, indexed by the token id.
struct Dflash2Codebooks {
  std::span<const uint16_t> predecessor, successor;
  uint32_t rank = 0;
};

struct Dflash2Path {
  std::vector<uint32_t> ids;
  std::vector<float> confidence;   // the pick's softmax share among its row's candidates, at temperature 1
};

// With `draws` (one per row, in [0,1)) a row samples instead: the first candidate, in candidate order, whose cumulative
// softmax share (temperature 1, over the same scores) passes the draw; a negative draw keeps that row greedy.
// The greedy walk over the block's rows 1 .. rows. `candidates` holds rows x k entries, `gates` rows x rank
// values (the hidden projection of the row's normed hidden state). Each row picks the candidate b maximising
//   score(b) + sum_r predecessor[prev][r] * gate[r] * successor[b][r]
// where prev is the token picked before it (the anchor for the first row). Ties go to the earlier candidate.
[[nodiscard]] Result<Dflash2Path> dflash2_path(std::span<const Dflash2Candidate> candidates, uint32_t rows,
                                              uint32_t k, std::span<const float> gates,
                                              const Dflash2Codebooks& books, uint32_t anchor,
                                              std::span<const float> draws = {});

// The same walk in granit's parallel form, which the GPU kernel follows: every row's pick for each state it can be
// reached in (after candidate k' of the row before; the anchor for the first row) is computed independently, a
// chase through the picks follows the walk from the anchor, and the walked states' picks give the outputs. Each
// pick is the serial walk's pick of the same scores, so the result is the same bits.
[[nodiscard]] Result<Dflash2Path> dflash2_path_chase(std::span<const Dflash2Candidate> candidates, uint32_t rows,
                                                    uint32_t k, std::span<const float> gates,
                                                    const Dflash2Codebooks& books, uint32_t anchor,
                                                    std::span<const float> draws = {});
}
