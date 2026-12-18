#include "cli/schema.hpp"
#include "core/file_read.hpp"
#include "serve/grammar.hpp"
#include "serve/json_schema.hpp"

#include <fstream>

namespace zero {
Result<CliConstraint> load_cli_schema(const std::string& path) {
  if (path.empty()) return CliConstraint{};
  const std::string label="--json-schema-file "+path;
  std::ifstream input(path,std::ios::binary);
  if (!input) return failure("cannot open "+label,ErrorCode::io);
  ZERO_ASSIGN(source,read_text(input,label));
  auto compiled=serve::compile_grammar(source);
  if (!compiled) return failure(label+": "+compiled.error().message,compiled.error().code);
  auto validator=serve::JsonSchema::compile(source);
  if (!validator) return failure(label+": "+validator.error().message,validator.error().code);
  return CliConstraint{std::make_shared<const ByteGrammar>(std::move(*compiled)),
      [schema=std::move(*validator)](std::string_view text)->Status {
        if (!schema.validate(text))
          return failure("incomplete or invalid JSON response for --json-schema-file",ErrorCode::validation);
        return {};
      }};
}
}
