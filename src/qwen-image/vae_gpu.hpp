#pragma once
// The VAE on the GPU: the decoder and the encoder, each one batch recorded for a fixed size.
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
  // `strip_rows` above 0 bounds the memory of a large picture: the layers from the first that narrows run over strips of
  // at most that many output rows, one after another, each with enough rows around it that its bytes are those of the
  // whole picture. That work around the strips is done more than once, so thinner strips take longer.
  [[nodiscard]] static Result<std::unique_ptr<VaeGpu>> create(ZeContext&, const std::string& kernel_directory,
      const VaeDecoder&, uint32_t latent_height, uint32_t latent_width, uint32_t strip_rows=0);
  // The same for a decoder that is given up: its convolutions' weights are released once the device has them, before
  // the activations are allocated.
  [[nodiscard]] static Result<std::unique_ptr<VaeGpu>> create(ZeContext&, const std::string& kernel_directory,
      VaeDecoder&&, uint32_t latent_height, uint32_t latent_width, uint32_t strip_rows=0);
  ~VaeGpu();
  // Decodes a normalized planar latent [channel][row][column] to interleaved RGBA bytes.
  [[nodiscard]] Result<std::vector<uint8_t>> decode(std::span<const float> latent, bool profile=false);
  // The values behind the last decode's bytes, [channel][row][column]; not for a picture decoded in strips.
  [[nodiscard]] Result<std::vector<float>> values() const;
  uint32_t strips() const;
  uint32_t height() const;
  uint32_t width() const;
  size_t device_bytes() const;  // weights and activations
  [[nodiscard]] Result<ZeBatch::Times> timings() const;
  const ZeBatch& batch() const;
 private:
  struct State;
  [[nodiscard]] static Result<std::unique_ptr<VaeGpu>> make(ZeContext&, const std::string&, const VaeDecoder&,
      VaeDecoder* given_up, uint32_t latent_height, uint32_t latent_width, uint32_t strip_rows);
  VaeGpu();
  std::unique_ptr<State> state_;
};
// Pictures to latents, for editing.
class VaeEncoderGpu {
 public:
  // Height and width are the picture's, multiples of the reduction (16). The context must outlive the object.
  [[nodiscard]] static Result<std::unique_ptr<VaeEncoderGpu>> create(ZeContext&, const std::string& kernel_directory,
      const VaeEncoder&, uint32_t height, uint32_t width);
  ~VaeEncoderGpu();
  // Interleaved RGBA bytes to the normalized latent [channel][row][column], the mean without sampling.
  [[nodiscard]] Result<std::vector<float>> encode(std::span<const uint8_t> rgba, bool profile=false);
  size_t device_bytes() const;
  const ZeBatch& batch() const;
 private:
  struct State;
  VaeEncoderGpu();
  std::unique_ptr<State> state_;
};
}
