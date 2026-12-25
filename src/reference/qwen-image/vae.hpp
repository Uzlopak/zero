#pragma once
// FP32 CPU reference of the VAE. Images are [channels][height][width].
#include "core/status.hpp"
#include "qwen-image/vae_config.hpp"
#include <cstdint>
#include <span>
#include <vector>

namespace zero::qwen_image {
struct Image {
  uint32_t channels{}, height{}, width{};
  std::vector<float> values;
};
[[nodiscard]] Result<Image> convolve(const Conv&, const Image&);
// Decodes a normalized diffusion latent to values in about [-1,1].
[[nodiscard]] Result<Image> decode_latent(const VaeDecoder&, const Image& latent);
// The normalized latent (the mean, without sampling) of an image in [-1,1]; its sides are multiples of the reduction.
[[nodiscard]] Result<Image> encode_image(const VaeEncoder&, const Image&);
// (v+1)/2 clamped to [0,1], rounded to bytes, pixels interleaved.
std::vector<uint8_t> image_bytes(const Image&);
}
