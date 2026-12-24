#include "qwen-image/schedule.hpp"
#include <cmath>

namespace zero::qwen_image {
std::vector<float> turbo_sigmas() {
  return {1.0f,0.978453f,0.95418f,0.926626f,0.89508f,0.845148f,0.704534f,0.414568f,0.0f};
}

Result<std::vector<float>> shifted_sigmas(uint32_t steps, uint32_t image_tokens) {
  if (!steps || !image_tokens) return failure("Qwen-Image: a schedule needs steps and image tokens");
  constexpr float base_tokens=256, max_tokens=8192, base_shift=0.5f, max_shift=0.9f, terminal=0.02f;
  const float slope=(max_shift-base_shift)/(max_tokens-base_tokens);
  const float mu=static_cast<float>(image_tokens)*slope+(base_shift-slope*base_tokens);
  std::vector<float> sigmas(size_t(steps)+1,0.0f);
  for (uint32_t i=0;i<steps;++i) {
    const float t=1.0f-static_cast<float>(i)/static_cast<float>(steps);
    sigmas[i]=std::exp(mu)/(std::exp(mu)+(1.0f/t-1.0f));
  }
  // The terminal shift moves the last model evaluation to `terminal`; the final zero stays.
  if (steps>1) {
    const float scale=(1.0f-sigmas[steps-1])/(1.0f-terminal);
    if (std::isfinite(scale) && scale>0)
      for (uint32_t i=0;i<steps;++i) sigmas[i]=1.0f-(1.0f-sigmas[i])/scale;
  }
  return sigmas;
}

Status euler_step(std::span<float> latent, std::span<const float> velocity, float sigma, float next) {
  if (latent.size()!=velocity.size()) return failure("Qwen-Image: latent and velocity sizes differ");
  for (size_t i=0;i<latent.size();++i) latent[i]+=(next-sigma)*velocity[i];
  return {};
}
}
