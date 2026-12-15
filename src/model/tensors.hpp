#pragma once
#include "model/config.hpp"

namespace zero {
// Every trunk tensor is present with its shape and a GGUF-known storage format;
// extra tensors (including trailing draft blocks) are ignored. Backend loaders
// enforce their own per-role decoding and layout requirements.
[[nodiscard]] Status qwen4_check_tensors(const GgufFile&, const Qwen4Config&);
}
