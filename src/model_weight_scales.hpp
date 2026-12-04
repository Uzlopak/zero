#pragma once
#include "gguf.hpp"

namespace zero {
[[nodiscard]] Status validate_model_projection_scales(const GgufFile&);
}
