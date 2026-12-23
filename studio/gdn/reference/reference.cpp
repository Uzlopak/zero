// What `gdn` computes (shaders/qwen4/deltanet/gdn.cl, in the order of its .asm). Channels per token: the query
// heads of key_heads * 128, then the keys of key_heads * 128, then the values of heads * 128. For value head h,
// key head k = h % key_heads, token t < step[1] and state row r: biased = alpha + dt[h]; softplus = biased above 20,
// else ln(1 + e^biased); decay = e^(softplus * a[h]); gate = 1 / (1 + e^-beta); product = k . S (a 16-term chain per
// lane, then eight lanes summed as ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7))); delta = (value - decay * product) * gate;
// S = k * delta + S * decay; y = scale * (q . S) in the same lane order. Exponentials are the plain functions of
// the same products (std::exp2 of x * log2 e), not the GPU's approximations. flags bit 1 leaves the state input
// unchanged and writes deltas[t][h][r] = delta instead.
#include "studio/reference.hpp"
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>

namespace zero {
namespace {
constexpr float kLog2e = 1.44269504f;
constexpr float kScale = 0.0883883461f;  // 1 / sqrt(128)

float float_at(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value, bytes.data() + index * 4, 4);
  return value;
}

// Lane L owns words L, L+8, L+16, L+24 of a row: the chain runs word 1, 0, 2, 3, each from its .w to its .x.
float lane_chain(const float* row, const float* vec, uint32_t lane) {
  const uint32_t order[4] = {1, 0, 2, 3};
  float acc = 0.f;
  bool first = true;
  for (uint32_t word : order) {
    for (int comp = 3; comp >= 0; --comp) {
      const size_t column = size_t(4) * (lane + 8 * word) + size_t(comp);
      if (first) {
        acc = row[column] * vec[column];
        first = false;
      } else {
        acc = std::fma(row[column], vec[column], acc);
      }
    }
  }
  return acc;
}

// The sum over the 8 lanes of a subgroup in the kernel's order.
float sum8(const float* a) {
  return ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
}

float dot_row(const float* row, const float* vec) {
  float lanes[8];
  for (uint32_t lane = 0; lane < 8; ++lane) lanes[lane] = lane_chain(row, vec, lane);
  return sum8(lanes);
}
}  // namespace

Result<std::vector<char>> studio_reference_gdn(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args = spec.stages.front().args;
  if (args.size() != 12 || spec.outputs.empty())
    return failure("studio: gdn takes x, dt, a, y, state, alpha, beta, deltas, step, heads, key_heads, flags");
  const auto x = inputs.find(args[0]), dt = inputs.find(args[1]), a = inputs.find(args[2]);
  const auto state_in = inputs.find(args[4]), alpha = inputs.find(args[5]), beta = inputs.find(args[6]);
  const auto step = inputs.find(args[8]);
  if (x == inputs.end() || dt == inputs.end() || a == inputs.end() || state_in == inputs.end() ||
      alpha == inputs.end() || beta == inputs.end() || step == inputs.end() || step->second.size() < 8)
    return failure("studio: gdn needs x, dt, a, state, alpha, beta and step as inputs");
  ZERO_ASSIGN(heads, parse_number<uint32_t>(args[9], "heads"));
  ZERO_ASSIGN(key_heads, parse_number<uint32_t>(args[10], "key_heads"));
  ZERO_ASSIGN(flags, parse_number<uint32_t>(args[11], "flags"));
  if (heads == 0 || key_heads == 0) return failure("studio: gdn needs heads and key_heads");
  uint32_t tokens;
  std::memcpy(&tokens, step->second.data() + 4, 4);

  size_t y_size = 0, state_size = 0, deltas_size = 0;
  for (const auto& buffer : spec.buffers) {
    if (buffer.name == args[3]) y_size = buffer.bytes;
    if (buffer.name == args[4]) state_size = buffer.bytes;
    if (buffer.name == args[7]) deltas_size = buffer.bytes;
  }
  const size_t rows = size_t(heads) * 128, channels = (2 * size_t(key_heads) + heads) * 128;
  const size_t live = size_t(tokens) * rows;
  if (live != spec.elements || live * 4 > y_size || rows * 128 * 4 > state_size || ((flags & 2) && live * 4 > deltas_size))
    return failure("studio: gdn needs elements = step[1] * heads * 128, within y, deltas and state");
  if (size_t(tokens) * channels * 4 > x->second.size() || size_t(tokens) * heads * 4 > alpha->second.size() ||
      size_t(tokens) * heads * 4 > beta->second.size() || heads * 4 > dt->second.size() || heads * 4 > a->second.size() ||
      rows * 128 * 4 > state_in->second.size())
    return failure("studio: gdn inputs are too small for heads, key_heads and step[1]");

  std::vector<float> state(rows * 128), deltas(live), y(live);
  for (size_t i = 0; i < state.size(); ++i) state[i] = float_at(state_in->second, i);
  const bool deferred = (flags & 2) != 0;
  std::vector<float> mixed(size_t(tokens) * channels);
  for (size_t i = 0; i < mixed.size(); ++i) mixed[i] = float_at(x->second, i);

  for (uint32_t t = 0; t < tokens; ++t) {
    for (uint32_t h = 0; h < heads; ++h) {
      const uint32_t key = h % key_heads;
      const float* token = mixed.data() + size_t(t) * channels;
      const float* query = token + size_t(key) * 128;
      const float* key_vector = token + (size_t(key_heads) + key) * 128;
      const float* value = token + (2 * size_t(key_heads) + h) * 128;
      const float bias = float_at(dt->second, h), rate = float_at(a->second, h);
      const float biased = float_at(alpha->second, size_t(t) * heads + h) + bias;
      const float raw = float_at(beta->second, size_t(t) * heads + h);
      // log1p keeps the digits that log(1 + exp(x)) loses for very negative x.
      const float softplus = biased > 20.0f ? biased : std::log1p(std::exp(biased));
      const float decay = std::exp2((softplus * kLog2e) * rate);
      const float gate = 1.0f / (1.0f + std::exp2(raw * -kLog2e));
      for (uint32_t r = 0; r < 128; ++r) {
        float* row = state.data() + (size_t(h) * 128 + r) * 128;
        const float product = dot_row(row, key_vector);
        const float delta = std::fma(-decay, product, value[r]) * gate;
        const size_t out = size_t(t) * rows + size_t(h) * 128 + r;
        deltas[out] = delta;
        for (size_t c = 0; c < 128; ++c) row[c] = std::fma(key_vector[c], delta, row[c] * decay);
        y[out] = dot_row(row, query) * kScale;
      }
    }
  }

  std::vector<char> out;
  for (const auto& name : spec.outputs) {
    if (name == args[3]) {
      std::vector<char> bytes(y_size, 0);
      std::memcpy(bytes.data(), y.data(), live * 4);
      out.insert(out.end(), bytes.begin(), bytes.end());
    } else if (name == args[4]) {
      std::vector<char> bytes(state_size, 0);
      if (deferred) std::memcpy(bytes.data(), state_in->second.data(), std::min(state_size, state_in->second.size()));
      else std::memcpy(bytes.data(), state.data(), state.size() * 4);
      out.insert(out.end(), bytes.begin(), bytes.end());
    } else if (name == args[7]) {
      std::vector<char> bytes(deltas_size, 0);
      if (deferred) std::memcpy(bytes.data(), deltas.data(), live * 4);
      out.insert(out.end(), bytes.begin(), bytes.end());
    } else {
      return failure("studio: gdn outputs are y, state and deltas");
    }
  }
  return out;
}
}  // namespace zero
