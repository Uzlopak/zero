#pragma once
// The DiT on the GPU for one latent size and prefix length: the text prefix once per prompt, then one recorded
// denoising step replayed for every sigma.
#include "qwen-image/config.hpp"
#include "ze/batch.hpp"
#include <memory>
#include <span>
#include <string>

namespace zero::qwen_image {
class DitGpu {
 public:
  // Uploads the weights, which are then no longer read from `weights`. The context must outlive the object.
  [[nodiscard]] static Result<std::unique_ptr<DitGpu>> create(ZeContext&, const std::string& kernel_directory,
      const DitWeights& weights, uint32_t text_tokens, uint32_t latent_height, uint32_t latent_width);
  ~DitGpu();
  // `context` is [text_tokens][config.context]. Fills the K/V of the prefix for every layer.
  [[nodiscard]] Status prefix(std::span<const float> context, bool profile=false);
  // Latents and velocities are [channel][row][column].
  [[nodiscard]] Status set_latent(std::span<const float>);
  // One Euler step from `sigma` to `next`.
  [[nodiscard]] Status step(float sigma, float next, bool profile=false);
  [[nodiscard]] Result<std::vector<float>> latent();
  std::span<const float> velocity() const;  // of the last step
  size_t device_bytes() const;
  const ZeBatch& step_batch() const;
  const ZeBatch& prefix_batch() const;
 private:
  struct State;
  DitGpu();
  std::unique_ptr<State> state_;
};
}
