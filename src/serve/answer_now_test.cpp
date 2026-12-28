// POST /v1/chat/completions/control: "answer now" ends a running reply's thinking.
#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"
#include <simdjson.h>

using namespace zero;
using namespace zero::serve;

namespace {
constexpr int32_t close_id=258, stop_id=256;  // the fake engine's "</think>" and end of turn
struct Script final:ServeModel {
  uint32_t width=0;
  bool forced=false;
  std::string answer="abcOK";
  size_t at=0;
  Status configure(const SamplingParams&) override {at=0;return {};}
  Status force_token(std::optional<uint32_t> id) override {
    if (id && *id!=close_id) return failure("wrong close token");
    forced=id.has_value();return {};
  }
  Status constrain(const ByteGrammar*) override {return {};}
  Status feed(std::span<const uint32_t>,size_t) override {return {};}
  Status rewind(uint32_t) override {return {};}
  uint32_t draft_width() const override {return width;}
  Result<int32_t> select(std::span<const uint32_t>) override {
    if (forced) return close_id;
    return at<answer.size() ? int32_t(answer[at++]) : stop_id;
  }
  Result<std::vector<uint32_t>> draft(uint32_t id) override {return draft(id,width);}
  Result<std::vector<uint32_t>> draft(uint32_t,uint32_t cap) override {
    std::vector<uint32_t> tokens;
    for (uint32_t i=0;i<=cap;++i) {
      ZERO_ASSIGN(token,select({}));
      tokens.push_back(uint32_t(token));
      if (token==stop_id) break;
    }
    return tokens;
  }
};

struct Answer { int status; bool success; };
Answer ask(ServeApi& api,const std::string& body) {
  ApiTestResponse reply;
  api.handle({"POST","/v1/chat/completions/control","","application/json","localhost",body},reply);
  simdjson::dom::parser parser;
  bool success=false;
  if (reply.status==200) test_require(!parser.parse(reply.body)["success"].get(success),"a success field");
  return {reply.status,success};
}
std::string control(std::string_view id) {
  return R"({"action":"reasoning_end","id":")"+std::string(id)+"\"}";
}

// Presses "answer now" as soon as the first thought arrives, as the web page does.
struct Impatient final:ApiTestResponse {
  ServeApi* api=nullptr;
  std::string id;
  std::optional<Answer> answer;
  bool event(std::string_view text) override {
    ApiTestResponse::event(text);
    if (!answer && text.find("\"reasoning_content\"")!=text.npos) {
      simdjson::dom::parser parser;
      std::string_view found;
      test_require(!parser.parse(text)["id"].get(found),"the stream names its completion");
      id=found;
      answer=ask(*api,control(id));
    }
    return true;
  }
};

void run(uint32_t width) {
  auto engine=fake_engine(8192);
  engine.parser=[](const ChatRequest&,const ApiRequest& request){return tagged_parser({},request.thinking);};
  auto script=std::make_unique<Script>();
  auto* model=script.get();
  model->width=width;
  engine.model=std::move(script);
  ApiOptions options;
  options.thinking=true;
  ServeApi api(std::move(engine),options);
  const auto reply=[&](const std::string& fields) {
    Impatient response;
    response.api=&api;
    const std::string body=R"({"messages":[{"role":"user","content":"Hi"}],"stream":true)"+fields+"}";
    api.handle({"POST","/v1/chat/completions","","application/json","localhost",body},response);
    test_require(response.status==200 && response.ended && !model->forced,"the reply ends and the model is released");
    const auto out=test_value(response.reply());
    test_require(!out.error && out.done,"successful generation");
    test_require(response.answer.has_value() && response.answer->status==200,"the control request is answered");
    test_require(!ask(api,control(response.id)).success,"a finished reply cannot be ended");
    return std::pair(out,response.answer->success);
  };
  auto [ended,accepted]=reply(R"(,"reasoning_control":true)");
  test_require(accepted && ended.reasoning=="a" && ended.content=="bcOK","thinking ends at the next token");
  std::tie(ended,accepted)=reply(R"(,"reasoning_control":true,"reasoning_budget":4)");
  test_require(accepted && ended.reasoning=="a" && ended.content=="bcOK","before its budget is spent");
  std::tie(ended,accepted)=reply("");
  test_require(!accepted && ended.reasoning=="abcOK" && ended.content.empty(),"only a reply that asked for it");

  test_require(!ask(api,control("chatcmpl-none")).success,"an unknown reply");
  test_require(ask(api,R"({"action":"stop","id":"x"})").status==400,"an unknown action");
  test_require(ask(api,R"({"action":"reasoning_end"})").status==400,"a missing id");
  test_require(ask(api,"[]").status==400,"not an object");
}
}

int main() {
  test_require(!parse_chat_request(R"({"messages":[{"role":"user","content":"x"}],"reasoning_control":1})",{}),
               "reasoning_control is a boolean");
  for (const auto width:{0u,3u,7u}) run(width);
}
