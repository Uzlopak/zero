#include "model_weight_scales.hpp"
#include <unordered_set>

namespace zero {
Status validate_model_projection_scales(const GgufFile& file) {
  std::unordered_set<std::string_view> names;
  names.reserve(file.tensors().size());
  for (const auto& tensor:file.tensors()) {
    if (tensor.name.ends_with(".input_scale"))
      return failure("Unsupported activation scale tensor: "+tensor.name,ErrorCode::unsupported);
    names.insert(tensor.name);
  }
  for (const auto& tensor:file.tensors()) {
    if (tensor.shape.size()!=2 || !tensor.name.ends_with(".weight")) continue;
    const auto scale=tensor.name.substr(0,tensor.name.size()-7)+".scale";
    if (names.contains(scale))
      return failure("Unsupported scale tensor for a 2D matrix: "+scale,ErrorCode::unsupported);
  }
  // Expert .scale tensors accompany 3D weights and retain their existing path.
  return {};
}
}
