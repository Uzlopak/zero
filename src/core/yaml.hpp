#pragma once
#include "core/status.hpp"
#include <ryml.hpp>

namespace zero {
// Owns a copy of the input. Parse errors use Result. Reading the tree cannot: check a node's type before reading
// it, as a wrong access ends the process.
[[nodiscard]] Result<ryml::Tree> parse_yaml(std::string_view source);
}
