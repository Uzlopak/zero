#pragma once
// Qwen4 hyper-connections on Level Zero for one token. Residuals are
// [streams][width]; `low` holds the rank low-rank values then the inject logits.
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

#include <string>
#include <utility>

namespace zero {
struct Qwen4ZeHcShape { uint32_t width, streams, rank; float epsilon; };
class Qwen4ZeHc {
 public:
  [[nodiscard]] static Result<Qwen4ZeHc> create(ZeContext&, const std::string& kernel_directory);
  struct Weights {
    const ZeBuffer &norm;                   // F32 [streams][width]
    const ZeBuffer &down_words, &down_scales;  // Q8_0 rows: as pack_q8_interleaved gives them, or Q5_K blocks
    const ZeBuffer &up;                     // Q6_K as qwen4_ze_pack gives it
    // Set for a Q8_0 up matrix (the head mixer): `up` then holds its words.
    const ZeBuffer* up_scales=nullptr;
    // Q5_K down and up matrices (the MTP block), packed by qwen4_ze_pack; down_scales is then unused. They
    // run as plain dense products between hc_norm, hc_low and hc_mix, and `normed` and `gate` are written.
    bool q5k=false;
  };
  // norms: the per-stream RMS scales hc_down_decode stores for the mix (at least `streams` floats). normed and
  // gate are written only by the head mixer (up_scales) and the MTP block (q5k).
  struct State { const ZeBuffer &normed, &low, &gate, &mixed, &norms; };
  // mixed = the block input. `inject` is false for the head mixer, whose down
  // matrix has no scatter rows. The residual has four streams.
  [[nodiscard]] Status mix(ZeBatch&, const Qwen4ZeHcShape&, const ZeBuffer& residual, const Weights&,
                           const State&, bool inject) const;
  // residual[s] += block * 2 sigmoid(inject[s]), with the inject logits of `low`.
  [[nodiscard]] Status combine(ZeBatch&, const Qwen4ZeHcShape&, const ZeBuffer& residual, const ZeBuffer& block,
                               const ZeBuffer& low) const;
 private:
  using Loaded=Qwen4ZeKernel;
  Qwen4ZeHc(Loaded n, Loaded d, Loaded q, Loaded u, Loaded m, Loaded c, Loaded q5, Loaded l)
      : norm_(std::move(n)), down_(std::move(d)), dense_(std::move(q)), up_(std::move(u)), mix_(std::move(m)),
        combine_(std::move(c)), q5k_(std::move(q5)), low_(std::move(l)) {}
  // down_: hc_down_decode, the stream norm folded in, with the scale and SiLU; up_: hc_up_q6k with the mix
  // folded in; dense_: dense_proj_q8, for a Q8_0 up matrix (then norm_ and mix_ run separately).
  // q5k_: dense_q5k; low_: hc_low, the down epilogue after it.
  Loaded norm_, down_, dense_, up_, mix_, combine_, q5k_, low_;
};
}
