#pragma once
#include "serve/request.hpp"

#include <optional>

namespace zero::serve {
struct ToolCall;
[[nodiscard]] Status collect_tool_schemas(std::string_view tools, ToolSchemas&, ToolValidators&);
[[nodiscard]] Status validate_tool_call(const ToolCall&, const ToolValidators&);
struct ToolGrammar {
  std::string schema;  // the {"name", "parameters"} alternatives and the answer
  ByteGrammar grammar;
};
// The GPU grammar of one call to an offered tool (`named`, if not empty, only that one) or of `answer`, the schema of a
// final answer (empty: a call is required). Best effort, for a constraint the client did not ask for: a tool the grammar
// cannot express takes any object, to be checked when the call is complete, and nullopt means the tools as a whole are
// beyond it.
[[nodiscard]] Result<std::optional<ToolGrammar>> compile_tool_grammar(const ToolValidators&, std::string_view named,
    std::string_view answer, bool thinking, bool best_effort);
}
