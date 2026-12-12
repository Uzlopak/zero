#pragma once
#include "format/safetensors.hpp"
#include "core/status.hpp"

#include <cstdint>
#include <span>
#include <string>
#include <vector>

namespace zero {
// The DFlash 2 drafter of incoai/Qwen4-35B-A3B-DFlash2 (config.json and dflash_config). The defaults are that
// release; a config.json beside the weights overrides them, and sizes must agree with the tensors.
struct Dflash2Config {
  uint32_t hidden = 2048, layers = 5, heads = 16, kv_heads = 2, head_dim = 128, ff = 6144, vocab = 248320;
  uint32_t window = 2048, block = 8, mask_id = 248077, conv_kernel = 2, conv_group = 16, rank = 256, top_k = 16;
  std::vector<uint32_t> targets{19, 23, 27, 31, 35};   // zero-based target layers; the tap is the next layer's mixed read
  float epsilon = 1e-6f;
  double rope_theta = 1e7;
  bool causal = true;                                   // attention inside the block
};

// The selector's two codebooks: BF16 rows of `rank` values per token, indexed by the token id.
struct Dflash2Codebooks {
  std::span<const uint16_t> predecessor, successor;
  uint32_t rank = 0;
};

struct Dflash2Layer {
  std::vector<float> input_norm, post_norm, q_norm, k_norm;        // norms: hidden; q/k norms: head_dim
  std::vector<float> q, k, v, o, gate, up, down;                   // row-major [outputs][inputs]
  std::vector<float> attention_base, attention_projection, mlp_base, mlp_projection;
};

struct Dflash2Weights {
  Dflash2Config config;
  std::vector<float> fc, hidden_norm, norm, selector_gate;         // fc: hidden x (targets*hidden); gate: rank x hidden
  std::vector<Dflash2Layer> layers;
};

// Overrides `config` from a config.json (and its dflash_config); a field the engine cannot run is an error.
[[nodiscard]] Status dflash2_read_config(const std::string& path, Dflash2Config& config);

class Dflash2Model {
 public:
  // `directory` holds model.safetensors and optionally config.json.
  [[nodiscard]] static Result<Dflash2Model> open(const std::string& directory);
  const Dflash2Config& config() const { return config_; }
  // The backbone widened to FP32. The selector's codebooks stay BF16 in the mapping (see codebooks()).
  [[nodiscard]] Result<Dflash2Weights> weights() const;
  [[nodiscard]] Result<Dflash2Codebooks> codebooks() const;

 private:
  Dflash2Model() = default;
  [[nodiscard]] Result<const SafeTensor*> check(const std::string& name, std::vector<uint64_t> shape) const;
  [[nodiscard]] Result<std::vector<float>> floats(const std::string& name, std::vector<uint64_t> shape) const;
  SafeTensorsFile file_;
  Dflash2Config config_;
};
}
