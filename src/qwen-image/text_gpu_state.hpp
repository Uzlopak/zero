#pragma once
// What TextGpu's weight loading and recording share.
#include "qwen-image/text_gpu.hpp"
#include "runner/kernel.hpp"
#include <deque>
#include <optional>
#include <vector>

namespace zero::qwen_image {
struct TextGpu::State {
  enum Kernel { embed, pack, gemm, rows, qkv, attention, kernels };
  ZeContext* context{};
  const TextWeights* weights{};
  std::vector<Qwen4ZeKernel> loaded;
  std::deque<ZeBuffer> buffers;  // ZeArg keeps their addresses, which a deque does not move
  std::vector<uint32_t> staging;  // tiled weights on their way to the device
  size_t device_total{};
  uint32_t tokens{};
  std::optional<ZeBatch> embed_run, layer_run;
  ZeBuffer ids;        // shared
  ZeBuffer positions;  // shared, [tokens][8][8]: block i has the position of pair 8l + i of a head in place l
  // One layer's weights.
  ZeBuffer *wq{}, *wk{}, *wv{}, *wo{}, *wup{}, *wdown{}, *attn_norm{}, *q_norm{}, *k_norm{}, *ffn_norm{}, *table{};
  // Activations.
  ZeBuffer *x{}, *normed{}, *words{}, *wide{}, *keys{}, *values{}, *mixed{}, *operand_q{}, *operand_k{}, *operand_v{};

  [[nodiscard]] Result<ZeBuffer*> device(size_t bytes);
  [[nodiscard]] Status allocate();
  [[nodiscard]] Status load_layer(const TextBlock&);
  [[nodiscard]] Status record();
  [[nodiscard]] Status place(std::span<const TextImage>);
  // x += the pictures' DeepStack rows after this layer.
  [[nodiscard]] Status add_deep(std::span<const TextImage>, size_t layer);
};
}
