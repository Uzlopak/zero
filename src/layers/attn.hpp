#pragma once
// Qwen4 attention layer on Level Zero for one token with an FP32 or NVFP4 KV cache.
// Heads are 256 wide, with 8 query heads per KV head.
// Sparse attention (QSA, qsa.hpp) chooses the positions.
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
struct Qwen4ZeAttnShape { uint32_t hidden, heads, kv_heads, rope_dims; };
// Runs of 64-key chunks the keys are split into.
inline constexpr uint32_t qwen4_attn_segments=32;
// Tokens a prefill attention dispatch takes at most: its partial sums are the largest per-token buffer.
inline constexpr uint32_t qwen4_attn_slice=256;
// Group query heads once enough tokens are available to keep the smaller grid busy.
inline constexpr uint32_t qwen4_split_query_tile(uint32_t tokens) { return tokens>=8?8:1; }
// The QSA indexer's geometry: four heads of 128, blocks of four positions.
inline constexpr uint32_t qwen4_qsa_heads=4, qwen4_qsa_width=128, qwen4_qsa_block=4;
// Dwords of a token's QSA cell row (qsa_select): the count, then up to `blocks` blocks and the tail.
inline constexpr uint32_t qwen4_qsa_row(uint32_t blocks) { return 1+(blocks+1)*qwen4_qsa_block-1; }
// Groups of qsa_score for `stride` blocks: about eight blocks per subgroup of 8.
inline constexpr uint32_t qwen4_qsa_groups(uint32_t stride) { return stride<128?1:std::min(64u,stride/128); }
// Whether the token at `position` selects: more complete blocks are visible than `blocks` are kept (qwen4_qsa_selects).
inline constexpr bool qwen4_qsa_selects_at(uint32_t position, uint32_t blocks) {
  return (uint64_t(position)+1)/qwen4_qsa_block>blocks;
}
// attn_full_prefill_nvfp4 (dense prompt attention and its merge in one kernel) keeps one 64-key chunk a run, so it takes prompts up to
// this many visible keys, and whole groups of eight tokens. Below 32 tokens attn_g8 with attn_merge is faster.
inline constexpr uint32_t qwen4_attn_full_keys=qwen4_attn_segments*64;
inline constexpr bool qwen4_attn_full_width(uint32_t tokens) { return tokens>=32 && tokens%8==0; }
inline constexpr bool qwen4_attn_full_at(uint32_t last, uint32_t blocks) {
  return last<qwen4_attn_full_keys && !qwen4_qsa_selects_at(last,blocks);
}
// attn_qsa_prefill_nvfp4 (sparse prompt attention and its merge in one kernel) takes lists of up to this many blocks and the tail.
// One token alone is faster in attn_qsa, whose groups share its keys.
inline constexpr uint32_t qwen4_attn_qsa_blocks=512;
inline constexpr bool qwen4_attn_qsa_width(uint32_t tokens) { return tokens>=8; }
// Short pieces take it before their tokens select, over lists of every position: with a token a group they keep the GPU busy, where
// attn_full_prefill_nvfp4 has a group for eight. The bounds are measured (studio/attn_qsa_prefill_nvfp4/early.cpp).
inline constexpr bool qwen4_attn_qsa_early(uint32_t tokens, uint32_t last) {
  return qwen4_attn_qsa_width(tokens) && (tokens<=16 || (tokens<=48 && last+1>=13*tokens));
}
// Opens the attention path of a run whose last token is at `last`: attn_g8 (dense) until that token selects, then
// the QSA path (sparse), which covers the run's tokens before it too. Between submissions.
[[nodiscard]] inline Status qwen4_qsa_open(const ZeGate& dense, const ZeGate& sparse, uint32_t last, uint32_t blocks) {
  const bool selects=qwen4_qsa_selects_at(last,blocks);
  ZERO_CHECK((selects?sparse:dense).open());
  return (selects?dense:sparse).close();
}
// The KV cache's head rows ([position][kv head], width 256): FP32, 1 KB each, or NVFP4 (kv_nvfp4.hpp), 144 bytes,
// the cache vLLM calls "QAT NVFP4" for this model. attn_prep, attn_g8 and attn_qsa write and read it; their NVFP4
// forms take the same arguments, so a caller loads qwen4_kv_kernel(name) under the plain name.
inline constexpr size_t qwen4_kv_row_bytes(bool nvfp4) { return nvfp4?144:1024; }
// The indexer goes with it: qsa_keys and qsa_score keep the pooled keys as unscaled E4M3 bytes, vLLM's fp8 indexer
// cache (qsa_keys_e4m3, qsa_score_e4m3), and round the queries to E4M3. Bytes per dimension of a pooled key.
inline constexpr size_t qwen4_qsa_pooled_bytes(bool nvfp4) { return nvfp4?1:4; }
inline std::string qwen4_kv_kernel(std::string_view name, bool nvfp4) {
  if (nvfp4 && (name=="qsa_keys" || name=="qsa_score")) return std::string(name)+"_e4m3";
  const bool cache=name=="attn_prep" || name=="attn_g8" || name=="attn_qsa";
  return std::string(name)+(nvfp4 && cache?"_nvfp4":"");
}
// Slots of a sparse gate: a layer's gated QSA dispatches are under 8 per token.
inline constexpr uint32_t qwen4_qsa_gate_slots=128;
class Qwen4ZeAttn {
 public:
  [[nodiscard]] static Result<Qwen4ZeAttn> create(ZeContext&, const std::string& kernel_directory, bool nvfp4=false);
  // Q8_0, or with q5k Q5_K packed by qwen4_ze_pack (the MTP block; scales unused).
  struct Matrix { const ZeBuffer &words, &scales; bool q5k=false; };
  struct Weights { Matrix q, k, v, out; const ZeBuffer &q_norm, &k_norm; };
  struct Cache { const ZeBuffer &keys, &values; };    // [positions][kv heads][256]
  // qg: 512 heads; k, v: 256 kv_heads; q, out: 256 heads;
  // partials: heads * qwen4_attn_segments * 258.
  struct Scratch { const ZeBuffer &qg, &k, &v, &q, &partials, &out; };
  // The indexer: BF16 projections q_proj [512][hidden] and k_proj [128][hidden], its norms; its caches, raw keys
  // [positions][128] and pooled keys [positions / 4][128]; scratch: query 512, key 128, scores `stride` (the
  // most blocks), cells qwen4_qsa_row(blocks) dwords. `blocks` are kept. With gates, `dense` covers attn_g8 and
  // `sparse` the indexer query, scores, selection and attn_qsa, and the host opens one per run: sparse once the
  // token selects. Without (in the MTP block, whose drafts a GPU gate already covers) the sparse path always
  // runs; until the token selects its cells are every position, and attn_qsa then equals attn_g8.
  struct Qsa {
    const ZeBuffer &q_proj, &k_proj, &q_norm, &k_norm, &keys, &pooled, &q, &k, &scores, &cells;
    uint32_t blocks, stride;
    ZeGate *dense=nullptr, *sparse=nullptr;
  };
  // `step` is {position, 1, epsilon, rope_base}. y receives `hidden` values.
  [[nodiscard]] Status record(ZeBatch&, const Qwen4ZeAttnShape&, const ZeBuffer& x, const ZeBuffer& y,
                              const Weights&, const Cache&, const Scratch&, const Qsa&, const ZeBuffer& step) const;
  static constexpr uint32_t cache_tile=8;
  // Only keys, values and raw/pooled indexer keys: MTP prompt tokens have no downstream recurrence.
  [[nodiscard]] Status record_cache(ZeBatch&,const Qwen4ZeAttnShape&,const ZeBuffer& x,
      const Weights&,const Cache&,const Scratch&,const Qsa&,const ZeBuffer& step,uint32_t tokens=1) const;
 private:
  enum Kernel : uint8_t { dense, prep, attend, merge, q5k, bf16, keys, score, select, sparse, q5k_m,bf16_m,count };
  explicit Qwen4ZeAttn(std::vector<Qwen4ZeKernel> kernels) : k_(std::move(kernels)) {}
  const ZeKernel& kernel(Kernel k) const { return k_[k].kernel; }
  std::vector<Qwen4ZeKernel> k_;  // by Kernel
};
}
