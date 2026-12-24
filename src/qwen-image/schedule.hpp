#pragma once
// Flow-matching sigma schedules. A schedule of N steps has N+1 sigmas and ends at zero.
#include "core/status.hpp"
#include <cstdint>
#include <span>
#include <vector>

namespace zero::qwen_image {
// The fixed 8-step schedule of the Turbo weights.
std::vector<float> turbo_sigmas();
// The base model's resolution-shifted schedule; image_tokens is (width/16)*(height/16).
[[nodiscard]] Result<std::vector<float>> shifted_sigmas(uint32_t steps, uint32_t image_tokens);
// latent += (next - sigma) * velocity
[[nodiscard]] Status euler_step(std::span<float> latent, std::span<const float> velocity, float sigma, float next);
}
