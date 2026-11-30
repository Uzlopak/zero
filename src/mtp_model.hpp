#pragma once
#include "safetensors.hpp"
#include "status.hpp"

#include <array>
#include <bit>
#include <cstdint>
#include <initializer_list>
#include <string>
#include <vector>

namespace zero {
constexpr uint32_t kMtpTaps = 4;

// The DSpark speculator of Inkling-2-Mini (config.json: mtp_config). Sizes come
// from the tensor shapes. The remaining fields default to the released mtp_config
// and are overridden by a config.json beside the weights.
struct MtpConfig {
  uint32_t hidden = 2304, layers = 3, q_heads = 24, kv_heads = 8, head_dim = 128;
  uint32_t intermediate = 9216, vocab = 201024, rank = 256;
  uint32_t block = 8, window = 1024;
  float epsilon = 1e-6f;
  double rope_theta = 1e6;
  std::vector<uint32_t> local_layers{0, 2};
  // Target layer visits whose input (the AttnRes partial block) is read; the
  // last one is the target's visit count and means its final-norm output.
  std::array<uint32_t, kMtpTaps> target_layers{5, 23, 41, 48};
  bool is_local(uint32_t layer) const;
};

struct MtpLayerWeights {
  std::vector<float> input_norm, post_norm, dflare_norm, q_norm, k_norm, k_norm_ctx;
  // Row-major [outputs][inputs].
  std::vector<float> q, k, v, o, k_ctx, v_ctx, gate, up, down;
};

struct MtpWeights {
  MtpConfig config;
  std::vector<float> fuse;  // [layers + 1][taps]; the last row feeds the Markov head
  std::vector<float> mask, norm;
  std::vector<MtpLayerWeights> layers;
  // rnn columns are [state, previous embedding, hidden, f_rnn].
  std::vector<float> markov_norm, w1, rnn, rnn_bias, hidden_out, hidden_out_bias;
};

class MtpModel {
 public:
  [[nodiscard]] static Result<MtpModel> open(const std::string& path);
  const MtpConfig& config() const { return config_; }
  // False when no config.json accompanied the weights.
  bool has_config_file() const { return config_file_; }
  // The BF16 payload of a tensor with exactly this shape.
  [[nodiscard]] Result<const uint16_t*> bf16(const std::string& name,
                                            std::initializer_list<uint64_t> shape) const;
  [[nodiscard]] Result<std::vector<float>> floats(const std::string& name,
                                                 std::initializer_list<uint64_t> shape) const;
  // Every tensor widened to FP32, for the CPU reference.
  [[nodiscard]] Result<MtpWeights> weights() const;

 private:
  MtpModel() = default;
  [[nodiscard]] Status shapes();
  [[nodiscard]] Status read_config(const std::string& path);
  SafeTensorsFile file_;
  MtpConfig config_;
  bool config_file_ = false;
};

inline float bf16_to_float(uint16_t bits) { return std::bit_cast<float>(uint32_t(bits) << 16); }

bool run_mtp_model_tests();
}
