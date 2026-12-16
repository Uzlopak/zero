#include "text/jinja.hpp"
#include "text/jinja_time.hpp"

namespace zero {
namespace {
struct Bytes {
  const char* data;
  size_t size;
  explicit Bytes(std::string_view text) : data(text.data()), size(text.size()) {}
};
using Sink = void (*)(void*, const char*, size_t);
extern "C" {
JinjaEnvironment* zero_jinja_compile(Bytes source, Bytes directory, const Bytes* globals, size_t count,
                                    Sink sink, void* output);
void zero_jinja_free(JinjaEnvironment* env);
}

void receive(void* output, const char* bytes, size_t size) {
  static_cast<std::string*>(output)->assign(bytes, size);
}

}

void FreeJinjaEnvironment::operator()(JinjaEnvironment* env) const noexcept { zero_jinja_free(env); }

extern "C" bool zero_jinja_strftime_now(Bytes format, Sink sink, void* output) {
  const auto result = jinja_strftime_now({format.data, format.size});
  const auto& text = result ? *result : result.error().message;
  sink(output, text.data(), text.size());
  return result.has_value();
}

Result<JinjaTemplate> JinjaTemplate::compile(std::string_view source, std::string_view directory,
    std::span<const std::pair<std::string_view, std::string_view>> special_tokens) {
  std::string error;
  std::vector<Bytes> globals;
  for (const auto& [name, value] : special_tokens) {
    globals.emplace_back(name);
    globals.emplace_back(value);
  }
  auto* env = zero_jinja_compile(Bytes(source), Bytes(directory), globals.data(), globals.size(), receive, &error);
  if (!env) return failure("GGUF chat template: " + error, ErrorCode::validation);
  return JinjaTemplate(env);
}
}  // namespace zero
