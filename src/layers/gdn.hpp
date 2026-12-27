#pragma once
// Qwen4 gated delta-net layer on Level Zero for one token. Each head has 128 channels.
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

#include <string>
#include <utility>
#include <vector>

namespace zero {
struct Qwen4ZeGdnShape { uint32_t hidden, key_heads, value_heads; };
class Qwen4ZeGdn {
 public:
  [[nodiscard]] static Result<Qwen4ZeGdn> create(ZeContext&, const std::string& kernel_directory);
  struct Weights {
    const ZeBuffer &qkv_gate;                      // Q5_K as qwen4_ze_interleave_q5k gives it
    const ZeBuffer &beta_alpha_words, &beta_alpha_scales;  // Q8_0, beta rows first
    const ZeBuffer &out_words, &out_scales;        // Q8_0
    const ZeBuffer &conv, &dt, &a, &norm;          // F32
  };
  // history [channels][3] and memory [value heads][128][128] carry the sequence.
  struct State { const ZeBuffer &history, &memory; };
  // projected: channels + inner; beta_alpha: 2 value heads (padded to 16);
  // mixed: channels; out and gated: inner.
  struct Scratch { const ZeBuffer &projected, &beta_alpha, &mixed, &out, &gated; };
  // gdn_decode's log ([half][8][head][272 floats]) and its {owed, half, store} (speculation/gdn_pending.hpp).
  struct Lazy { ZeArg log, pending; };
  // The head counts gdn_decode takes: four rows a subgroup over 32 value and 16 key heads.
  static constexpr bool lazy_heads(uint32_t key_heads, uint32_t value_heads) { return key_heads==16 && value_heads==32; }
  // With low, y is the four-stream residual updated in place using low[256..259].
  // Otherwise y receives the projected hidden values. step is {position, 1, epsilon, rope_base}.
  // With `lazy` and lazy_heads, gdn_decode writes the state only when told to; without, gdn writes it every token.
  [[nodiscard]] Status record(ZeBatch&, const Qwen4ZeGdnShape&, const ZeBuffer& x, const ZeBuffer& y,
                              const Weights&, const State&, const Scratch&, const ZeBuffer& step,
                              const ZeBuffer* low=nullptr, const Lazy* lazy=nullptr) const;
 private:
  enum Kernel : uint8_t { q5k_verify, q8, q5k_inputs, conv, update, paired, out, project, count };
  explicit Qwen4ZeGdn(std::vector<Qwen4ZeKernel> kernels) : k_(std::move(kernels)) {}
  const ZeKernel& kernel(Kernel k) const { return k_[k].kernel; }
  std::vector<Qwen4ZeKernel> k_;  // by Kernel
};
}
