#pragma once
#include "core/status.hpp"

namespace zero::serve {

// Explicit input must be a UUIDv4. Accepted IDs own their normalized lowercase value.
[[nodiscard]] Result<std::optional<std::string>> parse_session_id(std::optional<std::string_view> input);
[[nodiscard]] Result<std::string> generate_session_id();

}
