#pragma once
#include "core/status.hpp"

#include <memory>
#include <string_view>

namespace zero::serve {
struct SchemaProgram;
struct FreeSchemaProgram {
  void operator()(SchemaProgram*) const noexcept;
};

// Compiled once per tool definition; only completed arguments are checked here.
class JsonSchema {
 public:
  [[nodiscard]] static Result<JsonSchema> compile(std::string_view schema);
  [[nodiscard]] Status validate(std::string_view instance) const;
 private:
  explicit JsonSchema(SchemaProgram* program) : program_(program, FreeSchemaProgram{}) {}
  std::shared_ptr<SchemaProgram> program_;
};
}
