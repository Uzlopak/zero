#include "serve/json_document.hpp"

namespace zero::serve {
namespace {
struct Bytes { const char* data; size_t size; };
using Sink = void (*)(void*, const char*, size_t);
extern "C" {
JsonTree* zero_schema_json_parse(Bytes, Sink, void*);
int32_t zero_schema_json_member(const JsonTree*, Bytes, Sink, void*);
void zero_schema_json_free(JsonTree*);
}
void receive(void* output,const char* data,size_t size) { static_cast<std::string*>(output)->assign(data,size); }
}
void FreeJsonTree::operator()(JsonTree* tree) const noexcept { zero_schema_json_free(tree); }
Result<JsonDocument> JsonDocument::parse(std::string_view source) {
  std::string error;
  auto* tree=zero_schema_json_parse({source.data(),source.size()},receive,&error);
  if (!tree) return failure("invalid JSON: "+error,ErrorCode::validation);
  return JsonDocument(tree);
}
Result<std::optional<std::string>> JsonDocument::member(std::string_view pointer) const {
  std::string text;
  const int32_t result=zero_schema_json_member(tree_.get(),{pointer.data(),pointer.size()},receive,&text);
  if (result<0) return failure("invalid JSON lookup: "+text,ErrorCode::validation);
  if (!result) return std::optional<std::string>{};
  return std::optional<std::string>{std::move(text)};
}
}
