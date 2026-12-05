#pragma once
#include "serve_api.hpp"

namespace zero::serve {
struct BackendOptions {
  std::string gguf;
  uint32_t context = 0;  // 0: the architecture's default
  bool int8 = false;     // Qwen3.5: int8 prompt path
  bool draft = false;    // Qwen3.5: draft block for greedy requests
};
// Loads a GGUF of either supported architecture onto the GPU.
[[nodiscard]] Result<ServeEngine> load_engine(const BackendOptions&);
}
