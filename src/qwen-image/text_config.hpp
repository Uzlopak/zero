#pragma once
// The text encoder: the decoder stack of a Qwen3-VL-8B GGUF, without output_norm and the LM head.
#include "qwen-image/config.hpp"

namespace zero::qwen_image {
struct TextConfig { uint32_t layers{}, hidden{}, heads{}, kv_heads{}, head_dim{}, ffn{}, vocabulary{}; };
struct TextBlock {
  Matrix attn_norm, q, k, v, output, q_norm, k_norm, ffn_norm, gate, up, down;
};
struct TextWeights {
  TextConfig config;
  TensorReader* file{};  // reads the bytes that `raw` names; null: the spans hold them
  Matrix embedding;
  std::vector<TextBlock> blocks;
};
// `file` holds the whole GGUF; the returned weights borrow it. output and output_norm are not read.
[[nodiscard]] Result<TextWeights> load_text(std::span<const GgufTensor> tensors, std::span<const uint8_t> file);
}
