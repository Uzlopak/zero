#pragma once
// The Qwen-Image 2.1 VAE (Wan 2.2 layout). Its temporal kernels are 1, so a still image is pure 2-D;
// time_conv never runs for one frame and is not read.
#include "core/status.hpp"
#include "format/read_ahead.hpp"
#include "format/safetensors.hpp"
#include <cstdint>
#include <span>
#include <vector>

namespace zero::qwen_image {
// weight is [outputs][inputs][kernel][kernel]; padding keeps the spatial size.
struct Conv {
  uint32_t outputs{}, inputs{}, kernel{};
  std::vector<float> weight, bias;
};
struct ResidualBlock {
  std::vector<float> gamma_in, gamma_out;
  Conv first, second, shortcut;  // shortcut.outputs is 0 when the widths agree
};
struct UpBlock {
  std::vector<ResidualBlock> residual;
  Conv resample;            // outputs is 0 in the last block, which does not upsample
  uint32_t temporal{1};     // channel grouping factor of the DupUp3D shortcut
};
struct VaeDecoder {
  uint32_t latent_channels{}, image_channels{};
  std::vector<float> mean, deviation;  // latent de-normalization
  Conv post_quant, input;
  ResidualBlock middle_first, middle_second;
  std::vector<float> attention_gamma;
  Conv to_qkv, projection;
  std::vector<UpBlock> up;
  std::vector<float> head_gamma;
  Conv head;
};
struct DownBlock {
  std::vector<ResidualBlock> residual;
  Conv resample;            // outputs is 0 in the last block, which keeps the size
  uint32_t temporal{1};     // channel grouping factor of the AvgDown3D shortcut
};
// Pictures to latents, for editing. The mirror of the decoder.
struct VaeEncoder {
  uint32_t image_channels{}, latent_channels{};
  std::vector<float> mean, deviation;
  Conv input;
  std::vector<DownBlock> down;
  ResidualBlock middle_first, middle_second;
  std::vector<float> attention_gamma;
  Conv to_qkv, projection;
  std::vector<float> head_gamma;
  Conv head, quant;         // twice the latent's channels: the mean, then the log variance, which is not used
};
// The tensors are read through `file` (null: their spans hold the bytes).
[[nodiscard]] Result<VaeEncoder> load_vae_encoder(std::span<const SafeTensor> tensors, TensorReader* file=nullptr);
// Copies and widens the decoder's BF16 or F32 tensors.
[[nodiscard]] Result<VaeDecoder> load_vae_decoder(std::span<const SafeTensor> tensors, TensorReader* file=nullptr);
}
