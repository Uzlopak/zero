#pragma once
#include "serve/api.hpp"

#include <array>

namespace zero { class Tokenizer; }
namespace zero::serve {
[[nodiscard]] std::optional<std::array<int32_t,3>> find_fim_tokens(const Tokenizer&);
[[nodiscard]] Result<std::vector<int32_t>> encode_infill_prompt(const ServeEngine&, const ApiRequest&);
}
