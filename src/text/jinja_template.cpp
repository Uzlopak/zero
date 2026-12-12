#include "text/jinja_template.hpp"
#include "text/jinja_template_time.hpp"
#include "text/tokenizer.hpp"

#include "text/jinja_template_input.hpp"

#include <bit>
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

Result<std::vector<int32_t>> JinjaTemplate::encode(const Tokenizer& tokenizer, std::string_view user,
    std::optional<std::string_view> system, bool first, double effort) const {
  std::vector<JinjaMessage> messages;
  if (first && system) messages.push_back({"system", std::string(*system), {}});
  messages.push_back({"user", std::string(user), {}});
  return encode_messages(tokenizer, messages, effort);
}

Result<std::vector<int32_t>> JinjaTemplate::encode_messages(const Tokenizer& tokenizer,
    std::span<const JinjaMessage> messages, double effort) const {
  if (!std::isfinite(effort) || effort < 0 || effort > 0.99)
    return failure("Inkling reasoning effort must be in [0, 0.99]");
  std::vector<JinjaNode> nodes{{'{', 2}};
  const auto string = [&](std::string_view value, bool text = false) { nodes.push_back({'"', text, value.data(), value.size()}); };
  string("messages");
  nodes.push_back({'[', messages.size()});
  for (const auto& m : messages) {
    nodes.push_back({'{', m.reasoning.empty() ? 2u : 3u});
    string("role"); string(m.role);
    string("content"); string(m.content, true);
    if (!m.reasoning.empty()) { string("reasoning_content"); string(m.reasoning, true); }
  }
  string("reasoning_effort");
  nodes.push_back({'d', std::bit_cast<uint64_t>(effort)});
  ChatRequest request;
  ZERO_CHECK(render_jinja_input(env_.get(), tokenizer, nodes, request));
  return std::move(request.tokens);
}
}
