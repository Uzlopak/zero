#pragma once
#include "serve/reply.hpp"

namespace zero::serve {
[[nodiscard]] Result<ToolCall> parse_tagged_call(std::string_view body, const ToolSchemas&);
}
