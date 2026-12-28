#include "serve/api.hpp"
#include "serve/request_log.hpp"
#include "serve/prefill.hpp"
#include "serve/infill.hpp"
#include "serve/logprobs.hpp"

#include <chrono>
#include "serve/json.hpp"
#include "serve/tool_schema.hpp"

#include <ctime>
#include <format>
#include <iostream>
#include <unistd.h>

namespace zero::serve {
namespace {
int vision_status(ErrorCode code) {
  return code==ErrorCode::level_zero || code==ErrorCode::internal || code==ErrorCode::io ? 500 : 400;
}
// A compacted transcript can omit IDs that still exist in the client's session.
std::string call_prefix() {
  uint64_t instance = 0;
  if (::getentropy(&instance, sizeof(instance)) != 0)
    instance = static_cast<uint64_t>(std::chrono::system_clock::now().time_since_epoch().count());
  return "call_" + std::to_string(instance) + "_";
}
std::string error_body(std::string_view message, std::string_view type, std::string_view code) {
  return "{\"error\":{\"message\":" + json_quote(message) + ",\"type\":" + json_quote(type) +
         ",\"code\":" + (code.empty() ? std::string("null") : json_quote(code)) + "}}";
}
std::string tool_call(const ToolCall& call, std::string_view id, std::optional<size_t> index) {
  std::string out = "{";
  if (index) out += "\"index\":" + std::to_string(*index) + ",";
  return out + "\"id\":" + json_quote(id) + ",\"type\":\"function\",\"function\":{\"name\":" + json_quote(call.name) +
         ",\"arguments\":" + json_quote(call.arguments) + "}}";
}
std::string usage(const Generation& g,uint32_t reasoning) {
  return "{\"prompt_tokens\":" + std::to_string(g.prompt_tokens) +
         ",\"completion_tokens\":" + std::to_string(g.completion_tokens) +
         ",\"total_tokens\":" + std::to_string(uint64_t(g.prompt_tokens) + g.completion_tokens) +
         ",\"completion_tokens_details\":{\"reasoning_tokens\":" + std::to_string(reasoning) + "}" +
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

void ServeApi::reject(Responder& out, int status, std::string_view message, std::string_view code) {
  const auto type = status < 500 ? "invalid_request_error" : "server_error";
  out.send(status, "application/json", error_body(message, type, code));
}

ServeApi::ServeApi(ServeEngine engine, ApiOptions options)
    : engine_(std::move(engine)), options_(std::move(options)),
      slots_(*engine_.model,engine_.sequences,engine_.context,engine_.is_stop,engine_.cache,engine_.message_starts,options_.draft_budget,options_.routing,options_.resume_timing),
      call_prefix_(call_prefix()) {
  transcriptions_ = bool(engine_.transcribe);
  metrics_.set_info(engine_.info);
}

Status ServeApi::save_cache() {
  return slots_.save();
}

void ServeApi::complete(const HttpCall& call, Responder& out, bool chat) {
  const RequestDefaults defaults{options_.sampling, options_.thinking, engine_.fill_empty_assistant, engine_.named_effort,
      options_.ignore_unsupported, options_.constrain_tools, &tool_cache_, bool(engine_.projector), transcriptions_};
  const bool infill=call.path=="/infill";
  auto request = chat ? parse_chat_request(call.body, defaults) :
      infill ? parse_infill_request(call.body,defaults) : parse_completion_request(call.body, defaults);
  if (!request) return reject(out, 400, request.error().message);
  const auto& filters=request->sampling.filters;
  if (!filters.bias.empty() && filters.bias.rbegin()->first>=engine_.vocabulary)
    return reject(out,400,"logit_bias token ID outside vocabulary");
  if (request->thinking && request->sampling.reasoning_budget>=0) {
    if (!engine_.reasoning_end) return reject(out,400,"model has no reasoning end token");
    request->sampling.reasoning_end=engine_.reasoning_end;
  }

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
  if (!request->audio.empty() && !insert_audio(*request,out)) return;
  // Rendering is serialized, so a sibling can already be here before it owns a slot.
  auto prompt_scope=slots_.track_prompt(request->images.empty() && call.path!="/v1/chat/completions/count_tokens" &&
                                        call.path!="/apply-template");
  ChatRequest encoded;
  std::shared_ptr<const VisionPrompt> vision;
  {
    // Rendering is shared CPU setup; each leased sequence owns all generation state.
    const std::lock_guard lock(generating_);
    if (chat) {
      auto rendered = encode_chat_prompt(engine_,*request);
      if (!rendered) return reject(out, 400, rendered.error().message);
      encoded = std::move(*rendered);
    } else {
      auto tokens = infill ? encode_infill_prompt(engine_,*request) : engine_.encode_text(request->prompt);
      if (!tokens) return reject(out, 400, tokens.error().message);
      encoded.tokens = std::move(*tokens);
    }
  }
  if (!request->images.empty()) {
    const bool encode=call.path!="/v1/chat/completions/count_tokens" && call.path!="/apply-template";
    if (encode) {
      auto prepared=engine_.projector->prepare_lease(encoded.tokens,std::move(request->images));
      if (!prepared) return reject(out,vision_status(prepared.error().code),prepared.error().message);
      vision=std::move(prepared->prompt);
    } else {
      auto plan=engine_.projector->prepare(encoded.tokens,request->images,false);
      if (!plan) return reject(out,vision_status(plan.error().code),plan.error().message);
      encoded.tokens=std::move(plan->tokens);
    }
  }
  if (call.path=="/v1/chat/completions/count_tokens") {
    const size_t count=encoded.tokens.size();
    const size_t remaining=count<engine_.context ? engine_.context-count : 0;
    out.send(200,"application/json",std::format(R"({{"prompt_tokens":{},"context_length":{},"remaining_tokens":{}}})",
        count,engine_.context,remaining));
    return;
  }
  if (call.path=="/apply-template") {
    if (!engine_.detokenize) return reject(out,400,"detokenization unavailable");
    const auto rendered=engine_.detokenize(encoded.tokens);
    if (!rendered) return reject(out,400,rendered.error().message);
    out.send(200,"application/json","{\"prompt\":"+json_quote(*rendered)+"}");
    return;
  }
  const auto& ids=vision?vision->tokens:encoded.tokens;
  const std::vector<uint32_t> prompt(ids.begin(),ids.end());
  if (prompt.empty()) return reject(out, 400, "the prompt is empty");
  if (prompt.size() >= engine_.context)
    return reject(out, 400, "the prompt has " + std::to_string(prompt.size()) + " tokens; the context holds " +
                  std::to_string(engine_.context), "context_length_exceeded");
  out.prompt_tokens(uint32_t(prompt.size()));
  const auto number = ++requests_;
  const auto log=[&](const std::string& line) { if (options_.log) options_.log(line); };
  // Clients may also supply their own IDs, so still check the visible history.
  size_t next_call = 0;
  const auto call_id = [&] {
    std::string candidate;
    do {
      candidate = call_prefix_ + std::to_string(number) + "_" + std::to_string(next_call++);
    } while (encoded.call_ids.contains(candidate));
    return candidate;
  };
  const auto created = std::to_string(std::time(nullptr));
  const std::string id = std::string(chat ? "chatcmpl-" : "cmpl-") + created + "-" + std::to_string(number);
  request->sampling.seed = request->seed.value_or(uint64_t(std::time(nullptr)) * 0x9e3779b97f4a7c15ULL + number);
  const auto head = [&](std::string_view object) {
    return "{\"id\":" + json_quote(id) + ",\"object\":" + json_quote(object) + ",\"created\":" + created +
           ",\"model\":" + json_quote(engine_.model_id) + ",\"choices\":";
  };
  const std::string_view chunk_object = chat ? "chat.completion.chunk" : "text_completion";
  const auto stream_head = request->stream ? head(chunk_object) : std::string{};
  bool streaming = false;
  const auto queue_event = [&](size_t position) {
    log(std::format("{}  queued at position {}",id,position));
    if (!request->return_progress) return;
    streaming = out.begin_stream();
    gone = !streaming || !out.event(stream_head + "[],\"queue_position\":" + std::to_string(position) + "}");
  };
  const auto failed=[&](std::string_view message) {
    log(std::format("{}  failed: {}",id,message));
    out.failure_logged();
  };
  const auto fail = [&](int status, std::string_view message) {
    failed(message);
    if (!streaming) return reject(out, status, message);
    out.event(error_body(message, status < 500 ? "invalid_request_error" : "server_error", {}));
    out.end_stream();
  };
  log(std::format("{}  POST {}  {} prompt tokens{}",id,call.path,prompt.size(),request->stream?"  stream":""));
  metrics_.queued();
  const std::string_view session_id=request->session_id?std::string_view(*request->session_id):std::string_view{};
  auto admitted=slots_.acquire_while(prompt,id,queue_event,vision?&vision->identity:nullptr,
      [&]{return present() && !cancelled_;},session_id);
  const double waited=since(arrived);
  metrics_.started();
  struct Turn {
    Metrics& metrics;
    bool counted=false;
    ~Turn() { if (!counted)metrics.left(); }
  } turn{metrics_};
  if (!present()) return;
  if (cancelled_) return fail(503,"the server is shutting down");
  if (!admitted) return fail(503,admitted.error().message);
  if (!*admitted) return;
  auto& lease=**admitted;
  if (const auto configured=lease.model().constrain(request->grammar.get());!configured)
    return fail(configured.error().code==ErrorCode::unsupported?400:500,configured.error().message);

  bool alive = true;
  Logprobs probabilities(engine_,chat);
  const auto chunk = [&](const std::string& delta, std::string_view finish, const std::string& extra = {},
                         std::string_view visible = {}) {
    const std::string body = chat ? "\"delta\":{" + delta + "}" : "\"text\":" + (delta.empty() ? "\"\"" : delta);
    const auto fields=infill ? ",\"content\":"+json_quote(visible)+",\"stop\":"+(finish.empty()?"false":"true") : "";
    alive = alive && out.event(stream_head + "[{\"index\":0," + body +
                               (filters.logprobs ? probabilities.take(visible) : "") + ",\"finish_reason\":" +
                               (finish.empty() ? std::string("null") : json_quote(finish)) + "}]" + fields + extra + "}");
  };

  std::unique_ptr<ReplyParser> parser;
  if (request->grammar) {
    auto constrained=constrained_parser(*request);
    if (!constrained) return fail(500,constrained.error().message);
    parser=std::move(*constrained);
  } else parser=chat?engine_.parser(encoded,*request):raw_parser();
  AnswerNow::Running running;
  if (request->reasoning_control && engine_.reasoning_end && parser->in_reasoning()) {
    request->sampling.reasoning_end=engine_.reasoning_end;
    request->sampling.answer_now=running.arm(answer_now_,id);
  }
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
        chunk(chat ? "\"content\":" + json_quote(delta.content) : json_quote(delta.content), {}, {}, delta.content);
      for (size_t i = 0; i < delta.calls.size(); ++i) {
        const auto index = whole.calls.size() + i;
        chunk("\"tool_calls\":[" + tool_call(delta.calls[i], call_id(), index) + "]", {});
      }
    }
    whole.content += delta.content;
    whole.reasoning += delta.reasoning;
    for (auto& entry : delta.calls) whole.calls.push_back(std::move(entry));
    return {};
  };

