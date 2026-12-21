#include "bench/agent_replay.hpp"
#include <format>
#include <simdjson.h>

namespace zero::agent {
namespace {
struct Response final:serve::Responder {
  explicit Response(Row& r):row(r) {}
  Row& row;
  std::string error,usage;
  int code=0;
  bool done=false;
  bool send(int status,std::string_view,std::string_view body) override {
    code=status;error=body;return true;
  }
  bool begin_stream() override {code=200;return true;}
  void prompt_tokens(uint32_t n) override {row.result.prompt_tokens=n;row.ready=Clock::now();}
  bool alive() override {return !row.cancelled;}
  bool event(std::string_view data) override {
    if(data=="[DONE]") done=true;
    else if(data.starts_with("{\"error\"")) error=data;
    else if(data.contains("\"timings\":")) usage=data;
    else if(data.contains("\"finish_reason\":\"")) {
      row.finish=data.contains("\"finish_reason\":\"length\"")?"length":
         data.contains("\"finish_reason\":\"tool_calls\"")?"tool_calls":"stop";
    } else if(row.first==Time{} && (data.contains("\"content\":") || data.contains("\"reasoning_content\":") ||
                                     data.contains("\"tool_calls\":"))) row.first=Clock::now();
    return alive();
  }
  void end_stream() override {}
};
}
Status Replay::clear_slots() {
  if(slots_) {
    for(size_t i=0;i<slots_->size();++i) {
      auto lease=slots_->control(i);
      if(!lease) return failure("busy slot during cold replay");
      ZERO_CHECK(lease->session().erase_slot());
    }
  } else for(size_t i=0;i<api_->sequence_count();++i) {
    Row unused;Response out(unused);
    api_->handle({"POST","/slots/"+std::to_string(i)+"?action=erase",auth_,"application/json","localhost","{}"},out);
    if(out.code!=200) return failure("cold erase failed: "+out.error);
  }
  return {};
}
Status Replay::api_request(const Turn& t,Row& row,bool diagnostics) {
  Response response(row);
  const auto tools=t.tools.empty()?std::string():",\"tools\":"+t.tools;
  const auto body=std::format(R"({{"messages":{}{},"session_id":"{}","temperature":{},"seed":{},"max_tokens":{},"stream":true,"stream_options":{{"include_usage":true}}}})",
                              t.messages,tools,t.session,t.temperature,t.seed,t.limit);
  api_->handle({"POST","/v1/chat/completions",auth_,"application/json","localhost",body},response);
  if(t.reject && response.code==400 && response.error.contains("context_length_exceeded")) {
    row.rejected=true;row.finish="rejected";return {};
  }
  if(t.reject || response.code!=200 || !response.error.empty()) return failure("chat request failed: "+response.error);
  if(row.cancelled) {row.finish="cancelled";return {};}
  if(!response.done || row.finish.empty()) return failure("incomplete chat stream");
  simdjson::dom::parser parser;
  simdjson::dom::element root;
  uint64_t cached,prompt,output;
  if(parser.parse(response.usage).get(root) || root["timings"]["cache_n"].get(cached) ||
     root["usage"]["prompt_tokens"].get(prompt) || root["usage"]["completion_tokens"].get(output) ||
     cached>prompt || prompt!=row.result.prompt_tokens || output>t.limit ||
     (diagnostics && (output!=row.ids.size() || cached!=row.result.cached_tokens)))
    return failure("inconsistent usage in chat stream");
  row.result.cached_tokens=uint32_t(cached);row.result.completion_tokens=uint32_t(output);
  return {};
}
}
