#include "mtp_kernels.hpp"
#include "specialization_ids.hpp"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>
#include <vector>

namespace zero {
namespace {
constexpr uint32_t kBlock = 8;

bool holds(const Buffer& buffer, uint64_t values, uint64_t width = sizeof(float)) {
  return values && values <= UINT64_MAX / width && buffer.size() >= values * width;
}

// Normalizing modes of mtp_ops.comp: one workgroup per row.
PipelineSpec norm_spec(uint32_t width, MtpOp op) {
  return {1, width, 1, kBlock, uint32_t(op)};
}
bool norm_shapes(const Buffer& norm, uint32_t rows, uint32_t width) {
  return rows && width && holds(norm, uint64_t(width) + 1);
}

uint32_t groups(uint32_t n, uint32_t size) { return (n + size - 1) / size; }
}

Result<uint16_t> mtp_scaled_half(uint16_t bf16) {
  const float value = std::bit_cast<float>(uint32_t(bf16) << 16) * INKLING_MTP_WEIGHT_SCALE;
  if (!(std::abs(value) <= 65504.0f))
    return failure("draft weight outside the scaled FP16 range", ErrorCode::validation);
  return std::bit_cast<uint16_t>(static_cast<std::float16_t>(value));
}

Result<Buffer> mtp_pack_weights(VkDeviceContext& ctx, std::span<const MtpRows> parts, uint32_t k) {
  uint64_t n = 0;
  for (const auto& part : parts) n += part.rows;
  if (!n || n % 8 || !k || k % 16) return failure("draft weights need rows in eights and K in sixteens");
  ZERO_ASSIGN(packed, kernel_buffer(ctx, n * k * sizeof(uint16_t)));
  auto* out = packed.data<uint16_t>();
  uint64_t row = 0;
  std::vector<uint16_t> tile(size_t(k) * 8);
  for (const auto& part : parts) {
    for (uint64_t r = 0; r < part.rows; ++r, ++row) {
      const uint16_t* source = part.data + r * part.stride;
      for (uint32_t i = 0; i < k; ++i) {
        ZERO_ASSIGN(scaled, mtp_scaled_half(source[i]));
        tile[size_t(i) * 8 + row % 8] = scaled;
      }
      // One sequential copy per tile suits write-combined device memory.
      if (row % 8 == 7) std::memcpy(out + (row - 7) * k, tile.data(), tile.size() * sizeof(uint16_t));
    }
  }
  return packed;
}

Status mtp_dense(KernelBatch& batch, const Buffer& x, const Buffer& weights, const Buffer& y,
                 uint32_t rows, uint32_t k, uint32_t n) {
  const uint64_t tiled = (uint64_t(rows) + 7) / 8 * 8;
  if (!rows || !k || k % 16 || !n || n % 8 || !holds(x, tiled * k * 2, 2) ||
      !holds(weights, uint64_t(n) * k, 2) || !holds(y, tiled * n))
    return failure("invalid draft dense shape");
  return batch.add("mtp dense", "mtp_dense", {1, k, n, 1, 0}, {groups(n, 64), uint32_t(tiled / 8), 1},
                   {{0, x}, {1, weights}, {2, y, true}}, weights.size());
}

Status mtp_mix(KernelBatch& batch, std::span<const Buffer* const> taps, const Buffer& alpha,
    const Buffer& norm, const Buffer& out, uint32_t rows, uint32_t width) {
  if (taps.size() != 4 || !norm_shapes(norm, rows, width) || !holds(alpha, 4) ||
      !holds(out, uint64_t(rows) * width * 2, 2) || std::ranges::any_of(taps, [&](const Buffer* tap) {
        return !tap || !holds(*tap, uint64_t(rows) * width);
      }))
    return failure("invalid draft context mix");
  return batch.add("mtp context mix", "mtp_ops", norm_spec(width, MtpOp::mix), {rows, 1, 1},
      {{0, *taps[0]}, {1, *taps[1]}, {2, *taps[2]}, {3, *taps[3]}, {4, alpha}, {5, norm}, {7, out, true}});
}

Status mtp_block_input(KernelBatch& batch, const Buffer& embedding, const Buffer& mask,
    const Buffer& norm, const Buffer& residual, const Buffer& out, uint32_t rows, uint32_t width) {
  if (!norm_shapes(norm, rows, width) || !holds(embedding, width) || !holds(mask, width) ||
      !holds(residual, uint64_t(rows) * width) || !holds(out, uint64_t(rows) * width * 2, 2))
    return failure("invalid draft block input");
  return batch.add("mtp block input", "mtp_ops", norm_spec(width, MtpOp::input), {rows, 1, 1},
      {{0, embedding}, {1, mask}, {5, norm}, {6, residual, true}, {7, out, true}});
}

Status mtp_add_norm(KernelBatch& batch, const Buffer& addend, const Buffer& norm,
    const Buffer& residual, const Buffer& out, uint32_t rows, uint32_t width) {
  if (!norm_shapes(norm, rows, width) || !holds(addend, uint64_t(rows) * width) ||
      !holds(residual, uint64_t(rows) * width) || !holds(out, uint64_t(rows) * width * 2, 2))
    return failure("invalid draft residual norm");
  return batch.add("mtp residual norm", "mtp_ops", norm_spec(width, MtpOp::add_norm), {rows, 1, 1},
      {{0, addend}, {5, norm}, {6, residual, true}, {7, out, true}});
}

Status mtp_final_norm(KernelBatch& batch, const MtpFinal& b, uint32_t rows, uint32_t width) {
  const uint64_t values = uint64_t(rows) * width;
  if (!norm_shapes(b.norm, rows, width) || !holds(b.addend, values) || !holds(b.bias, width) ||
      !holds(b.residual, values) || !holds(b.f_rows, uint64_t(width) * 2, 2) ||
      !holds(b.params, 4, 4) || !holds(b.concat, values * 4, 2) || !holds(b.hidden, values) ||
      !holds(b.head_input, values))
    return failure("invalid draft output norm");
  return batch.add("mtp final norm", "mtp_ops", norm_spec(width, MtpOp::final_norm), {rows, 1, 1},
      {{0, b.addend}, {1, b.bias}, {5, b.norm}, {6, b.residual, true}, {7, b.concat, true},
       {8, b.hidden, true}, {9, b.head_input, true}, {10, b.params}, {11, b.f_rows}});
}

Status mtp_swiglu(KernelBatch& batch, const Buffer& gate_up, const Buffer& out, uint32_t rows,
                  uint32_t width) {
  const uint64_t values = uint64_t(rows) * width;
  if (!values || !holds(gate_up, values * 2) || !holds(out, values * 2, 2))
    return failure("invalid draft SwiGLU");
  return batch.add("mtp swiglu", "mtp_ops", {1, 1, width, kBlock, uint32_t(MtpOp::swiglu)},
      {groups(width, 128), rows, 1}, {{0, gate_up}, {7, out, true}});
}

Status mtp_split(KernelBatch& batch, const Buffer& x, const Buffer& out, uint32_t rows, uint32_t width) {
  const uint64_t values = uint64_t(rows) * width;
  if (!values || !holds(x, values) || !holds(out, values * 2, 2)) return failure("invalid draft split");
  return batch.add("mtp split", "mtp_ops", {1, 1, width, kBlock, uint32_t(MtpOp::split)},
      {groups(width, 128), rows, 1}, {{0, x}, {7, out, true}});
}

Status mtp_fold(KernelBatch& batch, const Buffer& scores, const Buffer& folded, const Buffer& params,
                uint32_t vocab, uint32_t rank) {
  if (!vocab || !rank || rank % 8 || !holds(scores, uint64_t(vocab) * 8) ||
      !holds(folded, uint64_t(vocab) * rank, 2) || !holds(params, 4, 4))
    return failure("invalid draft head fold");
  return batch.add("mtp fold", "mtp_ops", {1, rank, vocab, 1, uint32_t(MtpOp::fold)},
      {groups(vocab, 128), 1, 1}, {{0, scores}, {7, folded, true}, {10, params}});
}

namespace {
bool cache_shapes(MtpHeads heads, MtpCache cache) {
  const uint64_t values = uint64_t(cache.capacity) * heads.kv * heads.dim;
  return heads.query && heads.kv && heads.query % heads.kv == 0 && heads.dim == 128 &&
         holds(cache.keys, values) && holds(cache.values, values);
}
}

Status mtp_block_qk(KernelBatch& batch, MtpHeads heads, const Buffer& qkv, const Buffer& q_norm,
    const Buffer& k_norm, const Buffer& rope, const Buffer& queries, MtpCache cache,
    const Buffer& params, uint32_t rows) {
  const uint32_t all = heads.query + 2 * heads.kv;
  if (!cache_shapes(heads, cache) || !rows || !holds(qkv, uint64_t(rows) * all * heads.dim) ||
      !holds(q_norm, heads.dim + 1) || !holds(k_norm, heads.dim + 1) || !holds(rope, heads.dim) ||
      !holds(queries, uint64_t(rows) * heads.query * heads.dim) || !holds(params, 2, 4))
    return failure("invalid draft block Q/K/V");
  return batch.add("mtp block qk", "mtp_qk", {1, heads.query, heads.kv, cache.capacity, 0},
      {all, rows, 1}, {{0, qkv}, {1, q_norm}, {2, k_norm}, {3, rope}, {4, queries, true},
      {5, cache.keys, true}, {6, cache.values, true}, {10, params}});
}

Status mtp_context_qk(KernelBatch& batch, MtpHeads heads, const Buffer& kv, const Buffer& k_norm,
    const Buffer& rope, MtpCache cache, const Buffer& step, uint32_t rows) {
  if (!cache_shapes(heads, cache) || !rows || !holds(kv, uint64_t(rows) * 2 * heads.kv * heads.dim) ||
      !holds(k_norm, heads.dim + 1) || !holds(rope, heads.dim) || !holds(step, 2, 4))
    return failure("invalid draft context K/V");
  return batch.add("mtp context kv", "mtp_qk", {1, heads.query, heads.kv, cache.capacity, 1},
      {2 * heads.kv, rows, 1}, {{0, kv}, {1, k_norm}, {2, k_norm}, {3, rope},
      {5, cache.keys, true}, {6, cache.values, true}, {10, step}});
}

Status mtp_attention(KernelBatch& batch, MtpHeads heads, const Buffer& queries, MtpCache cache,
    const Buffer& out, const Buffer& params, uint32_t block, uint32_t window) {
  // A window plus its block must fit the ring without overlapping itself.
  const uint64_t values = uint64_t(block) * heads.query * heads.dim;
  if (!cache_shapes(heads, cache) || block != kBlock || heads.query / heads.kv != 3 ||
      cache.capacity < block || (window && uint64_t(window) + block > cache.capacity) ||
      !holds(queries, values) || !holds(out, values) || !holds(params, 1, 4))
    return failure("invalid draft attention");
  return batch.add("mtp attention", "mtp_attention",
      {block, heads.query / heads.kv, heads.kv, cache.capacity, window}, {heads.kv, 1, 1},
      {{0, queries}, {1, cache.keys}, {2, cache.values}, {3, out, true}, {10, params}});
}

Status mtp_markov(KernelBatch& batch, const MtpMarkovStep& b, MtpMarkovShape shape, uint32_t step) {
  const uint64_t rank = shape.rank, vocab = shape.vocab;
  if (!step || step >= kBlock || !rank || rank % 4 || !shape.visible || shape.visible > vocab ||
      !holds(b.context, (step + 1) * 3 * rank) || !holds(b.sparse, 3 * rank * 2 * rank) ||
      !holds(b.bias, 3 * rank) || !holds(b.embedding, vocab * rank, 2) || !holds(b.state_in, rank) ||
      !holds(b.state_out, rank) || !holds(b.latent, rank) || !holds(b.drafts, step, 4) ||
      !holds(b.base, (step + 1) * vocab) || !holds(b.folded, vocab * rank, 2) ||
      !holds(b.params, 4, 4) || !holds(b.partials, uint64_t(groups(shape.visible, 1024)) * 2, 4))
    return failure("invalid draft Markov step");
  const auto spec = [&](MtpMarkov mode) {
    return PipelineSpec{step, shape.rank, shape.vocab, shape.visible, uint32_t(mode)};
  };
  ZERO_CHECK(batch.add("mtp markov state", "mtp_markov", spec(MtpMarkov::recur),
      {groups(shape.rank, 128), 1, 1}, {{0, b.context}, {1, b.sparse}, {2, b.bias}, {3, b.embedding},
      {4, b.state_in}, {5, b.state_out, true}, {6, b.latent, true}, {7, b.drafts}, {10, b.params}}));
  ZERO_CHECK(batch.add("mtp markov score", "mtp_markov", spec(MtpMarkov::score),
      {groups(shape.visible, 1024), 1, 1}, {{6, b.latent}, {8, b.base}, {9, b.folded},
      {11, b.partials, true}}, b.folded.size()));
  return batch.add("mtp markov pick", "mtp_markov", spec(MtpMarkov::pick), {1, 1, 1},
      {{7, b.drafts, true}, {11, b.partials}});
}
}
