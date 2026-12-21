#include "serve/protocol_input.hpp"
#include "serve/protocol_output.hpp"

namespace zero::serve {
bool protocol_path(std::string_view path) {
  return path=="/v1/responses" || path=="/v1/responses/input_tokens" || path=="/v1/responses/compact" ||
         path=="/v1/messages" || path=="/v1/messages/count_tokens";
}

void serve_protocol(const HttpCall& call,Responder& out,const std::function<void(const HttpCall&,Responder&)>& dispatch) {
  const bool messages=call.path.starts_with("/v1/messages");
  const bool counting=call.path.ends_with("_tokens");
  const auto triggered=call.path=="/v1/responses" ? protocol::compaction_trigger(call.body) : std::nullopt;
  const bool compact=call.path=="/v1/responses/compact" || triggered;
  protocol::Adapter adapter(out,messages,counting);
  protocol::CompactionReply summary(out,triggered);
  auto body=compact ? protocol::translate_compact(call.body) : protocol::translate(call.body,messages,counting);
  if (!body) {
    adapter.error(400,body.error().message);
    return;
  }
  dispatch({"POST",counting?"/v1/chat/completions/count_tokens":"/v1/chat/completions",
    call.authorization,call.content_type,call.host,std::move(*body)},
    compact ? static_cast<Responder&>(summary) : adapter);
}

namespace protocol {
void Adapter::emit(std::string_view type,std::string fields) {
  if (!connected_) return;
  if (!messages_) fields+=",\"sequence_number\":"+std::to_string(sequence_++);
  connected_=target_.named_event(type,"{\"type\":"+json_quote(type)+fields+"}");
}

bool Adapter::error(int code,std::string_view reason,std::string_view detail) {
  failed_=true;
  const auto type=code>=500 ? (messages_?"api_error":"server_error") : "invalid_request_error";
  auto error="{\"type\":"+json_quote(type)+",\"message\":"+json_quote(reason);
  if (!messages_) error+=",\"code\":"+(detail.empty()?"null":json_quote(detail));
  error+="}";
  if (!streaming_) return target_.send(code,"application/json",std::string(messages_?"{\"type\":\"error\",":"{")+
      "\"error\":"+error+"}");
  if (messages_) emit("error",",\"error\":"+error);
  else emit("error",",\"code\":"+json_quote(detail.empty()?type:detail)+",\"message\":"+json_quote(reason)+",\"param\":null");
  return false;
}

bool Adapter::send(int code,std::string_view,std::string_view data) {
  if (code!=200) {
    simdjson::dom::parser parser;
    Element value;
    if (parser.parse(data.data(),data.size())["error"].get(value)) return error(code,"request failed");
    return error(code,text(value,"message"),text(value,"code"));
  }
  if (!consume(data)) return false;
  if (failed_) return true;
  std::string body;
  if (counting_) {
    body=std::string(messages_?"{":"{\"object\":\"response.input_tokens\",")+"\"input_tokens\":"+std::to_string(input_)+"}";
  } else body=messages_?message(false):response(false);
  return target_.send(200,"application/json",body);
}

bool Adapter::event(std::string_view data) {
  if (data!="[DONE]") return consume(data);
  close_block();
  if (messages_) message_finish();
  else emit(finish_=="length"?"response.incomplete":"response.completed",",\"response\":"+response(false));
  return connected_;
}

bool Adapter::consume(std::string_view data) {
  simdjson::dom::parser parser;
  Element root;
  if (parser.parse(data.data(),data.size()).get(root)) return error(500,"invalid chat reply");
  if (const auto failed=field(root,"error")) return error(500,text(*failed,"message"),text(*failed,"code"));
  if (counting_) {
    if (root["prompt_tokens"].get(input_)) return error(500,"invalid token count");
    return true;
  }
  if (!started_) {
    started_=true;
    id_=(messages_?"msg_":"resp_")+std::string(text(root,"id"));
    model_=text(root,"model");
    if (root["created"].get(created_)) return error(500,"invalid chat reply time");
    if (streaming_) {
      if (messages_) emit("message_start",",\"message\":"+message(true));
      else {
        const auto initial=",\"response\":"+response(true);
        emit("response.created",initial);
        emit("response.in_progress",initial);
      }
    }
  }
  if (const auto usage=field(root,"usage")) {
    if ((*usage)["prompt_tokens"].get(input_) || (*usage)["completion_tokens"].get(output_))
      return error(500,"invalid token usage");
    uint64_t cached=0;
    if (!(*usage)["prompt_tokens_details"]["cached_tokens"].get(cached)) cached_=cached;
    uint64_t reasoning=0;
    if (!(*usage)["completion_tokens_details"]["reasoning_tokens"].get(reasoning)) reasoning_=reasoning;
  }
  Array choices;
  if (root["choices"].get(choices)) return error(500,"invalid chat choices");
  for (auto choice:choices) {
    Element item;
    if (choice[streaming_?"delta":"message"].get(item)) return error(500,"missing chat output");
    if (const auto reason=text(choice,"finish_reason");!reason.empty()) finish_=reason;
    add(Kind::reasoning,text(item,"reasoning_content"));
    std::string scores;
    Array rows;
    if (!messages_ && !choice["logprobs"]["content"].get(rows))
      for (auto row:rows) append(scores,simdjson::minify(row));
    add(Kind::text,text(item,"content"),{},{},scores);
    Array calls;
    // The generation path validates each complete call before releasing its delta.
    if (!item["tool_calls"].get(calls)) for (auto tool:calls) {
      Element function;
      if (tool["function"].get(function)) return error(500,"invalid tool call");
      add(Kind::call,text(function,"arguments"),text(function,"name"),text(tool,"id"));
    }
  }
  return connected_;
}

void Adapter::close_block() {
  if (!open_) return;
  if (streaming_) {
    if (messages_) message_block(blocks_.back(),{},false,true);
    else response_block(blocks_.back(),{},false,true);
  }
  open_=false;
}

void Adapter::add(Kind kind,std::string_view body,std::string_view name,std::string_view call_id,std::string_view scores) {
  if (!connected_ || body.empty()) return;
  const bool start=!open_ || blocks_.back().kind!=kind || kind==Kind::call;
  if (start) {
    close_block();
    blocks_.push_back({kind,{},std::string(name),std::string(call_id),{}});
    open_=true;
  }
  auto& block=blocks_.back();
  block.body+=body;
  if (!scores.empty()) {
    if (!block.scores.empty()) block.scores+=',';
    block.scores+=scores;
  }
  if (streaming_) {
    if (messages_) message_block(block,body,start,false);
    else response_block(block,body,start,false,scores);
  }
  if (kind==Kind::call) close_block();
}
}
}
