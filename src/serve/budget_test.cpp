#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"
#include <simdjson.h>
using namespace zero;
using namespace zero::serve;

namespace {
constexpr int32_t close_id=300;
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
    if(forced)return close_id;
    if(at>=answer.size())return 256;
    const auto c=answer[at++];return c=='#'?close_id:int32_t(c);
  }
  Result<std::vector<uint32_t>> draft(uint32_t id) override {return draft(id,width);}
  Result<std::vector<uint32_t>> draft(uint32_t,uint32_t cap) override {
    std::vector<uint32_t> tokens;
    for(uint32_t i=0;i<=cap;++i){ZERO_ASSIGN(t,select({}));tokens.push_back(uint32_t(t));if(t==256)break;}
    return tokens;
  }
};
void run(uint32_t width,bool streaming) {
  auto engine=fake_engine(8192);
  engine.reasoning_end=close_id;
  engine.piece=[piece=engine.piece](int32_t id)->Result<std::string>{
    if(id==close_id)return std::string("</think>");
    return piece(id);
  };
  engine.parser=[](const ChatRequest&,const ApiRequest&){return tagged_parser({},true);};
  auto script=std::make_unique<Script>();
  auto* model=script.get();model->width=width;engine.model=std::move(script);
  ApiOptions options;options.thinking=true;options.sampling.reasoning_budget=3;
  ServeApi api(std::move(engine),options);
  const auto reply=[&](std::string fields,uint64_t total,uint64_t thinking) {
    ApiTestResponse r;
    const std::string body=R"({"messages":[{"role":"user","content":"Hi"}],"stream_options":{"include_usage":true},"stream":)"+
        std::string(streaming?"true":"false")+fields+"}";
    api.handle({"POST","/v1/chat/completions","","application/json","localhost",body},r);
    test_require(r.status==200&&!model->forced,"closing filter released");
    const auto out=test_value(r.reply());
    test_require(!out.error && (!streaming || (r.ended && out.done)),"successful generation");
    simdjson::dom::parser parser;
    uint64_t count=0,reason=0;
    test_require(!streaming||r.events.size()>=2,"missing usage event");
    auto usage=parser.parse(streaming?r.events[r.events.size()-2]:r.body)["usage"];
    test_require(!usage["completion_tokens"].get(count)&&!usage["completion_tokens_details"]["reasoning_tokens"].get(reason)
        &&count==total&&reason==thinking,"closing marker counts once and is excluded from reasoning");
    return out;
  };
  auto r=reply("",6,3);
  test_require(r.reasoning=="abc" && r.content=="OK","server budget within a speculative pass");
  r=reply(R"(,"reasoning_budget":0)",6,0);
  test_require(r.reasoning.empty() && r.content=="abcOK","immediate close");
  r=reply(R"(,"reasoning_budget":2,"max_tokens":3)",3,2);
  test_require(r.reasoning=="ab" && r.content.empty() && r.finish=="length","outer budget includes marker");
  model->answer="a</think>done";
  r=reply(R"(,"reasoning_budget":10)",13,8);
  test_require(r.reasoning=="a" && r.content=="done","a split closing marker cancels the budget");
  model->answer="a#done";
  r=reply(R"(,"reasoning_budget":-1)",6,1);
  test_require(r.reasoning=="a" && r.content=="done","unlimited override");
  r=reply("",6,1);
  test_require(r.reasoning=="a" && r.content=="done","natural early close cancels limit");
  model->answer="ab{\"name\":\"ping\",\"parameters\":{}}";
  const std::string tools=R"(,"reasoning_budget":2,"tools":[{"function":{"name":"ping"}}],"tool_choice":"required")";
  r=reply(tools,model->answer.size()+1,2);
  test_require(r.calls.size()==1 && r.calls[0].name=="ping" && r.finish=="tool_calls","complete constrained tool");
  r=reply(tools+R"(,"max_tokens":10)",10,2);
  test_require(r.calls.empty() && r.finish=="length","unfinished tool remains private");
}
}
int main() {
  for(const auto value:{"-2","4294967296","true","0.1",R"("1")"})
    test_require(!parse_chat_request(std::string(R"({"messages":[{"role":"user","content":"x"}],"reasoning_budget":)")+value+"}",{}),
                 "invalid reasoning budget");
  for(bool stream:{true,false})for(auto width:{0u,3u,7u})run(width,stream);
}
