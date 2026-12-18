#pragma once
#include "core/status.hpp"
#include <span>
#include <vector>

namespace zero {
bool cli_toggle(std::string_view flag);
[[nodiscard]] Result<std::vector<std::string>> expand_preset(std::span<const char* const> argv);
}
