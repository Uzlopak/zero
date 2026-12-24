#pragma once
// The VAE decoder on the GPU: one batch, recorded for a fixed latent size.
#include "qwen-image/vae_planes.hpp"
#include "ze/batch.hpp"
#include <memory>
#include <span>
#include <string>

namespace zero::qwen_image {
class VaeGpu {
 public:
  // latent_height and latent_width are the image's size / 16 (2 per upsampling block in general). The context
  // must outlive the object.
  [[nodiscard]] static Result<std::unique_ptr<VaeGpu>> create(ZeContext&, const std::string& kernel_directory,
      const VaeDecoder&, uint32_t latent_height, uint32_t latent_width);
  ~VaeGpu();
  // Decodes a normalized planar latent [channel][row][column] to interleaved RGBA bytes.
  [[nodiscard]] Result<std::vector<uint8_t>> decode(std::span<const float> latent, bool profile=false);
  // The values behind the last decode's bytes, [channel][row][column].
  [[nodiscard]] Result<std::vector<float>> values() const;
  uint32_t height() const;
  uint32_t width() const;
  size_t device_bytes() const;  // weights and activations
  [[nodiscard]] Result<ZeBatch::Times> timings() const;
  const ZeBatch& batch() const;
 private:
  struct State;
  VaeGpu();
  std::unique_ptr<State> state_;
};
}
