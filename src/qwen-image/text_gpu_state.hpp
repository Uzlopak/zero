#pragma once
// What TextGpu's weight loading and recording share.
#include "qwen-image/text_gpu.hpp"
#include "runner/kernel.hpp"
#include <array>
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
  size_t device_total{};
  uint32_t tokens{};
  size_t pass_bytes{};  // TextGpu::kPassBytes
  std::optional<ZeBatch> embed_run;
  ZeBuffer ids;        // shared
  ZeBuffer positions;  // shared, [tokens][8][8]: block i has the position of pair 8l + i of a head in place l
  // One layer's weights, in host memory. There are two sets: the host fills one while the GPU reads the other.
  struct Weights { ZeBuffer *q{}, *k{}, *v{}, *o{}, *up{}, *down{}, *attn_norm{}, *q_norm{}, *k_norm{}, *ffn_norm{}; };
  std::array<Weights,2> sets;
  std::array<std::optional<ZeBatch>,2> layer_run;  // one recording for each set
  ZeBuffer* table{};  // the embedding
  // Activations.
  ZeBuffer *x{}, *normed{}, *words{}, *wide{}, *keys{}, *values{}, *mixed{}, *operand_q{}, *operand_k{}, *operand_v{};

  [[nodiscard]] Result<ZeBuffer*> device(size_t bytes);
  [[nodiscard]] Status allocate();
  // Writes host memory only, so it may run beside a batch on the GPU.
  [[nodiscard]] static Status load_layer(const TextBlock&, const Weights&);
  // Starts reading a layer's weights from the file; then reads them and tiles them, with the next layer's on the way.
  [[nodiscard]] Status read_ahead(size_t layer);
  [[nodiscard]] Status prepare_layer(size_t layer, const Weights&);
  [[nodiscard]] Status record();
  [[nodiscard]] Status record_layer(size_t set);
  [[nodiscard]] Status place(std::span<const TextImage>);
  // x += the pictures' DeepStack rows after this layer.
  [[nodiscard]] Status add_deep(std::span<const TextImage>, size_t layer);
};
}
