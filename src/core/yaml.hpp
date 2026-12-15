#pragma once
#include "core/status.hpp"
#include <ryml.hpp>

namespace zero {
// Owns a copy of the input. Parse errors use Result; callbacks are local to this parse.
[[nodiscard]] Result<ryml::Tree> parse_yaml(std::string_view source);
}
