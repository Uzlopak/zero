#pragma once
#include "non_moe_gpu.hpp"

#include <cstdint>
#include <span>

namespace zero {
// Dispatch recording of the DSpark drafter shaders, shared by the drafter, the
// kernel tests and the benchmark. A "split" buffer stores activations as FP16
// rows of high halves followed by low halves, x = high + low /
// INKLING_MTP_LOW_SCALE. Every function validates shapes against buffer sizes
// before it records anything.

// MODE values of mtp_ops.comp and mtp_markov.comp.
enum class MtpOp : uint32_t {
  mix = 0, input = 1, add_norm = 2, final_norm = 3, swiglu = 4, fold = 5, split = 6
};
enum class MtpMarkov : uint32_t { recur = 0, score = 1, pick = 2 };

// Host-written before each draft submission; mirrored by the shaders. The
// first two words match ModelStep, which the context update reads instead.
struct MtpParams {
  uint32_t past, count, f_row, anchor;
};

struct MtpHeads {
  uint32_t query, kv, dim;
};

// The draft's K/V cache of one layer: capacity positions of kv x dim FP32.
struct MtpCache {
  const Buffer& keys;
  const Buffer& values;
  uint32_t capacity;
};

// A run of BF16 matrix rows: row r begins at data + r * stride.
struct MtpRows {
  const uint16_t* data;
  uint64_t rows, stride;
};
// A BF16 value as the FP16 weight times INKLING_MTP_WEIGHT_SCALE. Values that
// leave the FP16 range after scaling are rejected.
[[nodiscard]] Result<uint16_t> mtp_scaled_half(uint16_t bf16);
// Stacks the parts into W[n][k] and stores it as [n / 8][k][8] scaled FP16.
[[nodiscard]] Result<Buffer> mtp_pack_weights(VkDeviceContext&, std::span<const MtpRows> parts,
                                             uint32_t k);

// mtp_dense.comp: Y = X W^T. X is split with rows rounded up to eight; Y is FP32.
[[nodiscard]] Status mtp_dense(KernelBatch&, const Buffer& x, const Buffer& weights, const Buffer& y,
                              uint32_t rows, uint32_t k, uint32_t n);

// mtp_ops.comp. Norm buffers hold `width` weights followed by the epsilon.
// RMSNorm of the alpha-weighted sum of four FP32 taps.
[[nodiscard]] Status mtp_mix(KernelBatch&, std::span<const Buffer* const> taps, const Buffer& alpha,
    const Buffer& norm, const Buffer& out_split, uint32_t rows, uint32_t width);
// residual = row 0 of embedding for row 0 and mask for the others; normed output.
[[nodiscard]] Status mtp_block_input(KernelBatch&, const Buffer& embedding, const Buffer& mask,
    const Buffer& norm, const Buffer& residual, const Buffer& out_split, uint32_t rows, uint32_t width);
// residual += addend; normed output.
[[nodiscard]] Status mtp_add_norm(KernelBatch&, const Buffer& addend, const Buffer& norm,
    const Buffer& residual, const Buffer& out_split, uint32_t rows, uint32_t width);
// residual += addend; hidden = norm(residual); head_input = hidden + bias; the
// concat rows are split [hidden, f_rows[params.f_row]] of twice the width.
struct MtpFinal {
  const Buffer &addend, &bias, &norm, &residual, &f_rows, &params, &concat, &hidden, &head_input;
};
[[nodiscard]] Status mtp_final_norm(KernelBatch&, const MtpFinal&, uint32_t rows, uint32_t width);
// silu(gate) * up of FP32 rows [gate | up], split output.
[[nodiscard]] Status mtp_swiglu(KernelBatch&, const Buffer& gate_up, const Buffer& out_split,
    uint32_t rows, uint32_t width);
[[nodiscard]] Status mtp_split(KernelBatch&, const Buffer& x, const Buffer& out_split,
    uint32_t rows, uint32_t width);
// folded[token][params.word0 + row] = FP16(scores[row][token]) for eight rows.
[[nodiscard]] Status mtp_fold(KernelBatch&, const Buffer& scores, const Buffer& folded,
    const Buffer& params, uint32_t vocab, uint32_t rank);

// mtp_qk.comp over rows below params.count at positions params.past + row.
// Block rows hold [Q | K | V] heads; context rows hold [K | V].
[[nodiscard]] Status mtp_block_qk(KernelBatch&, MtpHeads, const Buffer& qkv, const Buffer& q_norm,
    const Buffer& k_norm, const Buffer& rope, const Buffer& queries, MtpCache, const Buffer& params,
    uint32_t rows);
[[nodiscard]] Status mtp_context_qk(KernelBatch&, MtpHeads, const Buffer& kv, const Buffer& k_norm,
    const Buffer& rope, MtpCache, const Buffer& step, uint32_t rows);

// mtp_attention.comp for a block of `block` queries starting at params.past.
// window 0 reads every earlier position.
[[nodiscard]] Status mtp_attention(KernelBatch&, MtpHeads, const Buffer& queries, MtpCache,
    const Buffer& out, const Buffer& params, uint32_t block, uint32_t window);

// mtp_markov.comp: the three dispatches of draft step `step` (a block row >= 1).
struct MtpMarkovStep {
  const Buffer &context, &sparse, &bias, &embedding, &state_in, &state_out, &latent, &drafts,
      &base, &folded, &params, &partials;
};
struct MtpMarkovShape {
  uint32_t rank, vocab, visible;  // logits per row and the drafted vocabulary
};
[[nodiscard]] Status mtp_markov(KernelBatch&, const MtpMarkovStep&, MtpMarkovShape, uint32_t step);

bool run_mtp_dense_tests();
bool run_mtp_ops_tests();
bool run_mtp_qk_tests();
bool run_mtp_attention_tests();
bool run_mtp_markov_tests();
}
