#pragma once
// `zero image`: text to image and edits with Qwen-Image 2.1, under sd-cli's flag names.
#include "qwen-image/pipeline.hpp"
#include <span>
#include <string_view>

namespace zero::cli {
struct ImageOptions : qwen_image::GenerateOptions {
  std::vector<std::string> images{};  // --image: the files to edit, read by run_image
};
// The arguments after `image`. Sizes are multiples of 32.
[[nodiscard]] Result<ImageOptions> parse_image(std::span<const std::string_view>);
std::string_view image_help();
[[nodiscard]] Result<int> run_image(std::span<const std::string_view>);
}
