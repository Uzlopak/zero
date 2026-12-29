#pragma once
// Qwen4 hyper-connections on Level Zero for one token. Residuals are
// [streams][width]; `low` holds the rank low-rank values then the inject logits.
#include "layers/matrix.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

#include <string>
#include <utility>
#include <vector>

namespace zero {
struct Qwen4ZeHcShape { uint32_t width, streams, rank; float epsilon; };
// The groups of hc_down_decode (eight rank rows a group) and hc_down_verify (sixteen) for `rows` rows, 256 rank rows and the
// gate rows after them (none or four): the rank groups, then a group for each gate row, which spreads the gate rows' reads
// over the Xe cores.
constexpr uint32_t qwen4_ze_hc_down_groups(uint32_t rows, uint32_t rank_rows_per_group) {
  return 256 / rank_rows_per_group + (rows - 256);
}
class Qwen4ZeHc {
 public:
  [[nodiscard]] static Result<Qwen4ZeHc> create(ZeContext&, const std::string& kernel_directory);
  struct Weights {
    const ZeBuffer &norm;  // F32 [streams][width]
    // down: rank rows, and one per stream when injecting, of streams * width; up: streams * width rows of rank.
    // The trunk takes Q8_0 down (256 rank rows of four streams of 2048) and Q6_K up; the head mixer Q8_0 for
    // both; the MTP block Q5_K for both, which run as plain dense products between hc_norm, hc_low and hc_mix.
    Qwen4ZeMatrix down, up;
  };
  // norms: the per-stream RMS scales hc_down_decode stores for the mix (at least `streams` floats). normed and
  // gate are written only by the head mixer and the MTP block.
  struct State { const ZeBuffer &normed, &low, &gate, &mixed, &norms; };
  // Everything mix() refuses, without recording anything.
  [[nodiscard]] Status check(const Qwen4ZeHcShape&, const ZeBuffer& residual, const Weights&, const State&,
                             bool inject) const;
  // mixed = the block input. `inject` is false for the head mixer, whose down
  // matrix has no scatter rows. The residual has four streams.
  [[nodiscard]] Status mix(ZeBatch&, const Qwen4ZeHcShape&, const ZeBuffer& residual, const Weights&,
                           const State&, bool inject) const;
  // residual[s] += block * 2 sigmoid(inject[s]), with the inject logits of `low`.
  [[nodiscard]] Status combine(ZeBatch&, const Qwen4ZeHcShape&, const ZeBuffer& residual, const ZeBuffer& block,
                               const ZeBuffer& low) const;
 private:
  // down: hc_down_decode, the stream norm folded in, with the scale and SiLU; up: hc_up_q6k with the mix
  // folded in; q8: dense_proj_q8, for a Q8_0 up matrix (then norm and join run separately).
  // q5k: dense_q5k; low: hc_low, the down epilogue after it.
  enum Kernel : uint8_t { norm, down, q8, up, join, add_block, q5k, low, count };
  explicit Qwen4ZeHc(std::vector<Qwen4ZeKernel> kernels) : k_(std::move(kernels)) {}
  const ZeKernel& kernel(Kernel k) const { return k_[k].kernel; }
  std::vector<Qwen4ZeKernel> k_;  // by Kernel
};
}
