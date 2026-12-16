#pragma once
#include "core/status.hpp"
#include <string_view>
namespace zero::serve {
// Preserve validated call metadata while presenting the same JSON envelope in history and new output.
[[nodiscard]] Result<std::string> constrained_tool_history(std::string_view template_json, bool wrap_answers = false);
}
