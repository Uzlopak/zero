#pragma once
// The text encoder on the GPU: one layer's dispatches recorded once and run per layer, with that layer's weights
// copied into the same buffers, so the device holds one layer and the embedding table.
#include "qwen-image/text_config.hpp"
#include "qwen-image/text_image.hpp"
#include "ze/batch.hpp"
#include <memory>
#include <span>
#include <string>

namespace zero::qwen_image {
class TextGpu {
 public:
  // Activations one pass of text_gemm may hold, so that they stay in the 8 MB L2 cache. More passes read the weights more
  // often; 4 to 7 MB were within 10 % of each other (studio/text_gemm).
  static constexpr size_t kPassBytes=7'000'000;
  // For prompts of `tokens` tokens. The context and `weights`, with the file they borrow, must outlive the object.
  // `pass_bytes`: see kPassBytes; the bits of the result do not depend on it.
  [[nodiscard]] static Result<std::unique_ptr<TextGpu>> create(ZeContext&, const std::string& kernel_directory,
      const TextWeights& weights, uint32_t tokens, size_t pass_bytes=kPassBytes);
  ~TextGpu();
  // The residual stream after the last block, [tokens - drop][hidden].
  [[nodiscard]] Result<std::vector<float>> encode(std::span<const uint32_t> tokens, uint32_t drop,
                                                  std::span<const TextImage> images={}, bool profile=false);
  size_t device_bytes() const;
 private:
  struct State;
  TextGpu();
  std::unique_ptr<State> state_;
};
}
