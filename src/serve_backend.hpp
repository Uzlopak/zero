#pragma once
#include "serve_api.hpp"

namespace zero::serve {
struct BackendOptions {
  std::string gguf;
  uint32_t context = 0;  // 0: the architecture's default
  bool exact = false;    // Qwen3.5: FP32 prompt inputs instead of int8
  bool draft = false;    // Qwen3.5: draft block for greedy requests
};
// Loads a GGUF of either supported architecture onto the GPU.
[[nodiscard]] Result<ServeEngine> load_engine(const BackendOptions&);
}
