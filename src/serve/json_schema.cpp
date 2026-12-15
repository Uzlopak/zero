#include "serve/json_schema.hpp"

namespace zero::serve {
namespace {
struct Bytes { const char* data; size_t size; };
using Sink = void (*)(void*, const char*, size_t);
extern "C" {
SchemaProgram* zero_schema_compile(Bytes, Sink, void*);
bool zero_schema_validate(const SchemaProgram*, Bytes, Sink, void*);
void zero_schema_free(SchemaProgram*);
}
void receive(void* output, const char* data, size_t size) {
  static_cast<std::string*>(output)->assign(data, size);
}
}
void FreeSchemaProgram::operator()(SchemaProgram* program) const noexcept { zero_schema_free(program); }
Result<JsonSchema> JsonSchema::compile(std::string_view source) {
  std::string error;
  auto* program = zero_schema_compile({source.data(), source.size()}, receive, &error);
  if (!program) return failure("invalid tool schema: " + error, ErrorCode::validation);
  return JsonSchema(program);
}
Status JsonSchema::validate(std::string_view instance) const {
  std::string error;
  if (!zero_schema_validate(program_.get(), {instance.data(), instance.size()}, receive, &error))
    return failure("invalid tool arguments: " + error, ErrorCode::validation);
  return {};
}
}
