#include "mtp_reference.hpp"

#include <algorithm>
#include <array>
#include <cmath>

namespace zero {
namespace {
float dot(const float* a, const float* b, size_t n) {
  std::array<float, 16> sums{};
  size_t i = 0;
  for (; i + sums.size() <= n; i += sums.size())
    for (size_t j = 0; j < sums.size(); ++j) sums[j] += a[i + j] * b[i + j];
  float sum = 0.0f;
  for (const float part : sums) sum += part;
  for (; i < n; ++i) sum += a[i] * b[i];
  return sum;
}

// y = W x for row-major W with y.size() rows.
void multiply(const std::vector<float>& w, std::span<const float> x, std::span<float> y) {
  for (size_t row = 0; row < y.size(); ++row) y[row] = dot(w.data() + row * x.size(), x.data(), x.size());
}

void rms_norm(std::span<const float> x, const std::vector<float>& weight, float epsilon,
              std::span<float> out) {
  double squares = 0;
  for (const float v : x) squares += double(v) * v;
  const float inverse = float(1.0 / std::sqrt(squares / double(x.size()) + epsilon));
  for (size_t i = 0; i < x.size(); ++i) out[i] = x[i] * inverse * weight[i];
}

std::vector<float> normed(std::span<const float> x, const std::vector<float>& weight, float epsilon) {
  std::vector<float> out(x.size());
  rms_norm(x, weight, epsilon, out);
  return out;
}

float sigmoid(float x) { return 1.0f / (1.0f + std::exp(-x)); }
}

MtpReference::MtpReference(MtpWeights weights, uint32_t positions)
    : weights_(std::move(weights)), positions_(positions) {}

Result<MtpReference> MtpReference::create(MtpWeights weights, uint32_t positions) {
  const auto c = weights.config;
  if (!positions || !c.layers || weights.layers.size() != c.layers ||
      weights.fuse.size() != (size_t(c.layers) + 1) * kMtpTaps || !c.hidden || !c.head_dim ||
      c.head_dim % 2 || !c.kv_heads || c.q_heads % c.kv_heads || c.block < 2)
    return failure("invalid DSpark reference configuration");
  const uint64_t h=c.hidden, rank=c.rank, kv=uint64_t(c.kv_heads)*c.head_dim, q=uint64_t(c.q_heads)*c.head_dim;
  const auto matrix = [](const std::vector<float>& w, uint64_t rows, uint64_t columns) {
    return rows && columns && rows <= SIZE_MAX / columns && w.size() == rows * columns;
  };
  if (weights.mask.size()!=h || weights.norm.size()!=h || weights.markov_norm.size()!=h ||
      !matrix(weights.w1,c.vocab,rank) || !matrix(weights.rnn,3*rank,2*rank+2*h) ||
      weights.rnn_bias.size()!=3*rank || !matrix(weights.hidden_out,h,rank) || weights.hidden_out_bias.size()!=h)
    return failure("invalid DSpark reference head weights");
  for (const auto& layer : weights.layers) {
    if (layer.input_norm.size()!=h || layer.post_norm.size()!=h || layer.dflare_norm.size()!=h ||
        layer.q_norm.size()!=c.head_dim || layer.k_norm.size()!=c.head_dim || layer.k_norm_ctx.size()!=c.head_dim ||
        !matrix(layer.q,q,h) || !matrix(layer.o,h,q) || !matrix(layer.k,kv,h) || !matrix(layer.v,kv,h) ||
        !matrix(layer.k_ctx,kv,h) || !matrix(layer.v_ctx,kv,h) || !matrix(layer.gate,c.intermediate,h) ||
        !matrix(layer.up,c.intermediate,h) || !matrix(layer.down,h,c.intermediate))
      return failure("invalid DSpark reference layer weights");
  }
  if (positions > UINT32_MAX - c.block || kv > SIZE_MAX / sizeof(float) / (uint64_t(positions)+c.block))
    return failure("invalid DSpark reference cache size");
  MtpReference reference(std::move(weights), positions);
  auto& fuse = reference.fuse_;
  fuse = reference.weights_.fuse;
  for (uint32_t row = 0; row <= c.layers; ++row) {
    const std::span part{fuse.data() + row * kMtpTaps, size_t(kMtpTaps)};
    const float peak = *std::ranges::max_element(part);
    float total = 0;
    for (float& v : part) total += v = std::exp(v - peak);
    for (float& v : part) v /= total;
  }
  const size_t slots = size_t(positions) + c.block;
  reference.keys_.assign(c.layers, std::vector<float>(slots * kv));
  reference.values_ = reference.keys_;
  reference.f_rnn_.assign(size_t(positions) * c.hidden, 0.0f);
  reference.ingested_.assign(positions, false);
  return reference;
}

std::vector<float> MtpReference::mix(const float* features, uint32_t row,
                                     const std::vector<float>& norm) const {
  const auto h = weights_.config.hidden;
  std::vector<float> sum(h, 0.0f);
  for (uint32_t tap = 0; tap < kMtpTaps; ++tap) {
    const float alpha = fuse_[row * kMtpTaps + tap];
    for (uint32_t i = 0; i < h; ++i) sum[i] += alpha * features[size_t(tap) * h + i];
  }
  rms_norm(sum, norm, weights_.config.epsilon, sum);
  return sum;
}

void MtpReference::norm_rope(float* head, const std::vector<float>& norm, uint32_t position) const {
  const auto& c = weights_.config;
  const uint32_t half = c.head_dim / 2;
  rms_norm({head, c.head_dim}, norm, c.epsilon, {head, c.head_dim});
  for (uint32_t i = 0; i < half; ++i) {
    const double angle = double(position) * std::pow(c.rope_theta, -2.0 * i / c.head_dim);
    const float cosine = float(std::cos(angle)), sine = float(std::sin(angle));
    const float a = head[i], b = head[i + half];
    head[i] = a * cosine - b * sine;
    head[i + half] = b * cosine + a * sine;
  }
}

Status MtpReference::ingest(std::span<const float> features, uint32_t start) {
  const auto& c = weights_.config;
  const size_t row_values = size_t(kMtpTaps) * c.hidden, kv = size_t(c.kv_heads) * c.head_dim;
  const size_t rows = features.size() / row_values;
  if (!rows || features.size() % row_values || start > positions_ || rows > positions_ - start)
    return failure("invalid DSpark context rows");
  for (size_t row = 0; row < rows; ++row) {
    const auto position = uint32_t(start + row);
    const float* feature = features.data() + row * row_values;
    for (uint32_t l = 0; l < c.layers; ++l) {
      const auto& w = weights_.layers[l];
      const auto context = mix(feature, l, w.dflare_norm);
      const std::span key{keys_[l].data() + position * kv, kv};
      multiply(w.k_ctx, context, key);
      multiply(w.v_ctx, context, {values_[l].data() + position * kv, kv});
      for (uint32_t head = 0; head < c.kv_heads; ++head)
        norm_rope(key.data() + size_t(head) * c.head_dim, w.k_norm_ctx, position);
    }
    const auto f = mix(feature, c.layers, weights_.markov_norm);
    std::ranges::copy(f, f_rnn_.begin() + ptrdiff_t(size_t(position) * c.hidden));
    ingested_[position] = true;
  }
  return {};
}

void MtpReference::attend(uint32_t layer, std::span<const float> q, uint32_t anchor_position,
                          std::span<float> out) const {
  const auto& c = weights_.config;
  const uint32_t d = c.head_dim, group = c.q_heads / c.kv_heads;
  const size_t kv = size_t(c.kv_heads) * d;
  // Local layers see the window before the block start; every query sees the
  // whole block.
  const uint32_t first = c.is_local(layer) && anchor_position > c.window
      ? anchor_position - c.window : 0u;
  const uint32_t end = anchor_position + c.block;
  const float scale = 1.0f / std::sqrt(float(d));
  std::vector<float> scores(end - first);
  for (uint32_t head = 0; head < c.q_heads; ++head) {
    const float* query = q.data() + size_t(head) * d;
    const size_t offset = size_t(head / group) * d;
    float peak = -INFINITY;
    for (uint32_t p = first; p < end; ++p) {
      scores[p - first] = scale * dot(query, keys_[layer].data() + p * kv + offset, d);
      peak = std::max(peak, scores[p - first]);
    }
    float total = 0;
    for (float& score : scores) total += score = std::exp(score - peak);
    float* target = out.data() + size_t(head) * d;
    std::fill_n(target, d, 0.0f);
    for (uint32_t p = first; p < end; ++p) {
      const float weight = scores[p - first] / total;
      const float* value = values_[layer].data() + p * kv + offset;
      for (uint32_t i = 0; i < d; ++i) target[i] += weight * value[i];
    }
  }
}

Result<std::vector<float>> MtpReference::forward(std::span<const float> anchor_embedding,
                                                 uint32_t anchor_position) {
  const auto& c = weights_.config;
  const size_t h = c.hidden, block = c.block, q = size_t(c.q_heads) * c.head_dim,
               kv = size_t(c.kv_heads) * c.head_dim;
  if (anchor_embedding.size() != h || !anchor_position || anchor_position > positions_ ||
      !std::all_of(ingested_.begin(), ingested_.begin() + anchor_position, std::identity{}))
    return failure("DSpark forward needs an anchor behind a fully ingested context");
  std::vector<float> residual(block * h), x(block * h);
  for (size_t t = 0; t < block; ++t) {
    const auto source = t ? std::span<const float>(weights_.mask) : anchor_embedding;
    std::ranges::copy(source, residual.begin() + ptrdiff_t(t * h));
    rms_norm({residual.data() + t * h, h}, weights_.layers[0].input_norm, c.epsilon, {x.data() + t * h, h});
  }
  std::vector<float> queries(block * q), attended(block * q), projected(h);
  for (uint32_t l = 0; l < c.layers; ++l) {
    const auto& w = weights_.layers[l];
    for (uint32_t t = 0; t < block; ++t) {
      const std::span<const float> input{x.data() + t * h, h};
      const auto position = anchor_position + t;
      multiply(w.q, input, {queries.data() + t * q, q});
      float* key = keys_[l].data() + position * kv;
      multiply(w.k, input, {key, kv});
      multiply(w.v, input, {values_[l].data() + position * kv, kv});
      for (uint32_t head = 0; head < c.q_heads; ++head)
        norm_rope(queries.data() + t * q + size_t(head) * c.head_dim, w.q_norm, position);
      for (uint32_t head = 0; head < c.kv_heads; ++head)
        norm_rope(key + size_t(head) * c.head_dim, w.k_norm, position);
    }
    const auto& next_norm = l + 1 < c.layers ? weights_.layers[l + 1].input_norm : weights_.norm;
    for (uint32_t t = 0; t < block; ++t) {
      attend(l, {queries.data() + t * q, q}, anchor_position, {attended.data() + t * q, q});
      multiply(w.o, {attended.data() + t * q, q}, projected);
      for (size_t i = 0; i < h; ++i) residual[t * h + i] += projected[i];
      const auto inner = normed({residual.data() + t * h, h}, w.post_norm, c.epsilon);
      std::vector<float> gate(c.intermediate), up(c.intermediate);
      multiply(w.gate, inner, gate);
      multiply(w.up, inner, up);
      for (size_t i = 0; i < gate.size(); ++i) gate[i] *= sigmoid(gate[i]) * up[i];
      multiply(w.down, gate, projected);
      for (size_t i = 0; i < h; ++i) residual[t * h + i] += projected[i];
      rms_norm({residual.data() + t * h, h}, next_norm, c.epsilon, {x.data() + t * h, h});
    }
  }
  return x;
}

Result<std::vector<MtpReference::Step>> MtpReference::rollout(std::span<const float> hidden,
    uint32_t anchor, uint32_t anchor_position, const Head& head) const {
  const auto& c = weights_.config;
  const size_t h = c.hidden, r = c.rank;
  if (hidden.size() != size_t(c.block) * h || anchor >= c.vocab || !anchor_position ||
      anchor_position > positions_ || !ingested_[anchor_position - 1])
    return failure("invalid DSpark rollout input");
  std::vector<Step> steps;
  std::vector<float> state(r, 0.0f), input(2 * r + 2 * h), raw(3 * r), combined(h);
  uint32_t previous = anchor;
  const float* f = f_rnn_.data() + size_t(anchor_position - 1) * h;
  for (uint32_t i = 1; i < c.block; ++i) {
    const float* row = hidden.data() + size_t(i) * h;
    std::ranges::copy(state, input.begin());
    std::copy_n(weights_.w1.data() + size_t(previous) * r, r, input.begin() + ptrdiff_t(r));
    std::copy_n(row, h, input.begin() + ptrdiff_t(2 * r));
    std::copy_n(f, h, input.begin() + ptrdiff_t(2 * r + h));
    multiply(weights_.rnn, input, raw);
    Step step{std::vector<float>(r), std::vector<float>(r), {}, 0, {}};
    for (size_t j = 0; j < r; ++j) {
      const float gate = sigmoid(raw[j] + weights_.rnn_bias[j]);
      const float candidate = std::tanh(raw[r + j] + weights_.rnn_bias[r + j]);
      state[j] = gate * state[j] + (1.0f - gate) * candidate;
      step.latent[j] = std::tanh(raw[2 * r + j] + weights_.rnn_bias[2 * r + j]);
    }
    step.state = state;
    multiply(weights_.hidden_out, step.latent, combined);
    for (size_t j = 0; j < h; ++j) combined[j] += row[j] + weights_.hidden_out_bias[j];
    step.head_input=combined;
    step.logits = head(combined);
    if (step.logits.empty() || step.logits.size() > c.vocab)
      return failure("DSpark output head returned an invalid vocabulary");
    // The softcap is monotonic, so the raw maximum is the greedy token.
    step.token = uint32_t(std::ranges::max_element(step.logits) - step.logits.begin());
    previous = step.token;
    steps.push_back(std::move(step));
  }
  return steps;
}
}
