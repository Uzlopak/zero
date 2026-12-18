#pragma once
#include "core/grammar.hpp"
#include "core/status.hpp"

#include <functional>

namespace zero {
// The GPU program constrains each selection. A JSON Schema additionally validates complete replies.
struct CliConstraint {
  std::shared_ptr<const ByteGrammar> program;
  std::function<Status(std::string_view)> validate;
  [[nodiscard]] Status finish(std::string_view text, bool stopped) const {
    if (validate) return validate(text);
    if (!stopped) return failure("GBNF reply ended before a grammar-approved stop token",ErrorCode::validation);
    return {};
  }
};
[[nodiscard]] Result<CliConstraint> load_cli_schema(const std::string& path);
}
