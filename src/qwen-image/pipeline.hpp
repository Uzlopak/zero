#pragma once
// Prompt to pixels: the three stages one after another, each loading its weights when it starts and freeing them
// when it ends. Shared by `zero image` and the image server.
#include "core/status.hpp"
#include <cstdint>
#include <functional>
#include <string>
#include <vector>

namespace zero { class ZeContext; }

namespace zero::qwen_image {
// The DiT takes 16,384 prefix tokens, and each 1024x1024 reference picture brings 4,096 of them.
inline constexpr size_t max_pictures=3;
// Sides are multiples of 32 up to max_side and together at most max_pixels, which takes in the model's native sizes up to
// 2752x1536 and 2528x1696.
inline constexpr uint32_t max_side=2752;
inline constexpr uint64_t max_pixels=uint64_t(2528)*1696;
[[nodiscard]] inline Status check_size(uint32_t width, uint32_t height) {
  for (const uint32_t side:{width,height})
    if (!side || side%32 || side>max_side) return failure("width and height are multiples of 32 up to 2752");
  if (uint64_t(width)*height>max_pixels) return failure("width times height is at most 4.3 megapixels, such as 2752x1536");
  return {};
}
// The output rows a strip of the VAE decoder keeps: 0, the whole picture at once, below 1024x1024 pixels, else 256.
// Strips give the whole picture's bytes in less memory for a little more time (docs/image-kernels.md).
[[nodiscard]] inline uint32_t decoder_strip_rows(uint32_t width, uint32_t height) {
  return uint64_t(width)*height<uint64_t(1024)*1024?0:256;
}
struct GenerateOptions {
  std::string diffusion_model, llm, vae, prompt, output="output.png";
  uint32_t width=1024, height=1024, steps=8;
  uint64_t seed=42;
  bool flux_schedule=false;  // --sigmas flux; the default is the fixed schedule of the Turbo weights
  // Guidance, on with a scale other than 1: every step also runs against negative_prompt, and its velocity is
  // N + cfg_scale (P - N). About twice the denoising time.
  std::string negative_prompt{};
  float cfg_scale=1.0f;
  // Editing: the bytes of up to max_pictures picture files, which the prompt may call image 1, 2 and 3, and the
  // vision projector of the text encoder that reads them.
  std::vector<std::vector<uint8_t>> pictures{};
  std::string mmproj{};
  std::string trace_graph{};  // --trace-graph DIR: GPU time per kernel and a Mermaid flowchart per stage
};
// Called before each piece of work: the stage, and the step within it (0 of 0 outside denoising).
// A false return stops the generation with an error.
using Progress=std::function<bool(std::string_view stage, uint32_t step, uint32_t steps)>;
// The most memory any stage takes, for a caller that can make room first.
[[nodiscard]] Result<uint64_t> generation_memory(const GenerateOptions&);
// RGBA8, options.width*options.height*4 bytes. Fails instead of starting a stage that does not fit in memory.
[[nodiscard]] Result<std::vector<uint8_t>> generate(ZeContext&, const std::string& kernels, const GenerateOptions&,
                                                    const Progress&);
}
