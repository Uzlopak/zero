#include "model_cli.hpp"
#include "jinja_template_arguments.hpp"
#include "tokenizer.hpp"

#include <simdjson.h>

namespace zero::model_cli_detail {
Result<ChatRequest> InklingChat::request(std::string_view json) const {
  ZERO_ASSIGN(request, apply_template(json));
  // Inkling selects text, thinking, or a named tool after its model-role token.
  const auto& ids = request.tokens;
  const bool open_role = !ids.empty() && ids.back() == model_;
  if (ids.size() >= 2 && ids[ids.size() - 2] == model_ &&
      (ids.back() == text_ || ids.back() == tokenizer_.special_id("<|content_thinking|>")))
    request.open_channel = ids.back();
  if (!open_role && !request.open_channel) {
    request.tokens.push_back(model_);
    if (request.assistant_masks) request.assistant_masks->push_back(0);
  }
  return request;
}

namespace {
struct ToolCall { std::string name, arguments; };

[[nodiscard]] Result<ToolCall> parse_call(std::string_view header, const std::string& payload,
                                          const ChatRequest& request) {
  simdjson::dom::parser parser;
  simdjson::dom::object envelope, arguments;
  if (parser.parse(payload).get(envelope)) return failure("invalid generated tool-call JSON");
  std::string_view name;
  if (envelope.size() != 2 || envelope["name"].get(name) || envelope["args"].get(arguments))
    return failure("generated tool call requires a name and an args object");
  if (name != header || !request.tool_names.contains(std::string(name)))
    return failure("mismatched or undeclared generated tool name");
  ZERO_CHECK(validate_jinja_arguments(arguments));
  return ToolCall{std::string(name), simdjson::minify(arguments)};
}
}

// Parse channel boundaries by token ID. Bytes in an ordinary JSON argument
// can spell a delimiter without closing a call.
Result<std::string> InklingChat::reply(const ChatRequest& request, std::span<const int32_t> ids) const {
  const auto thinking = tokenizer_.special_id("<|content_thinking|>");
  const auto invoke = tokenizer_.special_id("<|content_invoke_tool_json|>");
  std::vector<int32_t> continued;
  if (request.open_channel) {
    continued.push_back(*request.open_channel);
    continued.insert(continued.end(), ids.begin(), ids.end());
    ids = continued;
  }
  std::string content, reasoning;
  std::vector<ToolCall> calls;
  bool first = true;
  while (!ids.empty()) {
    if (ids.front() == model_) ids = ids.subspan(1);
    else if (!first) return failure("missing assistant segment header");
    first = false;
    size_t i = 0;
    while (i < ids.size() && !tokenizer_.is_special(ids[i])) ++i;
    if (i == ids.size() || (ids[i] != text_ && ids[i] != thinking && ids[i] != invoke))
      return failure("missing assistant content channel");
    ZERO_ASSIGN(name, tokenizer_.decode(ids.first(i)));
    const auto channel = ids[i];
    ids = ids.subspan(i + 1);
    size_t n = 0;
    while (n < ids.size() && ids[n] != end_) {
      if (tokenizer_.is_special(ids[n]))
        return failure("unexpected channel inside assistant content");
      ++n;
    }
    const bool closed = n < ids.size();
    ZERO_ASSIGN(payload, tokenizer_.decode(ids.first(n)));
    ids = ids.subspan(n + size_t(closed));
    if (!simdjson::validate_utf8(payload)) return failure("invalid UTF-8 in assistant response");
    if (channel == invoke) {
      if (!closed) return failure("incomplete generated tool call");
      ZERO_ASSIGN(call, parse_call(name, payload, request));
      calls.push_back(std::move(call));
    } else {
      if (!name.empty()) return failure("unexpected name on an assistant text channel");
      (channel == text_ ? content : reasoning).append(payload);
    }
  }

  simdjson::builder::string_builder json;
  json.start_object();
  json.append_key_value("role", "assistant");
  json.append_comma();
  json.append_key_value("content", content);
  if (!reasoning.empty()) {
    json.append_comma();
    json.append_key_value("reasoning_content", reasoning);
  }
  if (!calls.empty()) {
    json.append_raw(",\"tool_calls\":[");
    size_t next = 1;
    for (const auto& call : calls) {
      if (&call != &calls.front()) json.append_comma();
      std::string id;
      do { id = "call_" + std::to_string(next++); } while (request.call_ids.contains(id));
      json.start_object();
      json.append_key_value("id", id);
      json.append_raw(",\"type\":\"function\",\"function\":{");
      json.append_key_value("name", call.name);
      json.append_raw(",\"arguments\":");
      json.append_raw(call.arguments);
      json.end_object();
      json.end_object();
    }
    json.end_array();
  }
  json.end_object();
  std::string_view view;
  if (json.view().get(view)) return failure("could not serialize assistant message");
  return std::string(view);
}
}
