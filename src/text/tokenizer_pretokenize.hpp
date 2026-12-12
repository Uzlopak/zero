#pragma once
#include "core/status.hpp"

#include <string_view>
#include <vector>

namespace zero {

// Returns contiguous views into the original bytes, with no normalization.
// Supports inkling2, qwen35, qwen4 and the GPT-2 aliases gpt2, gpt-2, and default.
// An empty name selects the default for missing metadata; unknown names fail.
[[nodiscard]] Result<std::vector<std::string_view>> tokenizer_pretokenize(std::string_view text, std::string_view pre);

}  // namespace zero
