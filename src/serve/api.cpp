#include "serve/api.hpp"

#include <chrono>
#include "serve/json.hpp"
#include "serve/tool_schema.hpp"

#include <ctime>

namespace zero::serve {
namespace {
std::string error_body(std::string_view message, std::string_view type, std::string_view code) {
  return "{\"error\":{\"message\":" + json_quote(message) + ",\"type\":" + json_quote(type) +
         ",\"code\":" + (code.empty() ? std::string("null") : json_quote(code)) + "}}";
}
void reject(Responder& out, int status, std::string_view message, std::string_view code = {}) {
  const auto type = status < 500 ? "invalid_request_error" : "server_error";
  out.send(status, "application/json", error_body(message, type, code));
}
bool loopback_host(std::string_view host) {
  if (host.starts_with('[')) return host == "[::1]" || host.starts_with("[::1]:");
  const auto name = host.substr(0, host.find(':'));
  return name == "localhost" || name == "127.0.0.1";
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
std::string tool_call(const ToolCall& call, std::string_view id, std::optional<size_t> index) {
  std::string out = "{";
  if (index) out += "\"index\":" + std::to_string(*index) + ",";
  return out + "\"id\":" + json_quote(id) + ",\"type\":\"function\",\"function\":{\"name\":" + json_quote(call.name) +
         ",\"arguments\":" + json_quote(call.arguments) + "}}";
}
std::string usage(const Generation& g) {
  return "{\"prompt_tokens\":" + std::to_string(g.prompt_tokens) +
         ",\"completion_tokens\":" + std::to_string(g.completion_tokens) +
         ",\"total_tokens\":" + std::to_string(uint64_t(g.prompt_tokens) + g.completion_tokens) +
         ",\"prompt_tokens_details\":{\"cached_tokens\":" + std::to_string(g.cached_tokens) + "}}";
}
// llama.cpp's timings object, which its web interface reads: cache_n is the part of the prompt not read again.
std::string timings(const Generation& g) {
  const auto rate = [](double count, double ms) { return ms > 0 ? count * 1000.0 / ms : 0.0; };
  const uint32_t read = g.prompt_tokens - g.cached_tokens;
  // The first output uses the last prompt logits; predicted_ms measures the following decode work.
  const uint32_t steps = g.completion_tokens ? g.completion_tokens - 1 : 0;
  return "{\"cache_n\":" + std::to_string(g.cached_tokens) + ",\"prompt_n\":" + std::to_string(read) +
         ",\"prompt_ms\":" + std::to_string(g.prompt_ms) + ",\"prompt_per_second\":" + std::to_string(rate(read, g.prompt_ms)) +
         ",\"predicted_n\":" + std::to_string(g.completion_tokens) + ",\"predicted_ms\":" + std::to_string(g.predicted_ms) +
         ",\"draft_n\":" + std::to_string(g.drafts.proposed) + ",\"draft_n_accepted\":" + std::to_string(g.drafts.accepted) +
         ",\"predicted_per_second\":" + std::to_string(rate(steps, g.predicted_ms)) + "}";
}
}

ServeApi::ServeApi(ServeEngine engine, ApiOptions options)
    : engine_(std::move(engine)), options_(std::move(options)),
      slots_(*engine_.model,engine_.sequences,engine_.context,engine_.is_stop,engine_.cache,engine_.message_starts,options_.draft_budget) {
  metrics_.set_info(engine_.info);
}

Status ServeApi::save_cache() {
  return slots_.save();
}

void ServeApi::handle(const HttpCall& call, Responder& out) {
  // Without CORS headers and with these checks, web pages cannot use a local server.
  if (options_.local_only && !loopback_host(call.host)) return reject(out, 403, "unexpected Host header");
  const bool chat = call.path == "/v1/chat/completions", text = call.path == "/v1/completions";
  const bool health = call.path == "/health", models = call.path == "/v1/models", props = call.path == "/props", metrics = call.path == "/metrics";
  if (!chat && !text && !health && !models && !props && !metrics) return reject(out, 404, "unknown route");
  if (call.method != (chat || text ? "POST" : "GET")) return reject(out, 405, "method not allowed");
  if (health) {
    out.send(200, "application/json", "{\"status\":\"ok\"}");
    return;
  }
  if (!options_.api_key.empty() && !same_secret(call.authorization, "Bearer " + options_.api_key))
    return reject(out, 401, "missing or wrong API key", "invalid_api_key");
  if (metrics) {
    auto body=metrics_.render(engine_.model_id,engine_.context,read_device_stats());const auto joint=slots_.joint_stats();
    body+="# HELP zero_joint_batches_total Shared target passes across sequences.\n# TYPE zero_joint_batches_total counter\nzero_joint_batches_total "+std::to_string(joint.batches)+
      "\n# HELP zero_joint_sequences_total Sequence steps in shared target passes.\n# TYPE zero_joint_sequences_total counter\nzero_joint_sequences_total "+std::to_string(joint.sequences)+"\n";
    out.send(200,"text/plain; version=0.0.4",body);
    return;
  }
  if (props) {
    // llama.cpp's /props, which its web interface reads at start: the defaults a request starts from.
    const auto& s = options_.sampling;
    out.send(200, "application/json", "{\"model_alias\":" + json_quote(engine_.model_id) + ",\"total_slots\":"+std::to_string(slots_.size())+"," +
        "\"default_generation_settings\":{\"n_ctx\":" + std::to_string(engine_.context) + ",\"params\":{\"temperature\":" +
        std::to_string(s.temperature) + ",\"top_p\":" + std::to_string(s.top_p) + ",\"n_predict\":" +
        std::to_string(s.max_tokens ? int64_t(s.max_tokens) : -1) + ",\"reasoning\":" + (options_.thinking ? "true" : "false") +
        "}},\"modalities\":{\"vision\":false,\"audio\":false},\"build_info\":\"zero\"}");
    return;
  }
  if (models) {
    const auto context = std::to_string(engine_.context);
    out.send(200, "application/json", "{\"object\":\"list\",\"data\":[{\"id\":" + json_quote(engine_.model_id) +
        ",\"object\":\"model\",\"owned_by\":\"zero\",\"context_length\":" + context +
        ",\"max_model_len\":" + context + "}]}");
    return;
  }
  if (!json_content(call.content_type))
    return reject(out, 415, "Content-Type must be application/json");
  complete(call, out, chat);
}

void ServeApi::complete(const HttpCall& call, Responder& out, bool chat) {
  const RequestDefaults defaults{options_.sampling, options_.thinking, engine_.fill_empty_assistant, engine_.named_effort,
      options_.ignore_unsupported, options_.constrain_tools};
  auto request = chat ? parse_chat_request(call.body, defaults) : parse_completion_request(call.body, defaults);
  if (!request) return reject(out, 400, request.error().message);

  const auto arrived = std::chrono::steady_clock::now();
  const auto since = [](auto from) { return std::chrono::duration<double>(std::chrono::steady_clock::now() - from).count(); };
  if (cancelled_) return reject(out, 503, "the server is shutting down");
  // A client that left, also while queued, gets no further work or reply.
  bool gone = false;
  const auto present = [&] {
    gone = gone || !out.alive();
    return !gone;
  };
  if (!present()) return;
  ChatRequest encoded;
  {
    // Rendering is shared CPU setup; each leased sequence owns all generation state.
    const std::lock_guard lock(generating_);
    if (chat) {
      auto rendered = engine_.encode_chat(request->template_json);
      if (!rendered) return reject(out, 400, rendered.error().message);
      encoded = std::move(*rendered);
    } else {
      auto tokens = engine_.encode_text(request->prompt);
      if (!tokens) return reject(out, 400, tokens.error().message);
      encoded.tokens = std::move(*tokens);
    }
  }
  const std::vector<uint32_t> prompt(encoded.tokens.begin(), encoded.tokens.end());
  if (prompt.empty()) return reject(out, 400, "the prompt is empty");
  if (prompt.size() >= engine_.context)
    return reject(out, 400, "the prompt has " + std::to_string(prompt.size()) + " tokens; the context holds " +
                  std::to_string(engine_.context), "context_length_exceeded");
  metrics_.queued();
  auto lease=slots_.acquire(prompt);
  const double waited=since(arrived);
  metrics_.started();
  struct Turn {
    Metrics& metrics;
    bool counted=false;
    ~Turn() { if (!counted)metrics.left(); }
  } turn{metrics_};
  if (cancelled_) return reject(out,503,"the server is shutting down");
  if (!present()) return;
  if (const auto configured=lease.model().constrain(request->grammar?&*request->grammar:nullptr);!configured)
    return reject(out,configured.error().code==ErrorCode::unsupported?400:500,configured.error().message);

  const auto number = ++requests_;
  const auto created = std::to_string(std::time(nullptr));
  const std::string id = std::string(chat ? "chatcmpl-" : "cmpl-") + created + "-" + std::to_string(number);
  request->sampling.seed = request->seed.value_or(uint64_t(std::time(nullptr)) * 0x9e3779b97f4a7c15ULL + number);
  const auto head = [&](std::string_view object) {
    return "{\"id\":" + json_quote(id) + ",\"object\":" + json_quote(object) + ",\"created\":" + created +
           ",\"model\":" + json_quote(engine_.model_id) + ",\"choices\":";
  };
  const std::string_view chunk_object = chat ? "chat.completion.chunk" : "text_completion";
  bool alive = true;
  const auto chunk = [&](const std::string& delta, std::string_view finish) {
    const std::string body = chat ? "\"delta\":{" + delta + "}" : "\"text\":" + (delta.empty() ? "\"\"" : delta);
    alive = alive && out.event(head(chunk_object) + "[{\"index\":0," + body + ",\"finish_reason\":" +
                               (finish.empty() ? std::string("null") : json_quote(finish)) + "}]}");
  };

  std::unique_ptr<ReplyParser> parser;
  if (request->grammar) {
    auto constrained=constrained_parser(*request);
    if (!constrained) return reject(out,500,constrained.error().message);
    parser=std::move(*constrained);
  } else parser=chat?engine_.parser(encoded,*request):raw_parser();
  StopFilter stops(request->stop);
  uint32_t reasoning_tokens = 0;
  ReplyDelta whole;
  std::vector<ToolCall> waiting;   // calls that follow text a stop string may still cut
  const auto deliver = [&](ReplyDelta delta, bool last) -> Status {
    delta.content = stops.push(delta.content);
    if (last) delta.content += stops.finish();
    // A call goes out only once the text before it cannot be part of a stop string any more.
    for (auto& entry : delta.calls) waiting.push_back(std::move(entry));
    delta.calls.clear();
    if (stops.stopped()) waiting.clear();
    else if (last || !stops.holding()) delta.calls.swap(waiting);
    // Validate a complete call before any executable tool delta reaches the client.
    for (const auto& entry : delta.calls) ZERO_CHECK(validate_tool_call(entry, request->validators));
    if (request->stream) {
      if (!delta.reasoning.empty()) chunk("\"reasoning_content\":" + json_quote(delta.reasoning), {});
      if (!delta.content.empty())
        chunk(chat ? "\"content\":" + json_quote(delta.content) : json_quote(delta.content), {});
      for (size_t i = 0; i < delta.calls.size(); ++i) {
        const auto index = whole.calls.size() + i;
        chunk("\"tool_calls\":[" + tool_call(delta.calls[i], "call_" + std::to_string(number) + "_" +
              std::to_string(index), index) + "]", {});
      }
    }
    whole.content += delta.content;
    whole.reasoning += delta.reasoning;
    for (auto& entry : delta.calls) whole.calls.push_back(std::move(entry));
    return {};
  };

  if (request->stream) {
    if (!out.begin_stream()) return;
    if (chat) chunk("\"role\":\"assistant\"", {});
  }
  auto generation = lease.session().run(prompt, request->sampling, [&](int32_t token) -> Result<bool> {
    ZERO_ASSIGN(piece, engine_.piece(token));
    ZERO_ASSIGN(delta, parser->push(token, piece));
    if (!delta.reasoning.empty()) ++reasoning_tokens;
    ZERO_CHECK(deliver(std::move(delta), false));
    return alive && present() && !cancelled_ && !stops.stopped();
  }, [&] { return present() && !cancelled_; });
  Status status;
  if (generation) {
    const auto use=slots_.checkpoint_use();
    generation->checkpoints=use.count;generation->checkpoint_bytes=use.bytes;
  }
  if (!generation) status = std::unexpected(generation.error());
  else if (generation->interrupted) status = failure("the server is shutting down");
  else if (!gone) {
    if (auto rest = parser->finish(generation->finish == Finish::length || stops.stopped()))
      status = deliver(std::move(*rest), true);
    else status = std::unexpected(rest.error());
  }
  {
    Generation none;
    const bool ok = bool(generation);
    const char* reason = !ok ? "error" : generation->interrupted ? "abort" : !status ? "error" : generation->finish == Finish::length ? "length" : "stop";
    metrics_.finished(reason, ok ? *generation : none, waited, since(arrived), {uint32_t(whole.calls.size() + waiting.size()), reasoning_tokens});
    turn.counted = true;
  }
  if (gone) return;
  if (!status) {
    const int code = generation && generation->interrupted ? 503 : 500;
    if (!request->stream) return reject(out, code, status.error().message);
    if (alive) out.event(error_body(status.error().message, "server_error", {}));
    out.end_stream();
    return;
  }

  const std::string_view finish = generation->finish == Finish::length && !stops.stopped() ? "length"
      : !whole.calls.empty() ? "tool_calls" : "stop";
  if (request->stream) {
    chunk({}, finish);
    if (request->include_usage && alive)
      alive = out.event(head(chunk_object) + "[],\"usage\":" + usage(*generation) + ",\"timings\":" + timings(*generation) + "}");
    if (alive) out.event("[DONE]");
    out.end_stream();
    return;
  }
  std::string choice = "[{\"index\":0,";
  if (chat) {
    choice += "\"message\":{\"role\":\"assistant\",\"content\":" + json_quote(whole.content);
    if (!whole.reasoning.empty()) choice += ",\"reasoning_content\":" + json_quote(whole.reasoning);
    if (!whole.calls.empty()) {
      choice += ",\"tool_calls\":[";
      for (size_t i = 0; i < whole.calls.size(); ++i) {
        if (i) choice += ',';
        choice += tool_call(whole.calls[i], "call_" + std::to_string(number) + "_" + std::to_string(i), {});
      }
      choice += "]";
    }
    choice += "}";
  } else choice += "\"text\":" + json_quote(whole.content);
  choice += ",\"finish_reason\":" + json_quote(finish) + "}]";
  out.send(200, "application/json", head(chat ? "chat.completion" : "text_completion") + choice +
           ",\"usage\":" + usage(*generation) + ",\"timings\":" + timings(*generation) + "}");
}
}
