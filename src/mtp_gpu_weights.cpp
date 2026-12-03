#include "mtp_gpu.hpp"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr uint32_t kFoldRows = 8;

Result<Buffer> norm_weights(VkDeviceContext& ctx, const std::vector<float>& weight, float epsilon) {
  auto values = weight;
  values.push_back(epsilon);
  return kernel_upload<float>(ctx, values);
}

// F = head * hidden_out, computed by the target's Q8_0 head on the columns of
// hidden_out, eight at a time.
Status fold(VkDeviceContext& ctx, const ModelConfig& config, ModelMatrix head,
            const std::vector<float>& hidden_out, uint32_t rank, const Buffer& folded) {
  const uint32_t h = head.k;
  ZERO_ASSIGN(batch, KernelBatch::create(ctx, 4));
  ZERO_ASSIGN(step, kernel_upload<uint32_t>(ctx, std::array<uint32_t, 8>{0, kFoldRows}));
  // The first rank column of the current eight, read by the transpose.
  ZERO_ASSIGN(params, kernel_upload<uint32_t>(ctx, std::array<uint32_t, 4>{}));
  ZERO_ASSIGN(columns, kernel_buffer(ctx, size_t(kFoldRows) * h * sizeof(float)));
  ZERO_ASSIGN(gpu, ModelGpu::create(ctx, batch, config, step, kFoldRows, true));
  ZERO_ASSIGN(scores, gpu.dense("mtp fold head", columns, head, kFoldRows, true));
  ZERO_CHECK(mtp_fold(batch, *scores, folded, params, head.n, rank));
  ZERO_CHECK(batch.prepare());
  for (uint32_t first = 0; first < rank; first += kFoldRows) {
    for (uint32_t row = 0; row < kFoldRows; ++row)
      for (uint32_t k = 0; k < h; ++k)
        columns.data<float>()[size_t(row) * h + k] = hidden_out[size_t(k) * rank + first + row];
    params.data<uint32_t>()[0] = first;
    ZERO_CHECK(batch.run());
  }
  return {};
}
}

