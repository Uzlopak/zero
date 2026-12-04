#pragma once
#include "model_moe.hpp"
#include <vector>

namespace zero {
struct ModelMoeCapture {
  uint32_t experts{},context_begin{},logical_layer{},physical_layer{},token{};
  std::vector<float> input;
  std::vector<ModelMoeRoute> routes;
  uint64_t weight_identity=0;
};
[[nodiscard]] Status write_moe_capture(const std::string&,const ModelMoeCapture&);
[[nodiscard]] Result<ModelMoeCapture> read_moe_capture(const std::string&);
}