  if (request->stream) {
    if (!streaming && !out.begin_stream()) return;
    if (chat) chunk("\"role\":\"assistant\"", {});
  }
  const auto prefill_start = request->return_progress ? std::chrono::steady_clock::now() : arrived;
  bool started_reading=false;
  const auto progress = [&](const Generation& g, uint32_t processed) {
    if (!started_reading) {
      started_reading=true;
      log(std::format("{}  reading {} tokens, {} cached",id,g.prompt_tokens-std::min(g.cached_tokens,g.prompt_tokens),g.cached_tokens));
    }
    lease.progress(g, processed);
    if (!request->return_progress) return true;
    alive = alive && out.event(stream_head + "[],\"prompt_progress\":{\"total\":" +
        std::to_string(g.prompt_tokens) + ",\"cache\":" + std::to_string(g.cached_tokens) +
        ",\"processed\":" + std::to_string(processed) + ",\"time_ms\":" +
        std::to_string(since(prefill_start) * 1000) + "}}");
    gone = !alive;
    return alive;
  };
  uint32_t decoded = 0;
  ReplyContents measurements{0, 0, id, lease.queue_ms};
  auto generation = lease.session().run(prompt, request->sampling, [&](int32_t token) -> Result<bool> {
    measurements.timing.observe(since(arrived) * 1000);
    ZERO_ASSIGN(piece, engine_.piece(token));
    const bool thinking=parser->in_reasoning();
    ZERO_ASSIGN(delta, parser->push(token, piece));
    if (filters.logprobs && (!thinking || !delta.content.empty()))
      ZERO_CHECK(probabilities.push(token,piece,lease.session().probabilities()));
    if ((thinking && parser->in_reasoning()) || !delta.reasoning.empty()) ++reasoning_tokens;
    lease.decoded(++decoded, !delta.reasoning.empty());
    const bool single_call = !request->parallel_tool_calls && !delta.calls.empty();
    ZERO_CHECK(deliver(std::move(delta), false));
    return alive && present() && !cancelled_ && !stops.stopped() && !single_call;
  }, [&] { return present() && !cancelled_; }, progress, [&] {return parser->in_reasoning();},std::move(vision));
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
    measurements.tool_calls = uint32_t(whole.calls.size() + waiting.size());
    measurements.reasoning_tokens = reasoning_tokens;
    metrics_.finished(reason, ok ? *generation : none, waited, since(arrived), measurements);
    turn.counted = true;
    log(finished_line(id,reason,ok ? *generation : none,measurements.timing.first_ms.value_or(0),since(arrived)));
    if (!status) failed(status.error().message);
  }
  if (gone) return;
  if (!status) {
    const int code = generation && generation->interrupted ? 503 : 500;
    if (!request->stream) return reject(out, code, status.error().message);
    if (alive) out.event(error_body(status.error().message, "server_error", {}));
    out.end_stream();
    return;
  }