Result<std::unique_ptr<MtpGpuWeights>> MtpGpuWeights::create(VkDeviceContext& ctx, const MtpModel& model,
    const ModelConfig& config, ModelMatrix head, uint32_t rope_positions) {
  const auto& c = model.config();
  const uint32_t h = c.hidden, d = c.head_dim, r = c.rank, i = c.intermediate;
  const uint64_t q = uint64_t(c.q_heads) * d, kv = uint64_t(c.kv_heads) * d;
  if (!ctx.xmx_bfloat16_supported())
    return failure("the DSpark speculator needs BF16 cooperative matrices", ErrorCode::unsupported);
  if (head.type != GgufType::Q8_0 || head.k != h || head.n != c.vocab || config.hidden != h ||
      !rope_positions || h % 32 || r % 8 || d != 128)
    return failure("DSpark speculator does not match the target model", ErrorCode::unsupported);
  auto out = std::make_unique<MtpGpuWeights>();
  const auto norm = [&](Buffer& target, const std::string& name, uint32_t size) -> Status {
    ZERO_ASSIGN(values, model.floats(name, {size}));
    ZERO_ASSIGN(buffer, norm_weights(ctx, values, c.epsilon));
    target = std::move(buffer);
    return {};
  };
  const auto matrix = [&](Buffer& target, std::initializer_list<std::pair<std::string, uint64_t>> names,
                          uint32_t k) -> Status {
    std::vector<MtpRows> parts;
    for (const auto& [name, rows] : names) {
      ZERO_ASSIGN(data, model.bf16(name, {rows, k}));
      parts.push_back({std::span(data, rows*k), rows, k});
    }
    ZERO_ASSIGN(buffer, mtp_pack_weights(ctx, parts, k));
    target = std::move(buffer);
    return {};
  };
  out->layers.resize(c.layers);
  for (uint32_t l = 0; l < c.layers; ++l) {
    auto& w = out->layers[l];
    const auto p = "layers." + std::to_string(l) + ".", a = p + "self_attn.", m = p + "mlp.";
    ZERO_CHECK(matrix(w.qkv, {{a + "q_proj.weight", q}, {a + "k_proj.weight", kv}, {a + "v_proj.weight", kv}}, h));
    ZERO_CHECK(matrix(w.context, {{a + "k_proj_ctx.weight", kv}, {a + "v_proj_ctx.weight", kv}}, h));
    ZERO_CHECK(matrix(w.output, {{a + "o_proj.weight", h}}, uint32_t(q)));
    ZERO_CHECK(matrix(w.gate_up, {{m + "gate_proj.weight", i}, {m + "up_proj.weight", i}}, h));
    ZERO_CHECK(matrix(w.down, {{m + "down_proj.weight", h}}, i));
    ZERO_CHECK(norm(w.dflare_norm, p + "dflare_norm.weight", h));
    ZERO_CHECK(norm(w.input_norm, p + "input_layernorm.weight", h));
    ZERO_CHECK(norm(w.post_norm, p + "post_attention_layernorm.weight", h));
    ZERO_CHECK(norm(w.q_norm, a + "q_norm.weight", d));
    ZERO_CHECK(norm(w.k_norm, a + "k_norm.weight", d));
    ZERO_CHECK(norm(w.k_norm_context, a + "k_norm_ctx.weight", d));
  }
  ZERO_CHECK(norm(out->final_norm, "norm.weight", h));
  ZERO_CHECK(norm(out->markov_norm, "markov_head.dflare_norm.weight", h));
  ZERO_ASSIGN(fuse, model.floats("fuse_weight", {c.layers + 1ull, kMtpTaps}));
  for (uint32_t row = 0; row <= c.layers; ++row) {
    std::array<float, kMtpTaps> alpha{};
    const std::span source{fuse.data() + row * kMtpTaps, size_t(kMtpTaps)};
    const float peak = *std::ranges::max_element(source);
    float total = 0;
    for (uint32_t t = 0; t < kMtpTaps; ++t) total += alpha[t] = std::exp(source[t] - peak);
    for (float& value : alpha) value /= total;
    ZERO_ASSIGN(buffer, kernel_upload<float>(ctx, alpha));
    out->alpha.push_back(std::move(buffer));
  }
  ZERO_ASSIGN(mask_values, model.floats("mask_embed", {h}));
  ZERO_ASSIGN(mask, kernel_upload<float>(ctx, mask_values)); out->mask = std::move(mask);
  // rnn_proj columns: [state, previous embedding, hidden, f_rnn].
  const uint64_t columns = 2ull * r + 2ull * h;
  ZERO_ASSIGN(rnn, model.bf16("markov_head.rnn_proj.weight", {3ull * r, columns}));
  const std::array context_part{MtpRows{std::span(rnn, 3ull*r*columns).subspan(2ull*r), 3ull*r, columns}};
  ZERO_ASSIGN(context, mtp_pack_weights(ctx, context_part, 2 * h));
  out->recurrent_context = std::move(context);
  ZERO_ASSIGN(sparse, kernel_buffer(ctx, size_t(3) * r * 2 * r * sizeof(float)));
  for (size_t row = 0; row < 3ull * r; ++row)
    for (size_t column = 0; column < 2ull * r; ++column)
      sparse.data<float>()[row * 2 * r + column] = bf16_to_float(rnn[row * columns + column]);
  out->recurrent_sparse = std::move(sparse);
  ZERO_ASSIGN(bias_values, model.floats("markov_head.rnn_proj.bias", {3ull * r}));
  ZERO_ASSIGN(bias, kernel_upload<float>(ctx, bias_values)); out->recurrent_bias = std::move(bias);
  ZERO_ASSIGN(w1, model.bf16("markov_head.markov_w1.weight", {c.vocab, r}));
  ZERO_ASSIGN(embedding, kernel_buffer(ctx, size_t(c.vocab) * r * sizeof(uint16_t)));
  std::copy_n(w1, size_t(c.vocab) * r, embedding.data<uint16_t>());
  out->embedding = std::move(embedding);
  ZERO_ASSIGN(head_bias_values, model.floats("markov_head.hidden_out.bias", {h}));
  ZERO_ASSIGN(head_bias, kernel_upload<float>(ctx, head_bias_values)); out->head_bias = std::move(head_bias);
  ZERO_ASSIGN(rope, kernel_buffer(ctx, size_t(rope_positions) * d * sizeof(float)));
  std::vector<double> frequency(d / 2);
  for (uint32_t j = 0; j < d / 2; ++j) frequency[j] = std::pow(c.rope_theta, -2.0 * j / d);
  for (uint32_t position = 0; position < rope_positions; ++position) {
    std::array<float, 128> row{};
    for (uint32_t j = 0; j < d / 2; ++j) {
      row[j] = float(std::cos(position * frequency[j]));
      row[d / 2 + j] = float(std::sin(position * frequency[j]));
    }
    std::memcpy(rope.data<float>() + size_t(position) * d, row.data(), sizeof(row));
  }
  out->rope = std::move(rope);
  ZERO_ASSIGN(folded, kernel_buffer(ctx, size_t(c.vocab) * r * sizeof(uint16_t)));
  out->folded = std::move(folded);
  ZERO_ASSIGN(hidden_out, model.floats("markov_head.hidden_out.weight", {h, r}));
  ZERO_CHECK(fold(ctx, config, head, hidden_out, r, out->folded));
  return out;
}
}
