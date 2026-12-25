#pragma once
// FP32 CPU reference of one Qwen-Image 2.1 DiT, the strict oracle of the GPU kernels.
// The prefix (text, and reference pictures for editing) never sees the generated image and is modulated at timestep 0, so its K/V is the same in every step.
#include "core/status.hpp"
#include "qwen-image/config.hpp"
#include "qwen-image/dit_layout.hpp"
#include <cstdint>
#include <span>
#include <vector>

namespace zero::qwen_image {
// Per layer, [tokens][hidden] keys (after norm and RoPE) and values of the prefix.
struct DitPrefix {
  uint32_t tokens{}, next{};  // next: the sequence coordinate of the generated image
  std::vector<std::vector<float>> keys, values;
};
// `context` is [tokens][config.context], the text encoder's rows.
[[nodiscard]] Result<DitPrefix> dit_prefix(const DitWeights&, std::span<const float> context);
// With reference pictures. `latents` holds theirs one after another, each [channels][height][width].
[[nodiscard]] Result<DitPrefix> dit_prefix(const DitWeights&, std::span<const float> context,
    std::span<const DitImage> images, std::span<const float> latents);
// `latent` and the returned velocity are [channels][height][width]; `sigma` is in [0,1].
[[nodiscard]] Result<std::vector<float>> dit_step(const DitWeights&, const DitPrefix&,
    std::span<const float> latent, uint32_t height, uint32_t width, float sigma);
// [cos(t f_j)..., sin(t f_j)...] with f_j = 10000^(-j/half).
void timestep_embedding(float timestep, std::span<float> out);
// Rotates adjacent pairs of one head by the angles of its (sequence, row, column) position.
void rope_3d(std::span<float> head, const std::array<uint32_t,3>& axes, const std::array<float,3>& position);
}