  if (stops.stopped()) out.stop_sequence(stops.matched());
  const std::string_view finish = generation->finish == Finish::length && !stops.stopped() ? "length"
      : !whole.calls.empty() ? "tool_calls" : "stop";
  const auto delivered=[&] {
    // The response is already on the wire. A failed capture invalidates
    // this live slot and the next request can rebuild from its transcript.
    if (!session_id.empty())
      if (auto saved=lease.session().complete_turn(session_id,*generation);!saved)
        std::cerr<<"conversation parking failed: "<<saved.error().message<<'\n';
    if (auto written=lease.session().write_through();!written)
      std::cerr<<"disk cache: "<<written.error().message<<'\n';
  };
  if (request->stream) {
    chunk({}, finish, request->include_usage ? "" : ",\"timings\":" + timings(*generation));
    if (request->include_usage && alive)
      alive = out.event(stream_head + "[],\"usage\":" + usage(*generation,reasoning_tokens) + ",\"timings\":" + timings(*generation) + "}");
    if (alive && out.event("[DONE]")) delivered();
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
        choice += tool_call(whole.calls[i], call_id(), {});
      }
      choice += "]";
    }
    choice += "}";
  } else choice += "\"text\":" + json_quote(whole.content);
  if (filters.logprobs) choice+=probabilities.take(whole.content);
  choice += ",\"finish_reason\":" + json_quote(finish) + "}]";
  if (infill) choice+=",\"content\":"+json_quote(whole.content)+",\"stop\":true";
  const bool sent=out.send(200, "application/json", head(chat ? "chat.completion" : "text_completion") + choice +
           ",\"usage\":" + usage(*generation,reasoning_tokens) + ",\"timings\":" + timings(*generation) + "}");
  if (sent) delivered();
}
}
