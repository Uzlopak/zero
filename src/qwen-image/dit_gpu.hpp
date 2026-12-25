#pragma once
// The DiT on the GPU for one latent size and prefix: the prefix (text and reference pictures) once per prompt, then one
// recorded denoising step replayed for every sigma.
#include "qwen-image/config.hpp"
#include "qwen-image/dit_layout.hpp"
#include "ze/batch.hpp"
#include <memory>
#include <span>
#include <string>

namespace zero::qwen_image {
class DitGpu {
 public:
  // Uploads the weights, which are then no longer read from `weights`. The context must outlive the object.
  // `beside_compute`: another model's batches run meanwhile, so fill and copy on the copy engine.
  [[nodiscard]] static Result<std::unique_ptr<DitGpu>> create(ZeContext&, const std::string& kernel_directory,
      const DitWeights& weights, uint32_t text_rows, uint32_t latent_height, uint32_t latent_width,
      std::span<const DitImage> images={}, bool beside_compute=false);
  ~DitGpu();
  // `context` is [text_rows][config.context]; `latents` those of the reference pictures one after another, each
  // [channel][row][column]. Fills the K/V of the prefix for every layer.
  [[nodiscard]] Status prefix(std::span<const float> context, std::span<const float> latents, bool profile=false);
  [[nodiscard]] Status prefix(std::span<const float> context, bool profile=false) { return prefix(context,{},profile); }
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
