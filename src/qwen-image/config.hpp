#pragma once
// Shapes and tensor map of the Qwen-Image 2.1 DiT. The GGUF carries no metadata, so both come from tensor shapes.
#include "core/status.hpp"
#include "format/gguf.hpp"
#include "format/read_ahead.hpp"
#include <array>
#include <cstdint>
#include <span>
#include <vector>

namespace zero::qwen_image {
struct DitConfig {
  uint32_t layers{}, hidden{}, heads{}, head_dim{}, ffn{}, latent_channels{}, context{}, output_channels{};
  // RoPE dimensions of the position axes (sequence, row, column); they add up to head_dim.
  std::array<uint32_t,3> axes{};
};
// A row-major [rows][columns] weight borrowed from the model file.
struct Matrix {
  GgufType type{GgufType::Unknown};
  std::span<const uint8_t> raw;
  uint32_t rows{}, columns{};
};
// `w` with its bytes read through `from`; see read_tensor.
[[nodiscard]] inline Result<Matrix> read_matrix(TensorReader* from, Matrix w) {
  ZERO_ASSIGN(raw,read_tensor(from,w.raw));
  w.raw=raw;
  return w;
}
struct DitBlock {
  Matrix to_q, to_k, to_v, to_out, gate_up, out, norm_q, norm_k;
};
struct DitWeights {
  DitConfig config;
  TensorReader* file{};  // reads the bytes that `raw` names; null: the spans hold them
  Matrix img_in, modulation, norm_out, proj_out, time_in, time_out, text_norm, text_in, text_out;
  std::vector<DitBlock> blocks;
};
// `file` holds the whole GGUF; the returned weights borrow it.
[[nodiscard]] Result<DitWeights> load_dit(std::span<const GgufTensor> tensors, std::span<const uint8_t> file);
}
