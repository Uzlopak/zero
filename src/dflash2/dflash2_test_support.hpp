#pragma once
#include "dflash2/dflash2_model.hpp"

#include <cstdint>
#include <vector>

namespace zero {
// A small drafter (two layers, hidden 8) with deterministic pseudo-random weights, for tests that need to run
// the whole graph in milliseconds.
inline Dflash2Config tiny_dflash2_config() {
  Dflash2Config c;
  c.hidden = 8; c.layers = 2; c.heads = 2; c.kv_heads = 1; c.head_dim = 4; c.ff = 12; c.vocab = 16;
  c.window = 4; c.block = 4; c.mask_id = 3; c.conv_kernel = 2; c.conv_group = 4; c.rank = 3; c.top_k = 4;
  c.targets = {1, 2};
  c.rope_theta = 100;
  return c;
}

class Dflash2Rng {
 public:
  explicit Dflash2Rng(uint64_t seed) : state_(seed) {}
  float next(float scale = 0.3f) {
    state_ = state_ * 6364136223846793005ull + 1442695040888963407ull;
    return (float(int32_t(state_ >> 33) % 2001) / 1000.f - 1.f) * scale;
  }
  std::vector<float> values(size_t n, float scale = 0.3f) {
    std::vector<float> out(n);
    for (float& v : out) v = next(scale);
    return out;
  }
  std::vector<float> norm(size_t n) {
    std::vector<float> out(n);
    for (float& v : out) v = 1.f + next(0.1f);
    return out;
  }

 private:
  uint64_t state_;
};

inline Dflash2Weights tiny_dflash2_weights(const Dflash2Config& c, uint64_t seed = 7) {
  Dflash2Rng rng(seed);
  const size_t h = c.hidden, q = size_t(c.heads) * c.head_dim, kv = size_t(c.kv_heads) * c.head_dim;
  const size_t groups = h / c.conv_group, projected = size_t(2) * c.conv_kernel * groups;
  Dflash2Weights w{c, rng.values(h * c.targets.size() * h), rng.norm(h), rng.norm(h), rng.values(size_t(c.rank) * h), {}};
  for (uint32_t l = 0; l < c.layers; ++l) {
    Dflash2Layer layer;
    layer.input_norm = rng.norm(h); layer.post_norm = rng.norm(h);
    layer.q_norm = rng.norm(c.head_dim); layer.k_norm = rng.norm(c.head_dim);
    layer.q = rng.values(q * h); layer.k = rng.values(kv * h); layer.v = rng.values(kv * h); layer.o = rng.values(h * q);
    layer.gate = rng.values(size_t(c.ff) * h); layer.up = rng.values(size_t(c.ff) * h);
    layer.down = rng.values(h * size_t(c.ff));
    layer.attention_base = rng.values(size_t(2) * c.conv_kernel * h); layer.attention_projection = rng.values(projected * h);
    layer.mlp_base = rng.values(size_t(2) * c.conv_kernel * h); layer.mlp_projection = rng.values(projected * h);
    w.layers.push_back(std::move(layer));
  }
  return w;
}
}
