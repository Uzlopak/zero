#pragma once
// The DiT on the GPU for one latent size and prefix: the prefix (text and reference pictures) once per prompt, then one
// recorded denoising step replayed for every sigma.
#include "qwen-image/config.hpp"
#include "qwen-image/dit_layout.hpp"
#include "ze/batch.hpp"
#include <memory>
#include <optional>
#include <span>
#include <string>

namespace zero::qwen_image {
// Guidance: a second prompt to steer away from, with its rows and pictures as `text_rows` and `images` are the first's.
// A step runs the image once with each, P and N, and takes N + scale (P - N) as the velocity.
struct DitNegative {
  uint32_t text_rows{};
  std::span<const DitImage> images{};
  float scale{};
};
class DitGpu {
 public:
  // Uploads the weights, which are then no longer read from `weights`. The context must outlive the object.
  // `beside_compute`: another model's batches run meanwhile, so fill and copy on the copy engine.
  [[nodiscard]] static Result<std::unique_ptr<DitGpu>> create(ZeContext&, const std::string& kernel_directory,
      const DitWeights& weights, uint32_t text_rows, uint32_t latent_height, uint32_t latent_width,
      std::span<const DitImage> images={}, bool beside_compute=false, std::optional<DitNegative> negative={});
  ~DitGpu();
  // `context` is [text_rows][config.context]; `latents` those of the reference pictures one after another, each
  // [channel][row][column]. Fills the K/V of the prefix for every layer.
  [[nodiscard]] Status prefix(std::span<const float> context, std::span<const float> latents, bool profile=false);
  [[nodiscard]] Status prefix(std::span<const float> context, bool profile=false) { return prefix(context,{},profile); }
  // The same for the negative prompt, when the object was made with one.
  [[nodiscard]] Status negative_prefix(std::span<const float> context, std::span<const float> latents, bool profile=false);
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
