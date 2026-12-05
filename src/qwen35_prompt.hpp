#pragma once
#include "tokenizer.hpp"
#include <vector>

namespace zero {
// One user turn in the Qwen3.5 ChatML layout, with thinking off.
[[nodiscard]] Result<std::vector<uint32_t>> qwen35_prompt(const Tokenizer&, std::string_view user);
}
