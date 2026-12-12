#include "serve/serve_request.hpp"
#include "serve/serve_json.hpp"

#include <algorithm>
#include <cmath>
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

[[nodiscard]] Result<std::optional<double>> number(Element root, std::string_view key, double low, double high) {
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
  for (const std::string_view key : {"max_tokens", "max_completion_tokens"}) {
    ZERO_ASSIGN(limit, number(root, key, 1, double(UINT32_MAX)));
    if (limit) request.sampling.max_tokens = uint32_t(*limit);
  }
  if (const auto seed = field(root, "seed")) {
    int64_t value = 0;
    if (seed->get(value)) return failure("seed must be an integer");
    request.seed = uint64_t(value);
  }
  // Options that would change the reply must not be ignored silently, unless the server was asked to.
  const bool ignore = defaults.ignore_unsupported;
  if (const auto n = number(root, "n", 1, 1); !n) return std::unexpected(n.error());
  for (const std::string_view key : {"presence_penalty", "frequency_penalty"}) {
    if (const auto penalty = number(root, key, ignore ? -2 : 0, ignore ? 2 : 0); !penalty) return std::unexpected(penalty.error());
  }
  ZERO_ASSIGN(logprobs, boolean(root, "logprobs", false));
  if (logprobs && !ignore) return failure("logprobs is not supported");
  if (const auto bias = field(root, "logit_bias")) {
    Object entries;
    if (!ignore && (bias->get(entries) || entries.size())) return failure("logit_bias is not supported");
  }
  if (const auto format = field(root, "response_format")) {
    std::string_view type;
    if (!ignore && ((*format)["type"].get(type) || type != "text")) return failure("only the text response_format is supported");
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

[[nodiscard]] Result<std::string> message(Element value, const RequestDefaults& defaults) {
  Object fields;
  std::string_view role;
  if (value.get(fields) || value["role"].get(role)) return failure("each message needs a role");
  std::string out = "{\"role\":" + json_quote(role == "developer" ? "system" : role);
  for (auto [key, item] : fields) {
    if (key == "role" || item.is_null()) continue;
    out += "," + json_quote(key) + ":";
    if (key == "tool_calls") {
      ZERO_ASSIGN(calls, tool_calls(item));
      out += calls;
    } else out += simdjson::minify(item);
  }
  if (role == "assistant" && !field(value, "content") && defaults.fill_empty_assistant) out += ",\"content\":\"\"";
  return out + "}";
}

void collect_schemas(Array tools, ToolSchemas& schemas) {
  for (auto tool : tools) {
    Element function;
    if (tool["function"].get(function)) function = tool;
    std::string_view name;
    Object properties;
    if (function["name"].get(name)) continue;
    auto& types = schemas[std::string(name)];
    if (function["parameters"]["properties"].get(properties)) continue;
    for (auto [key, schema] : properties) {
      std::string_view type;
      if (!schema["type"].get(type)) types[std::string(key)] = type;
    }
  }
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
      if (name == "none") value = 0;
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
  std::string json = "{\"messages\":[";
  bool first = true;
  for (auto value : messages) {
    ZERO_ASSIGN(rendered, message(value, defaults));
    if (!first) json += ',';
    first = false;
    json += rendered;
  }
  json += "]";

  std::string_view choice = "auto";
  if (const auto value = field(root, "tool_choice"))
    if (value->get(choice) || (choice != "auto" && choice != "none")) {
      if (!defaults.ignore_unsupported) return failure("tool_choice supports auto and none");
      choice = "auto";  // required and named functions cannot be forced: the model decides
    }
  if (const auto tools = field(root, "tools")) {
    Array list;
    if (tools->get(list)) return failure("tools must be an array");
    if (list.size() && choice != "none") {
      json += ",\"tools\":" + simdjson::minify(list);
      collect_schemas(list, request.schemas);
    }
  }
  std::string effort;
  ZERO_ASSIGN(enabled, thinking(root, defaults.thinking, defaults.named_effort, effort));
  request.thinking = enabled;
  json += ",\"add_generation_prompt\":true,\"enable_thinking\":";
  json += enabled ? "true" : "false";
  request.template_json = json + ",\"reasoning_effort\":" + (defaults.named_effort ? json_quote(effort) : effort) + "}";
  return request;
}

Result<ApiRequest> parse_completion_request(std::string_view body, const RequestDefaults& defaults) {
  simdjson::dom::parser parser;
  Element root;
  ZERO_CHECK(parse_root(parser, body, root));
  ApiRequest request;
  ZERO_CHECK(parse_common(root, request, defaults));
  std::string_view prompt;
  if (root["prompt"].get(prompt) || prompt.empty()) return failure("prompt must be a nonempty string");
  request.prompt = prompt;
  return request;
}
}
