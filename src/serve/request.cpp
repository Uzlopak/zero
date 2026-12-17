#include "serve/request.hpp"
#include "serve/constrained_history.hpp"
#include "serve/json.hpp"
#include "serve/tool_schema.hpp"
#include "serve/constraints.hpp"

#include <algorithm>
#include <cmath>
#include <limits>
#include <simdjson.h>

namespace zero::serve {
namespace {
using Element = simdjson::dom::element;
using Object = simdjson::dom::object;
using Array = simdjson::dom::array;

// A field that is present and not null.
std::optional<Element> field(Element object, std::string_view key) {
  Element value;
  if (object[key].get(value) || value.is_null()) return {};
  return value;
}

[[nodiscard]] Result<std::optional<double>> number(Element root, std::string_view key,
    double low = std::numeric_limits<double>::lowest(), double high = std::numeric_limits<double>::max()) {
  const auto value = field(root, key);
  if (!value) return std::optional<double>{};
  double parsed = 0;
  if (value->get(parsed) || !std::isfinite(parsed) || parsed < low || parsed > high)
    return failure(std::string(key) + " is out of range");
  return std::optional<double>{parsed};
}

[[nodiscard]] Result<bool> boolean(Element root, std::string_view key, bool fallback) {
  const auto value = field(root, key);
  if (!value) return fallback;
  bool parsed = false;
  if (value->get(parsed)) return failure(std::string(key) + " must be a boolean");
  return parsed;
}

[[nodiscard]] Status parse_common(Element root, ApiRequest& request, const RequestDefaults& defaults) {
  request.sampling = defaults.sampling;
  ZERO_ASSIGN(temperature, number(root, "temperature", 0, 2));
  if (temperature) request.sampling.temperature = *temperature;
  ZERO_ASSIGN(top_p, number(root, "top_p", 0, 1));
  if (top_p && *top_p == 0) return failure("top_p must be positive");
  if (top_p) request.sampling.top_p = *top_p;
  const auto& base = defaults.sampling.penalties;
  ZERO_ASSIGN(repeat, number(root, "repeat_penalty"));
  ZERO_ASSIGN(window, number(root, "repeat_last_n"));
  ZERO_ASSIGN(presence, number(root, "presence_penalty"));
  ZERO_ASSIGN(frequency, number(root, "frequency_penalty"));
  ZERO_ASSIGN(penalties, PenaltyParams::create(repeat.value_or(base.repeat_penalty), window.value_or(base.repeat_last_n),
      presence.value_or(base.presence_penalty), frequency.value_or(base.frequency_penalty)));
  request.sampling.penalties = penalties;
  for (const std::string_view key : {"max_tokens", "max_completion_tokens"}) {
    ZERO_ASSIGN(limit, number(root, key, key == "max_tokens" ? -1 : 1, double(UINT32_MAX)));
    if (limit) {
      if (*limit == -1) { request.sampling.max_tokens = 0; continue; }
      if (*limit == 0) return failure("max_tokens is out of range");
      if(std::trunc(*limit)!=*limit)return failure(std::string(key)+" must be an integer");
      request.sampling.max_tokens = uint32_t(*limit);
    }
  }
  if (const auto seed = field(root, "seed")) {
    int64_t value = 0;
    if (seed->get(value)) return failure("seed must be an integer");
    request.seed = uint64_t(value);
  }
  // Options that would change the reply must not be ignored silently, unless the server was asked to.
  const bool ignore = defaults.ignore_unsupported;
  if (const auto n = number(root, "n", 1, 1); !n) return std::unexpected(n.error());
  ZERO_ASSIGN(logprobs, boolean(root, "logprobs", false));
  if (logprobs && !ignore) return failure("logprobs is not supported");
  if (const auto bias = field(root, "logit_bias")) {
    Object entries;
    if (!ignore && (bias->get(entries) || entries.size())) return failure("logit_bias is not supported");
  }
  if (const auto format = field(root, "response_format")) {
    std::string_view type;
    if (!ignore && ((*format)["type"].get(type) || (type != "text" && type != "json_schema")))
      return failure("response_format supports text and json_schema");
  }
  if (const auto stop = field(root, "stop")) {
    std::string_view one;
    Array many;
    if (!stop->get(one)) request.stop.emplace_back(one);
    else if (!stop->get(many) && many.size() <= 4) {
      for (auto item : many) {
        if (item.get(one)) return failure("stop must hold strings");
        request.stop.emplace_back(one);
      }
    } else return failure("stop must be a string or up to four strings");
    if (std::ranges::any_of(request.stop, [](const auto& s) { return s.empty(); }))
      return failure("stop strings must not be empty");
  }
  ZERO_ASSIGN(stream, boolean(root, "stream", false));
  request.stream = stream;
  ZERO_ASSIGN(progress, boolean(root, "return_progress", false));
  request.return_progress = stream && progress;
  if (const auto options = field(root, "stream_options")) {
    ZERO_ASSIGN(usage, boolean(*options, "include_usage", false));
    request.include_usage = usage;
  }
  std::string_view model;
  if (!root["model"].get(model)) request.model = model;
  return {};
}

// OpenAI sends tool-call arguments as a JSON string; templates expect an object.
[[nodiscard]] Result<std::string> tool_calls(Element calls) {
  Array list;
  if (calls.get(list)) return failure("tool_calls must be an array");
  std::string out = "[";
  for (auto call : list) {
    std::string_view name, id, text;
    Element function, arguments;
    if (call["function"].get(function) || function["name"].get(name)) return failure("a tool call needs a function name");
    std::string object = "{}";
    if (!function["arguments"].get(arguments)) {
      simdjson::dom::parser parser;
      Object parsed;
      if (!arguments.get(text)) {
        if (!text.empty()) {
          if (parser.parse(text.data(), text.size()).get(parsed))
            return failure("tool-call arguments must be a JSON object");
          object = simdjson::minify(parsed);
        }
      } else if (arguments.get(parsed)) return failure("tool-call arguments must be a JSON object");
      else object = simdjson::minify(parsed);
    }
    if (out.size() > 1) out += ',';
    out += "{";
    if (!call["id"].get(id)) out += "\"id\":" + json_quote(id) + ",";
    out += "\"type\":\"function\",\"function\":{\"name\":" + json_quote(name) + ",\"arguments\":" + object + "}}";
  }
  return out + "]";
}

[[nodiscard]] Status message_content(Element value, std::string_view role) {
  const auto content = field(value, "content");
  if (!content) return role == "assistant" ? Status{} : failure("message content is missing");
  if (content->is_string()) return {};
  Array parts;
  if (content->get(parts)) return failure("message content must be text or text parts");
  for (auto part : parts) {
    if (part.is_string()) continue;
    std::string_view type, text;
    const auto error = part["type"].get(type);
    if ((error != simdjson::NO_SUCH_FIELD && (error || (type != "text" && type != "input_text"))) ||
        part["text"].get(text)) return failure("chat requests support text content parts");
  }
  return {};
}

[[nodiscard]] Result<std::string> message(Element value, std::string_view role, const RequestDefaults& defaults,
                                          std::string_view suffix) {
  Object fields;
  if (value.get(fields)) return failure("each message must be an object");
  ZERO_CHECK(message_content(value, role));
  std::string out = "{\"role\":" + json_quote(role == "developer" ? "system" : role);
  bool content=false;
  for (auto [key, item] : fields) {
    if (key == "role" || item.is_null()) continue;
    out += "," + json_quote(key) + ":";
    if (key == "content" && !suffix.empty()) {
      content=true;
      std::string_view text;
      if (!item.get(text)) out+=json_quote(std::string(text)+"\n\n"+std::string(suffix));
      else if (item.is_array()) {
        std::string parts=simdjson::minify(item); parts.pop_back();
        if (parts.size()>1) parts+=',';
        out+=parts+"{\"type\":\"text\",\"text\":"+json_quote("\n\n"+std::string(suffix))+"}]";
      } else return failure("system content must be text or text parts");
    } else if (key == "tool_calls") {
      ZERO_ASSIGN(calls, tool_calls(item));
      out += calls;
    } else out += simdjson::minify(item);
  }
  if (!suffix.empty() && !content) out+=",\"content\":"+json_quote(suffix);
  if (role == "assistant" && !field(value, "content") && defaults.fill_empty_assistant) out += ",\"content\":\"\"";
  return out + "}";
}

// The effort as a name for templates that take one: the nearest of xhigh, high, low and off.
std::string effort_name(std::string_view given, double value) {
  if (given == "none" || given == "off") return "off";
  if (given == "minimal" || given == "low") return "low";
  if (given == "medium" || given == "high") return "high";
  if (given == "xhigh") return "xhigh";
  return value <= 0 ? "off" : value <= 0.3 ? "low" : value <= 0.7 ? "high" : "xhigh";
}

[[nodiscard]] Result<bool> thinking(Element root, bool fallback, bool named, std::string& effort) {
  bool enabled = fallback;
  effort = named ? (fallback ? "high" : "off") : (fallback ? "0.5" : "0");
  std::string given;
  if (const auto level = field(root, "reasoning_effort")) {
    std::string_view name;
    double value = 0;
    if (!level->get(name)) {
      given = name;
      if (name == "none" || (named && name == "off")) value = 0;
      else if (named && name == "xhigh") value = 1;
      else if (name == "minimal") value = 0.1;
      else if (name == "low") value = 0.2;
      else if (name == "medium") value = 0.5;
      else if (name == "high") value = 0.9;
      else return failure("unknown reasoning_effort");
    } else if (level->get(value) || value < 0 || value > 1) return failure("unknown reasoning_effort");
    enabled = value > 0;
    effort = named ? effort_name(given, value) : std::to_string(value);
  }
  ZERO_ASSIGN(direct, boolean(root, "enable_thinking", enabled));
  enabled = direct;
  if (const auto kwargs = field(root, "chat_template_kwargs")) {
    ZERO_ASSIGN(nested, boolean(*kwargs, "enable_thinking", enabled));
    enabled = nested;
  }
  if (!enabled) effort = named ? "off" : "0";
  else if (named && effort == "off") effort = "high";  // thinking was asked for directly
  return enabled;
}

[[nodiscard]] Status parse_root(simdjson::dom::parser& parser, std::string_view body, Element& root) {
  if (parser.parse(body.data(), body.size()).get(root) || !root.is_object())
    return failure("the request body must be a JSON object");
  return {};
}
}

Result<ApiRequest> parse_chat_request(std::string_view body, const RequestDefaults& defaults) {
  simdjson::dom::parser parser;
  Element root;
  ZERO_CHECK(parse_root(parser, body, root));
  ApiRequest request;
  ZERO_CHECK(parse_common(root, request, defaults));
  Array messages;
  if (root["messages"].get(messages) || !messages.size()) return failure("messages must be a nonempty array");
  ZERO_ASSIGN(parallel, boolean(root, "parallel_tool_calls", true));
  request.parallel_tool_calls = parallel;
  std::string effort;
  ZERO_ASSIGN(enabled, thinking(root, defaults.thinking, defaults.named_effort, effort));
  request.thinking = enabled;
  ZERO_CHECK(prepare_constraints(body,request,defaults));
  std::string json = "{\"messages\":[";
  bool first = true, seen_user = false;
  for (auto value : messages) {
    std::string_view role, suffix;
    if (value["role"].get(role)) return failure("each message needs a role");
    if (first && !request.format_instruction.empty()) {
      if (role=="system" || role=="developer") suffix=request.format_instruction;
      else { json+="{\"role\":\"system\",\"content\":"+json_quote(request.format_instruction)+"}"; first=false; }
    }
    // OpenCode can send the checkpoint and the new task as consecutive user messages.
    // Keep this boundary in the same place when the client appends calls and results.
    if (role=="user") {
      if (seen_user && !request.followup_instruction.empty())
        json+=",{\"role\":\"system\",\"content\":"+json_quote(request.followup_instruction)+"}";
      seen_user=true;
    }
    ZERO_ASSIGN(rendered, message(value, role, defaults, suffix));
    if (!first) json += ',';
    first = false;
    json += rendered;
  }
  json += "]";
  // Constrained calls use the JSON envelope described in the system message;
  // native template tool instructions would ask for the model's XML format.
  if (!request.tools_json.empty() && request.constraint_reply!=ApiRequest::ConstraintReply::tool)
    json+=",\"tools\":"+request.tools_json;
  json += ",\"add_generation_prompt\":true,\"enable_thinking\":";
  json += enabled ? "true" : "false";
  request.template_json = json + ",\"reasoning_effort\":" + (defaults.named_effort ? json_quote(effort) : effort) + "}";
  if(request.constraint_reply==ApiRequest::ConstraintReply::tool) {
    ZERO_ASSIGN(history,constrained_tool_history(request.template_json,!request.constraint_content_json));
    request.template_json=std::move(history);
  }
  return request;
}

Result<ApiRequest> parse_completion_request(std::string_view body, const RequestDefaults& defaults) {
  simdjson::dom::parser parser;
  Element root;
  ZERO_CHECK(parse_root(parser, body, root));
  ApiRequest request;
  ZERO_CHECK(parse_common(root, request, defaults));
  if (const auto format=field(root,"response_format")) {
    std::string_view type;
    if (!(*format)["type"].get(type) && type=="json_schema") return failure("JSON Schema formatting requires chat/completions");
  }
  std::string_view prompt;
  if (root["prompt"].get(prompt) || prompt.empty()) return failure("prompt must be a nonempty string");
  request.prompt = prompt;
  return request;
}
}
