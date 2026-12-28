#include "serve/api.hpp"
#include "serve/request_log.hpp"
#include "serve/slot_control.hpp"
#include "serve/protocol.hpp"
#include "serve/json.hpp"

#include <charconv>
#include <format>
#include <simdjson.h>

namespace zero::serve {
namespace {
void checkpoint_metrics(std::string& out,const CheckpointMetrics& stats) {
  const auto family=[&](std::string_view name,std::string_view help,auto value) {
    out+=std::format("# HELP zero_checkpoint_{} {}\n# TYPE zero_checkpoint_{} counter\n",name,help,name);
    for (const auto& [source,totals]:{std::pair{"local_ram",&stats.local},{"shared_ram",&stats.shared},
                                      {"pending",&stats.pending},{"disk",&stats.disk},
                                      {"start_cache",&stats.start}})
      out+=std::format("zero_checkpoint_{}{{source=\"{}\"}} {}\n",name,source,value(*totals));
  };
  family("restores_total","Successful automatic checkpoint restores.",[](const auto& v){return v.count.load();});
  family("restore_seconds_total","Lookup and restore time on hits.",[](const auto& v){return double(v.nanoseconds.load())/1e9;});
  family("restore_bytes_total","Checkpoint bytes copied to the GPU.",[](const auto& v){return v.bytes.load();});
  out+=std::format("# HELP zero_checkpoint_evictions_total Checkpoints evicted to meet capacity or memory limits.\n"
                   "# TYPE zero_checkpoint_evictions_total counter\nzero_checkpoint_evictions_total{{tier=\"ram\"}} {}\n"
                   "zero_checkpoint_evictions_total{{tier=\"disk\"}} {}\n"
                   "# HELP zero_checkpoint_disk_bytes_total Bytes in successfully loaded or published files.\n"
                   "# TYPE zero_checkpoint_disk_bytes_total counter\nzero_checkpoint_disk_bytes_total{{operation=\"read\"}} {}\n"
                   "zero_checkpoint_disk_bytes_total{{operation=\"write\"}} {}\n"
                   "# HELP zero_checkpoint_write_through_total Writes queued or skipped after a reply.\n"
                   "# TYPE zero_checkpoint_write_through_total counter\n"
                   "zero_checkpoint_write_through_total{{result=\"queued\"}} {}\n"
                   "zero_checkpoint_write_through_total{{result=\"skipped\"}} {}\n"
                   "# HELP zero_checkpoint_write_through_seconds_total Time slots spent preparing those writes.\n"
                   "# TYPE zero_checkpoint_write_through_seconds_total counter\n"
                   "zero_checkpoint_write_through_seconds_total {}\n",
                   stats.ram_evictions.load(),stats.disk_evictions.load(),stats.disk_read_bytes.load(),stats.disk_written_bytes.load(),
                   stats.write_throughs.load(),stats.write_throughs_skipped.load(),double(stats.write_through_nanoseconds.load())/1e9);
}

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

bool ServeApi::authorized(const HttpCall& call) const {
  if (options_.api_key.empty() && options_.api_keys.empty()) return true;
  bool valid = !options_.api_key.empty() && same_secret(call.authorization, "Bearer " + options_.api_key);
  for (const auto& key : options_.api_keys) valid |= !key.empty() && same_secret(call.authorization, "Bearer " + key);
  return valid;
}

bool ServeApi::handle_control(const HttpCall& call, Responder& reply, AudioUpload& upload) {
  LoggedResponder out(reply,call,options_.log);
  const auto refuse = [&](int code, std::string_view message, std::string_view detail = {}) {
    reject(out, code, message, detail);
    return true;
  };
  // Apply Host validation before public assets as well as protected API routes.
  if (options_.local_only && !loopback_host(call.host)) return refuse(403, "unexpected Host header");
  const bool audio = transcriptions_ && call.path == transcription_path;
  const bool chat = protocol_path(call.path) || call.path == "/v1/chat/completions" ||
                    call.path == "/v1/chat/completions/count_tokens" || call.path == "/apply-template";
  const bool text = call.path == "/v1/completions" || call.path=="/infill";
  const bool control = options_.slot_directory && call.path.starts_with("/slots/");
  const bool health = call.path == "/health", models = call.path == "/v1/models", props = call.path == "/props", metrics = call.path == "/metrics";
  const bool tokens = call.path == "/tokenize" || call.path == "/detokenize";
  const bool slots = call.path == "/slots", queue = call.path == "/queue";
  const bool requests = call.path == "/requests", activity = call.path == "/experts";
  const bool tools = call.path == "/tools", lookup = call.path == "/v1/streams/lookup";
  const bool answer = call.path == "/v1/chat/completions/control";
  const bool power = call.path == "/sleep" || call.path == "/wake";
  if (!power && !answer && !audio && !control && !chat && !text && !health && !models && !props && !metrics && !tokens && !activity && !requests && !slots && !queue && !tools && !lookup) {
    if (call.method == "GET" && out.asset(call.path)) return true;
    return refuse(404, "unknown route");
  }
  if (call.method != (audio || control || chat || text || tokens || lookup || answer || power ? "POST" : "GET")) return refuse(405, "method not allowed");
  if (health) {
    out.send(200, "application/json", idle_slots_ ? R"({"status":"ok","sleeping":true})" : R"({"status":"ok"})");
    return true;
  }
  if (!authorized(call)) return refuse(401, "missing or wrong API key", "invalid_api_key");
  if (control && options_.api_key.empty() && options_.api_keys.empty()) return refuse(403,"slot control requires authentication");
  if (audio) {
    if (call.body.size() > http_body_limit) return refuse(413, "audio upload exceeds 8 MiB");
    auto parsed = parse_upload(call.content_type, call.body);
    if (!parsed) return refuse(parsed.error().code == ErrorCode::unsupported ? 415 : 400, parsed.error().message);
    upload = std::move(*parsed);
    return false;
  }
  if (activity) {
    experts(out);
    return true;
  }
  if (requests) {
    out.send(200, "application/json", metrics_.requests_json());
    return true;
  }
  if (tools) {
    out.send(200, "application/json", "[]");
    return true;
  }
  if (metrics) {
    auto body=metrics_.render(engine_.model_id,engine_.context,read_device_stats(),engine_.expert_loads.get());
    if (engine_.checkpoint_metrics) checkpoint_metrics(body,*engine_.checkpoint_metrics);
    body+="# HELP zero_sleeping No model is currently available for immediate inference.\n# TYPE zero_sleeping gauge\nzero_sleeping ";
    body+=idle_slots_ ? "1\n" : "0\n";
    const auto joint=slots_.joint_stats();
    body+="# TYPE zero_paired_prefill_batches_total counter\nzero_paired_prefill_batches_total "+
      std::to_string(joint.prefill_batches)+"\n# TYPE zero_paired_prefill_rows_total counter\nzero_paired_prefill_rows_total "+
      std::to_string(joint.prefill_rows)+"\n";
    body+="# HELP zero_joint_batches_total Shared target passes across sequences.\n# TYPE zero_joint_batches_total counter\nzero_joint_batches_total "+std::to_string(joint.batches)+
      "\n# HELP zero_joint_sequences_total Sequence steps in shared target passes.\n# TYPE zero_joint_sequences_total counter\nzero_joint_sequences_total "+std::to_string(joint.sequences)+"\n";
    out.send(200,"text/plain; version=0.0.4",body);
    return true;
  }
  if (slots || queue) {
    out.send(200, "application/json", queue ? slots_.queue_json() : slots_.slots_json());
    return true;
  }
  if (props || models) {
    metadata(props, out);
    return true;
  }
  if (!json_content(call.content_type))
    return refuse(415, "Content-Type must be application/json");
  if (power) return false;  // the model's owner releases and loads it
  if (answer) {
    end_thinking(call,out);
    return true;
  }
  if (lookup) {
    simdjson::dom::parser parser;
    simdjson::dom::array ids;
    if (parser.parse(call.body)["conversation_ids"].get(ids))
      return refuse(400, "conversation_ids must be an array");
    for (auto id : ids)
      if (!id.is_string()) return refuse(400, "conversation_ids must contain strings");
    // Disconnected requests are cancelled, so there is never a session to resume.
    out.send(200, "application/json", "[]");
    return true;
  }
  return false;
}

// {"id": completion id, "action": "reasoning_end"}: the reply's next token closes its thinking.
void ServeApi::end_thinking(const HttpCall& call, Responder& out) {
  simdjson::dom::parser parser;
  simdjson::dom::element root;
  std::string_view action, id;
  if (parser.parse(call.body).get(root) || root["action"].get(action) || root["id"].get(id))
    return reject(out,400,"the request needs a string action and id");
  if (action!="reasoning_end") return reject(out,400,"unknown action");
  out.send(200,"application/json",answer_now_.ask(id) ? R"({"success":true})"
      : R"({"success":false,"message":"no running reply with this id can be ended"})");
}

void ServeApi::handle(const HttpCall& call, Responder& out) {
  AudioUpload upload;
  if (!handle_control(call, out, upload)) handle_model(call, out, upload);
}

void ServeApi::handle_model(const HttpCall& call, Responder& reply, const AudioUpload& upload) {
  LoggedResponder out(reply,call,options_.log);
  // Only an IdleServer holds a model it can release.
  if (call.path == "/sleep" || call.path == "/wake") return reject(out,404,"unknown route");
  if (call.path == transcription_path) return transcribe(upload, out);
  if (options_.slot_directory && call.path.starts_with("/slots/")) return slot_control(slots_,*options_.slot_directory,call,out);
  if (call.path == "/tokenize" || call.path == "/detokenize") return tokenize(call, out);
  if (protocol_path(call.path)) return serve_protocol(call, out, [this](const HttpCall& request, Responder& response) {
    complete(request, response, true);
  });
  complete(call, out, call.path != "/v1/completions" && call.path!="/infill");
}

void ServeApi::tokenize(const HttpCall& call, Responder& out) {
  simdjson::dom::parser parser;
  if (call.path=="/detokenize") {
    if (!engine_.detokenize) return reject(out,400,"detokenization unavailable");
    simdjson::dom::array list;
    if (parser.parse(call.body)["tokens"].get(list)) return reject(out,400,"tokens must be an array");
    std::vector<int32_t> ids;
    for (const auto value:list) {
      uint64_t id;
      if (value.get(id) || id>INT32_MAX) return reject(out,400,"invalid token ID");
      ids.push_back(int32_t(id));
    }
    const auto content=engine_.detokenize(ids);
    if (!content) return reject(out,400,content.error().message);
    out.send(200,"application/json","{\"content\":"+json_quote(*content)+"}");
    return;
  }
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
        ",\"architecture\":{\"input_modalities\":[\"text\"" + (engine_.vision?",\"image\"":"") +
        (transcriptions_?",\"audio\"":"") + "],\"output_modalities\":[\"text\"]},\"max_model_len\":" + context + "}]}");
    return;
  }
  const auto& s = options_.sampling;
  const auto& p = s.penalties;
  const auto limit = std::to_string(s.max_tokens ? int64_t(s.max_tokens) : -1);
  const auto caps = engine_.named_effort ? R"({"reasoning_effort_levels":["low","high","xhigh"]})" : "{}";
  out.send(200, "application/json", "{\"role\":\"model\",\"model_alias\":" + id +
      ",\"total_slots\":" + std::to_string(idle_slots_ ? idle_slots_ : slots_.size()) + ",\"chat_template\":" + json_quote(engine_.chat_template) +
      ",\"chat_template_caps\":" + caps + ",\"default_generation_settings\":{\"n_ctx\":" + context +
      ",\"params\":{\"temperature\":" + std::to_string(s.temperature) + ",\"top_p\":" + std::to_string(s.top_p) +
      std::format(R"(,"top_k":{},"min_p":{},"reasoning_budget":{})",s.filters.top_k,s.filters.min_p,s.reasoning_budget) +
      std::format(R"(,"repeat_penalty":{},"repeat_last_n":{},"presence_penalty":{},"frequency_penalty":{})",
          p.repeat_penalty, p.repeat_last_n, p.presence_penalty, p.frequency_penalty) +
      ",\"n_predict\":" + limit + ",\"max_tokens\":" + limit + ",\"reasoning\":" + (options_.thinking ? "true" : "false") +
      "}},\"modalities\":{\"vision\":" + (engine_.vision?"true":"false") +
      ",\"audio\":" + (transcriptions_?"true":"false") + ",\"video\":false}" + (options_.image_page?",\"image_page\":true":"") +
      ",\"build_info\":\"zero\"}");
}
}
