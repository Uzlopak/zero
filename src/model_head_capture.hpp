#pragma once
#include "status.hpp"
#include <vector>

namespace zero {
struct ModelHeadCapture {
  uint32_t context_begin{},token{};
  uint64_t weight_identity{};
  std::vector<float> input,logits;
};
[[nodiscard]] Status write_head_capture(const std::string&,const ModelHeadCapture&);
[[nodiscard]] Result<ModelHeadCapture> read_head_capture(const std::string&);
}
