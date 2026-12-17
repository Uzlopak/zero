#pragma once
// Qwen4 gated delta-net layer on Level Zero for one token. Each head has 128 channels.
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

#include <string>
#include <utility>

namespace zero {
struct Qwen4ZeGdnShape { uint32_t hidden, key_heads, value_heads; };
class Qwen4ZeGdn {
 public:
  [[nodiscard]] static Result<Qwen4ZeGdn> create(ZeContext&, const std::string& kernel_directory);
  struct Weights {
    const ZeBuffer &qkv_gate;                      // Q5_K as qwen4_ze_pack gives it
    const ZeBuffer &beta_alpha_words, &beta_alpha_scales;  // Q8_0, beta rows first
    const ZeBuffer &out_words, &out_scales;        // Q8_0
    const ZeBuffer &conv, &dt, &a, &norm;          // F32
  };
  // history [channels][3] and memory [value heads][128][128] carry the sequence.
  struct State { const ZeBuffer &history, &memory; };
  // projected: channels + inner; beta_alpha: 2 value heads (padded to 16);
  // mixed: channels; out and gated: inner.
  struct Scratch { const ZeBuffer &projected, &beta_alpha, &mixed, &out, &gated; };
  // `step` is {position, 1, epsilon, rope_base}. y receives `hidden` values.
  [[nodiscard]] Status record(ZeBatch&, const Qwen4ZeGdnShape&, const ZeBuffer& x, const ZeBuffer& y,
                              const Weights&, const State&, const Scratch&, const ZeBuffer& step) const;
 private:
  Qwen4ZeGdn(Qwen4ZeKernel q5, Qwen4ZeKernel q8, Qwen4ZeKernel inputs, Qwen4ZeKernel c, Qwen4ZeKernel g,
             Qwen4ZeKernel paired, Qwen4ZeKernel o)
      : q5_(std::move(q5)), q8_(std::move(q8)), inputs_(std::move(inputs)), conv_(std::move(c)),
        gdn_(std::move(g)), paired_(std::move(paired)), out_(std::move(o)) {}
  Qwen4ZeKernel q5_, q8_, inputs_, conv_, gdn_, paired_, out_;
};
}
