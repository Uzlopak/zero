#pragma once
#include "serve/request.hpp"

namespace zero::serve {
struct ToolCall;
[[nodiscard]] Status collect_tool_schemas(std::string_view tools, ToolSchemas&, ToolValidators&);
[[nodiscard]] Status validate_tool_call(const ToolCall&, const ToolValidators&);
}
