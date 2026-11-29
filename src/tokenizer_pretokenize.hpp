#pragma once

#include <string_view>
#include <vector>

namespace zero {

// Returns contiguous views into the original bytes, with no normalization.
// Supports inkling2 and the GPT-2 aliases gpt2, gpt-2, and default.
// An empty name selects the default for missing metadata; unknown names throw.
std::vector<std::string_view> tokenizer_pretokenize(std::string_view text, std::string_view pre);

}  // namespace zero
