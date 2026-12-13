#pragma once
#include "model/config.hpp"

namespace zero {
// Every trunk tensor is present with its shape and a known format.
[[nodiscard]] Status qwen4_check_tensors(const GgufFile&, const Qwen4Config&);
}
