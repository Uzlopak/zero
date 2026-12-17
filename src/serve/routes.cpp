#include "serve/api.hpp"
#include "serve/json.hpp"

#include <charconv>
#include <format>
#include <simdjson.h>

namespace zero::serve {
namespace {
bool loopback_host(std::string_view host) {
  const size_t end = host.starts_with("[::1]") ? 5 : host.find(':');
  const auto name = host.substr(0, end);
  if (name != "localhost" && name != "127.0.0.1" && name != "[::1]") return false;
  if (end == host.npos || end == host.size()) return true;
  if (host[end] != ':') return false;
  uint16_t port = 0;
  const auto last = host.data() + host.size();
  const auto parsed = std::from_chars(host.data() + end + 1, last, port);
  return parsed.ec == std::errc{} && parsed.ptr == last;
}
// The supplied value sets the running time, so it says nothing about the secret, which is not empty.
bool same_secret(std::string_view supplied, std::string_view secret) {
  unsigned difference = supplied.size() != secret.size();
  for (size_t i = 0; i < supplied.size(); ++i) difference |= unsigned(supplied[i] != secret[i % secret.size()]);
  return !difference;
}
// application/json, with or without parameters.
bool json_content(std::string_view type) {
  constexpr std::string_view json = "application/json";
  return type.starts_with(json) && (type.size() == json.size() || type[json.size()] == ';' || type[json.size()] == ' ');
}
}

void ServeApi::handle(const HttpCall& call, Responder& out) {
  // Apply Host validation before public assets as well as protected API routes.
  if (options_.local_only && !loopback_host(call.host)) return reject(out, 403, "unexpected Host header");
  const bool chat = call.path == "/v1/chat/completions", text = call.path == "/v1/completions";
  const bool health = call.path == "/health", models = call.path == "/v1/models", props = call.path == "/props", metrics = call.path == "/metrics";
  const bool tokens = call.path == "/tokenize", slots = call.path == "/slots", queue = call.path == "/queue";
  const bool requests = call.path == "/requests", activity = call.path == "/experts";
  const bool tools = call.path == "/tools", lookup = call.path == "/v1/streams/lookup";
  if (!chat && !text && !health && !models && !props && !metrics && !tokens && !activity && !requests && !slots && !queue && !tools && !lookup) {
    if (call.method == "GET" && out.asset(call.path)) return;
    return reject(out, 404, "unknown route");
  }
  if (call.method != (chat || text || tokens || lookup ? "POST" : "GET")) return reject(out, 405, "method not allowed");
  if (health) {
    out.send(200, "application/json", "{\"status\":\"ok\"}");
    return;
  }
  if (!options_.api_key.empty() && !same_secret(call.authorization, "Bearer " + options_.api_key))
    return reject(out, 401, "missing or wrong API key", "invalid_api_key");
  if (activity) return experts(out);
  if (requests) {
    out.send(200, "application/json", metrics_.requests_json());
    return;
  }
  if (tools) {
    out.send(200, "application/json", "[]");
    return;
  }
  if (metrics) {
    auto body=metrics_.render(engine_.model_id,engine_.context,read_device_stats(),engine_.expert_loads.get());
    const auto joint=slots_.joint_stats();
    body+="# HELP zero_joint_batches_total Shared target passes across sequences.\n# TYPE zero_joint_batches_total counter\nzero_joint_batches_total "+std::to_string(joint.batches)+
      "\n# HELP zero_joint_sequences_total Sequence steps in shared target passes.\n# TYPE zero_joint_sequences_total counter\nzero_joint_sequences_total "+std::to_string(joint.sequences)+"\n";
    out.send(200,"text/plain; version=0.0.4",body);
    return;
  }
  if (slots || queue) {
    out.send(200, "application/json", queue ? slots_.queue_json() : slots_.slots_json());
    return;
  }
  if (props || models) return metadata(props, out);
  if (!json_content(call.content_type))
    return reject(out, 415, "Content-Type must be application/json");
  if (lookup) {
    simdjson::dom::parser parser;
    simdjson::dom::array ids;
    if (parser.parse(call.body)["conversation_ids"].get(ids))
      return reject(out, 400, "conversation_ids must be an array");
    for (auto id : ids)
      if (!id.is_string()) return reject(out, 400, "conversation_ids must contain strings");
    // Disconnected requests are cancelled, so there is never a session to resume.
    out.send(200, "application/json", "[]");
    return;
  }
  if (tokens) return tokenize(call, out);
  complete(call, out, chat);
}

void ServeApi::tokenize(const HttpCall& call, Responder& out) {
  simdjson::dom::parser parser;
  std::string_view content;
  if (parser.parse(call.body)["content"].get(content)) return reject(out, 400, "content must be a string");
  if (!engine_.tokenize) return reject(out, 400, "tokenization unavailable");
  auto tokens = [&] {
    const std::lock_guard lock(generating_);
    return engine_.tokenize(content);
  }();
  if (!tokens) return reject(out, 400, tokens.error().message);
  std::string body = "{\"tokens\":[";
  for (const auto token : *tokens) {
    if (body.back() != '[') body += ',';
    body += std::to_string(token);
  }
  out.send(200, "application/json", body + "]}");
}

void ServeApi::metadata(bool props, Responder& out) const {
  const auto context = std::to_string(engine_.context);
  const auto id = json_quote(engine_.model_id);
  if (!props) {
    out.send(200, "application/json", "{\"object\":\"list\",\"data\":[{\"id\":" + id +
        ",\"object\":\"model\",\"owned_by\":\"zero\",\"context_length\":" + context +
        ",\"architecture\":{\"input_modalities\":[\"text\"],\"output_modalities\":[\"text\"]},\"max_model_len\":" + context + "}]}");
    return;
  }
  const auto& s = options_.sampling;
  const auto& p = s.penalties;
  const auto limit = std::to_string(s.max_tokens ? int64_t(s.max_tokens) : -1);
  const auto caps = engine_.named_effort ? R"({"reasoning_effort_levels":["low","high","xhigh"]})" : "{}";
  out.send(200, "application/json", "{\"role\":\"model\",\"model_alias\":" + id +
      ",\"total_slots\":" + std::to_string(slots_.size()) + ",\"chat_template\":" + json_quote(engine_.chat_template) +
      ",\"chat_template_caps\":" + caps + ",\"default_generation_settings\":{\"n_ctx\":" + context +
      ",\"params\":{\"temperature\":" + std::to_string(s.temperature) + ",\"top_p\":" + std::to_string(s.top_p) +
      std::format(R"(,"repeat_penalty":{},"repeat_last_n":{},"presence_penalty":{},"frequency_penalty":{})",
          p.repeat_penalty, p.repeat_last_n, p.presence_penalty, p.frequency_penalty) +
      ",\"n_predict\":" + limit + ",\"max_tokens\":" + limit + ",\"reasoning\":" + (options_.thinking ? "true" : "false") +
      "}},\"modalities\":{\"vision\":false,\"audio\":false,\"video\":false},\"build_info\":\"zero\"}");
}
}
