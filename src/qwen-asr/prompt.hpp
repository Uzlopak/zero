#pragma once
#include "text/tokenizer.hpp"

namespace zero::asr {
struct Prompt { std::vector<int32_t> ids; size_t audio_offset; std::string language; };
[[nodiscard]] Result<Prompt> prepare_prompt(const Tokenizer& tokenizer, std::string_view context,
    std::string_view language, size_t audio_rows, size_t output_budget);
}
