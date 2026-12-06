#pragma once
#include "serve_api.hpp"

#include <optional>

namespace zero::serve {
struct BackendOptions {
  std::string gguf;
  uint32_t context = 0;  // 0: the architecture's default
  bool exact = false;    // Qwen3.5: FP32 prompt inputs instead of int8
  bool draft = false;    // Qwen3.5: draft block
  std::optional<uint32_t> draft_length;  // tokens per draft step
  uint32_t draft_min = 0;
  float draft_p_min = 0;
  std::string backend = "auto";  // Qwen3.5: auto, level-zero or vulkan
};
// Loads a GGUF of either supported architecture onto the GPU.
[[nodiscard]] Result<ServeEngine> load_engine(const BackendOptions&);
}
