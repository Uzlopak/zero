#include "jinja_template.hpp"
#include "jinja_template_time.hpp"
#include "tokenizer.hpp"

#include <cmath>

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
bool zero_jinja_render(const JinjaEnvironment* env, Bytes user, Bytes system, bool has_system,
                       bool first, double effort, Sink sink, void* output);
void zero_jinja_free(JinjaEnvironment* env);
}

void receive(void* output, const char* bytes, size_t size) {
  static_cast<std::string*>(output)->assign(bytes, size);
}

[[nodiscard]] Status append_text(const Tokenizer& tokenizer, std::string_view text,
                                 std::vector<int32_t>& ids) {
  std::string literal;
  auto escape = text.find('\0');
  if (escape != text.npos) {
    literal.reserve(text.size());
    while (escape != text.npos) {
      literal.append(text.substr(0, escape));
      text.remove_prefix(escape + 1);
      unsigned byte{};
      if (text.size() < 2) return failure("truncated chat literal escape");
      const auto [end, error] = std::from_chars(text.data(), text.data() + 2, byte, 16);
      if (error != std::errc{} || end != text.data() + 2) return failure("invalid chat literal escape");
      literal.push_back(static_cast<char>(byte));
      text.remove_prefix(2);
      escape = text.find('\0');
    }
    literal.append(text);
    text = literal;
  }
  ZERO_ASSIGN(encoded, tokenizer.encode(text));
  ids.insert(ids.end(), encoded.begin(), encoded.end());
  return {};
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

Result<std::vector<int32_t>> JinjaTemplate::encode(const Tokenizer& tokenizer, std::string_view user,
    std::optional<std::string_view> system, bool first, double effort) const {
  if (!std::isfinite(effort) || effort < 0 || effort > 0.99)
    return failure("Inkling reasoning effort must be in [0, 0.99]");
  std::string rendered;
  if (!zero_jinja_render(env_.get(), Bytes(user), Bytes(system.value_or("")), system.has_value(),
                         first, effort, receive, &rendered))
    return failure("GGUF chat template: " + rendered, ErrorCode::validation);

  // The renderer protects literal control spellings from messages. Only complete
  // delimiters emitted by the template are converted to special vocabulary IDs.
  std::vector<int32_t> ids;
  std::string_view rest = rendered;
  size_t scan = 0;
  while ((scan = rest.find("<|", scan)) != rest.npos) {
    const auto close = rest.find("|>", scan + 2);
    if (close == rest.npos) break;
    const auto control = tokenizer.special_id(rest.substr(scan, close + 2 - scan));
    if (!control) { scan += 2; continue; }
    ZERO_CHECK(append_text(tokenizer, rest.substr(0, scan), ids));
    ids.push_back(*control);
    rest.remove_prefix(close + 2);
    scan = 0;
  }
  ZERO_CHECK(append_text(tokenizer, rest, ids));
  return ids;
}
}
