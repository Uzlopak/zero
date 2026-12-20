#pragma once
#include "text/tokenizer.hpp"

namespace zero::asr {
[[nodiscard]] Result<Tokenizer> load_tokenizer(std::string_view vocab_json, std::string_view merges,
                                               std::string_view tokenizer_config);
[[nodiscard]] Result<std::vector<int32_t>> encode_text(const Tokenizer& tokenizer, std::string_view text);
}
