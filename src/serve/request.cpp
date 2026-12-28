#include "serve/request.hpp"
#include "serve/session_id.hpp"
#include "serve/audio.hpp"
#include "serve/advanced_request.hpp"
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

[[nodiscard]] Status parse_common(Element root, ApiRequest& request, const RequestDefaults& defaults,bool chat=true) {
  Object fields;
  if (root.get(fields)) return failure("expected a request object");
  for (const auto [key,value]:fields) if (key=="session_id") {
    std::string_view text;
    if (request.session_id || value.get(text)) return failure("session_id must be a single UUIDv4 string");
    ZERO_ASSIGN(id,parse_session_id(text));
    request.session_id=std::move(id);
  }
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
  auto& filters=request.sampling.filters;
  ZERO_CHECK(parse_advanced(root,filters));
  ZERO_ASSIGN(k,number(root,"top_k",0,UINT32_MAX));
  if (k && std::trunc(*k)!=*k) return failure("top_k must be an integer");
  if (k) filters.top_k=uint32_t(*k);
  ZERO_ASSIGN(minimum,number(root,"min_p",0,1));
  if (minimum) filters.min_p=*minimum;
  const auto report=field(root,"logprobs");
  if (!chat && report && report->is_number()) {
    ZERO_ASSIGN(count,number(root,"logprobs",0,20));
    if (std::trunc(*count)!=*count || field(root,"top_logprobs")) return failure("expected one integer logprobs count");
    filters.logprobs=true;
    filters.top_logprobs=uint32_t(*count);
  } else {
    ZERO_ASSIGN(logprobs,boolean(root,"logprobs",false));
    filters.logprobs=logprobs;
  }
  ZERO_ASSIGN(alternatives,number(root,"top_logprobs",0,20));
  if (alternatives && (!filters.logprobs || std::trunc(*alternatives)!=*alternatives))
    return failure("top_logprobs requires logprobs and an integer from 0 to 20");
  if (alternatives) filters.top_logprobs=uint32_t(*alternatives);
  if (const auto bias=field(root,"logit_bias")) {
    Object entries;
    if (bias->get(entries)) return failure("logit_bias must be an object");
    for (const auto [key,value]:entries) {
      ZERO_ASSIGN(id,parse_number<uint32_t>(key,"logit_bias token ID"));
      double adjustment;
      if (value.get(adjustment) || !(adjustment>=-100 && adjustment<=100) ||
          !filters.bias.emplace(id,float(adjustment)).second)
        return failure("logit_bias needs unique token IDs and adjustments from -100 to 100");
    }
  }
  if (const auto format = field(root, "response_format")) {
    std::string_view type;
    if (!ignore && ((*format)["type"].get(type) || (type != "text" && type != "json_schema" && type != "json_object")))
      return failure("response_format supports text, json_object and json_schema");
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

[[nodiscard]] Status message_content(Element value, std::string_view role, const RequestDefaults& defaults,
                                     ApiRequest& request, std::string& normalized) {
  auto& images = request.images;
  auto& audio = request.audio;
  size_t next_audio = audio.size();
  const auto content = field(value, "content");
  if (!content) return role == "assistant" ? Status{} : failure("message content is missing");
  if (content->is_string()) return {};
  Array parts;
  if (content->get(parts)) return failure("message content must be text or text parts");
  const size_t before=images.size();
  for (auto part : parts) {
    if (part.is_string()) continue;
    std::string_view type, text;
    const auto error = part["type"].get(type);
    if (!error && type=="image_url") {
      if (!defaults.vision) return failure("image_url requires a server started with --mmproj");
      if (role!="user" || part["image_url"]["url"].get(text) || images.size()>=max_images)
        return failure("expected up to eight user image_url parts with a url");
      ZERO_ASSIGN(data,image_data_url(text));
      images.push_back(std::move(data));
      continue;
    }
    if (!error && type=="input_audio") {
      std::string_view format;
      if (!defaults.audio || role!="user" || audio.size()>=8 ||
          part["input_audio"]["format"].get(format) || format!="wav" || part["input_audio"]["data"].get(text))
        return failure("expected up to eight user input_audio WAV parts with --asr-model");
      ZERO_ASSIGN(data,decode_media(text,http_body_limit));
      ZERO_CHECK(audio_input(data));
      audio.push_back({std::move(data),0});
      continue;
    }
    if ((error != simdjson::NO_SUCH_FIELD && (error || (type != "text" && type != "input_text"))) ||
        part["text"].get(text)) return failure("chat requests support text content parts");
  }
  if (before!=images.size() || next_audio!=audio.size()) {
    normalized="[";
    for (auto part:parts) {
      if (normalized.size()>1) normalized+=',';
      std::string_view type,text;
      if (!part["type"].get(type) && type=="image_url") normalized+=R"({"type":"image"})";
      else if (type=="input_audio") {
        normalized+=R"({"type":"text","text":)";
        if (next_audio>=audio.size()) return failure("invalid audio part count");
        audio[next_audio++].offset=normalized.size();
        normalized+=R"(""})";
      }
      else if (!part["text"].get(text)) normalized+="{\"type\":\"text\",\"text\":"+json_quote(text)+"}";
      else normalized+=simdjson::minify(part);
    }
    normalized+=']';
  }
  return {};
}

[[nodiscard]] Result<std::string> message(Element value, std::string_view role, const RequestDefaults& defaults,
                                          std::string_view suffix, ApiRequest& request, size_t base) {
  Object fields;
  if (value.get(fields)) return failure("each message must be an object");
  std::string normalized;
  const size_t first_audio=request.audio.size();
  ZERO_CHECK(message_content(value, role, defaults, request, normalized));
  std::string out = "{\"role\":" + json_quote(role == "developer" ? "system" : role);
  bool content=false;
  for (auto [key, item] : fields) {
    if (key == "role" || item.is_null()) continue;
    out += "," + json_quote(key) + ":";
    if (key=="content" && !normalized.empty()) {
      if (content) return failure("duplicate message content");
      content=true;
      for (size_t i=first_audio;i<request.audio.size();++i) request.audio[i].offset+=base+out.size();
      out+=normalized;
    }
    else if (key == "content" && !suffix.empty()) {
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

[[nodiscard]] Status parse_text_options(Element root, ApiRequest& request, const RequestDefaults& defaults) {
  ZERO_CHECK(parse_common(root,request,defaults,false));
  if (field(root,"reasoning_budget")) return failure("reasoning_budget requires chat/completions");
  ZERO_ASSIGN(continuing,boolean(root,"continue_final_message",false));
  if (continuing) return failure("continue_final_message requires chat/completions");
  if (const auto format=field(root,"response_format")) {
    std::string_view type;
    if (!(*format)["type"].get(type) && (type=="json_schema" || type=="json_object"))
      return failure("JSON Schema formatting requires chat/completions");
  }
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
  ZERO_ASSIGN(continuing,boolean(root,"continue_final_message",false));
  std::string effort;
  ZERO_ASSIGN(enabled, thinking(root, defaults.thinking && !continuing, defaults.named_effort, effort));
  request.thinking = enabled;
  ZERO_ASSIGN(controlled, boolean(root, "reasoning_control", false));
  request.reasoning_control = controlled;
  if (const auto budget=field(root,"reasoning_budget")) {
    int64_t n;
    if (budget->get(n) || n < -1 || n > UINT32_MAX) return failure("reasoning_budget must be -1 or a nonnegative token count");
    request.sampling.reasoning_budget=n;
  }
  ZERO_CHECK(prepare_constraints(body,request,defaults));
  if (continuing && (enabled || request.grammar || !request.tools_json.empty()))
    return failure("continue_final_message requires a plain answer without thinking, tools or structured output");
  std::string json = "{\"messages\":[";
  bool first = true, seen_user = false;
  size_t remaining=messages.size();
  for (auto value : messages) {
    std::string_view role, suffix;
    if (value["role"].get(role)) return failure("each message needs a role");
    if (--remaining==0 && continuing) {
      std::string_view text;
      if (first || role!="assistant" || value["content"].get(text) || text.empty() ||
          field(value,"tool_calls") || field(value,"function_call") || field(value,"reasoning_content") ||
          field(value,"reasoning") || field(value,"tool_call_id"))
        return failure("continue_final_message needs history followed by a nonempty plain assistant message");
      request.assistant_prefix=text;
      break;
    }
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
    if (!first) json += ',';
    ZERO_ASSIGN(rendered, message(value, role, defaults, suffix, request, json.size()));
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
  if(request.audio.empty() && request.constraint_reply==ApiRequest::ConstraintReply::tool) {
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
  ZERO_CHECK(parse_text_options(root,request,defaults));
  std::string_view prompt;
  if (root["prompt"].get(prompt) || prompt.empty()) return failure("prompt must be a nonempty string");
  request.prompt = prompt;
  return request;
}

Result<ApiRequest> parse_infill_request(std::string_view body, const RequestDefaults& defaults) {
  simdjson::dom::parser parser;
  Element root;
  ZERO_CHECK(parse_root(parser,body,root));
  ApiRequest request;
  ZERO_CHECK(parse_text_options(root,request,defaults));
  std::string_view prefix,suffix,prompt;
  if (root["input_prefix"].get(prefix) || root["input_suffix"].get(suffix))
    return failure("input_prefix and input_suffix must be strings");
  if (const auto text=field(root,"prompt");text && text->get(prompt)) return failure("prompt must be a string");
  if (const auto extra=field(root,"input_extra")) {
    Array files;
    if (extra->get(files) || files.size()) return failure("input_extra is unsupported",ErrorCode::unsupported);
  }
  if (const auto predict=field(root,"n_predict")) {
    int64_t n;
    if (field(root,"max_tokens") || field(root,"max_completion_tokens"))
      return failure("use only one infill token limit");
    if (predict->get(n) || n < -1 || n==0 || n>UINT32_MAX)
      return failure("n_predict must be -1 or a positive token count");
    request.sampling.max_tokens=n==-1?0:uint32_t(n);
  }
  request.input_prefix=prefix;
  request.input_suffix=suffix;
  request.prompt=prompt;
  for (const auto* marker:{"<|fim_prefix|>","<|fim_suffix|>","<|fim_middle|>","<|fim_pad|>","<|endoftext|>"})
    request.stop.emplace_back(marker);
  return request;
}
}
