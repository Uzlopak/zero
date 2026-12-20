#pragma once
#include "core/status.hpp"
#include <string>
#include <string_view>

namespace zero::asr {
struct Transcript { std::string language, text; };
[[nodiscard]] Result<std::string> normalize_language(std::string_view language);
[[nodiscard]] Transcript parse_output(std::string_view raw, std::string_view forced_language = {});
}
