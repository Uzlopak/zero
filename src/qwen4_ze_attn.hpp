#pragma once
// Qwen4 attention layer on Level Zero for one token with an FP32 KV cache.
// Head width 256 and 8 query heads per KV head; norm, rotary and merge are the
// Qwen3.5 kernels.
#include "qwen4_ze_kernel.hpp"
#include "ze_batch.hpp"

namespace zero {
struct Qwen4ZeAttnShape { uint32_t hidden, heads, kv_heads, rope_dims; };
// Runs of 64-key chunks the keys are split into.
inline constexpr uint32_t qwen4_attn_segments=32;
class Qwen4ZeAttn {
 public:
  [[nodiscard]] static Result<Qwen4ZeAttn> create(ZeContext&, const std::string& kernel_directory);
  // Q8_0, or with q5k Q5_K packed by qwen4_ze_pack (the MTP block; scales unused).
  struct Matrix { const ZeBuffer &words, &scales; bool q5k=false; };
  struct Weights { Matrix q, k, v, out; const ZeBuffer &q_norm, &k_norm; };
  struct Cache { const ZeBuffer &keys, &values; };    // [positions][kv heads][256]
  // qg: 512 heads; k, v: 256 kv_heads; q, out: 256 heads;
  // partials: heads * qwen4_attn_segments * 258.
  struct Scratch { const ZeBuffer &qg, &k, &v, &q, &partials, &out; };
  // `step` is {position, 1, epsilon, rope_base}. y receives `hidden` values.
  [[nodiscard]] Status record(ZeBatch&, const Qwen4ZeAttnShape&, const ZeBuffer& x, const ZeBuffer& y,
                              const Weights&, const Cache&, const Scratch&, const ZeBuffer& step) const;
 private:
  Qwen4ZeAttn(Qwen4ZeKernel d, Qwen4ZeKernel p, Qwen4ZeKernel a, Qwen4ZeKernel m, Qwen4ZeKernel q5)
      : dense_(std::move(d)), prep_(std::move(p)), attend_(std::move(a)), merge_(std::move(m)), q5k_(std::move(q5)) {}
  Qwen4ZeKernel dense_, prep_, attend_, merge_, q5k_;
};
}
