#pragma once
#include "model/vision.hpp"
#include <array>
#include <vector>

namespace zero {
class GgufFile;
struct Qwen4Config;
class Tokenizer;

namespace vl {
struct DecoderVisionConfig {
  uint32_t hidden, vocab, rope_dims, ple_image_id;
  VisionTokens tokens;
  std::array<int32_t, 4> rope_sections;
};

struct ProjectorConfig {
  static constexpr uint32_t width = 1152, feed_forward_width = 4304, layers = 27, heads = 16;
  static constexpr uint32_t patch = 16, merge = 2, position_grid = 48, output_width = vision_device_width;

  VisionTokens tokens;
  std::array<float, 3> mean, stddev;
  float epsilon;
  uint32_t output = output_width;       // width of the text model's rows
  std::vector<uint32_t> deep = {};      // DeepStack blocks, each with a merger of its own
};

// The Qwen3-VL projector of an image model's text encoder: DeepStack, any output width. No decoder to compare with.
[[nodiscard]] Result<ProjectorConfig> validate_deepstack_projector(const GgufFile& projector);

[[nodiscard]] Result<ProjectorConfig> validate_projector(const GgufFile& projector,
                                                         const DecoderVisionConfig& decoder);
[[nodiscard]] Result<ProjectorConfig> validate_projector(const GgufFile& projector,
                                                         const GgufFile& decoder,
                                                         const Qwen4Config& decoder_config,
                                                         const Tokenizer& tokenizer);
}
}
