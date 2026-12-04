#pragma once
#include "gguf.hpp"
namespace zero {
struct Q8HeadWeights {
  uint32_t k{},n{},visible{};
  float softcap{};
  std::span<const uint8_t> raw;
  uint64_t identity{};
};
// Borrowed original Q8_0 blocks (FP16 scale, then 32 signed bytes).
[[nodiscard]] Result<Q8HeadWeights> q8_head_weights(const GgufFile&);
}
