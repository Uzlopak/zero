#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"
#include <simdjson.h>

using namespace zero;
using namespace zero::serve;
namespace {
constexpr auto count_path="/v1/chat/completions/count_tokens";
ApiTestResponse post(ServeApi& api,std::string path,std::string body,std::string key="Bearer key") {
  ApiTestResponse out;
  api.handle({"POST",path,key,"application/json","localhost",body},out);
  return out;
}
std::string get(ServeApi& api,std::string path) {
  ApiTestResponse out;
  api.handle({"GET",path,"Bearer key","","localhost",""},out);
  test_require(out.status==200,"read state");
  return out.body;
}
void inspect() {
  ApiOptions options;
  options.api_key="key";
  ServeApi api(fake_engine(32),options);
  const auto initial=get(api,"/slots");
  for(const auto path:{count_path,"/apply-template","/detokenize"}) {
    test_require(post(api,path,"{}","").status==401,"protected endpoint");
    test_require(post(api,path,"{}").status==400,"missing required fields");
  }
  const auto body=R"({"messages":[{"role":"user","content":"Hi😃"}],"stream":true})";
  const auto count=post(api,count_path,body);
  test_require(count.status==200 && count.events.empty() &&
      count.body==R"({"prompt_tokens":7,"context_length":32,"remaining_tokens":25})","count formatted bytes with answer marker");
  test_require(post(api,"/apply-template",body).body==R"({"prompt":"Hi😃"})","inspect formatted input");
  test_require(post(api,"/detokenize",R"({"tokens":[72,105,240,159,152,131]})").body==R"({"content":"Hi😃"})",
               "detokenize joins byte fragments");
  for(const auto item:{"-1","1.5","false","2147483648","262",R"("Hi")"})
    test_require(post(api,"/detokenize",std::string(R"({"tokens":[)")+item+"]}").status==400,"reject invalid token");
  const auto over=post(api,count_path,R"({"messages":[{"role":"user","content":"123456789012345678901234567890123"}]})");
  test_require(over.status==200 && over.body.contains(R"("remaining_tokens":0)"),"count even when over context");
  test_require(get(api,"/slots")==initial && get(api,"/requests")=="[]","inspection leaves sessions alone");
}
void parity() {
  auto engine=fake_engine(8192);
  const auto encode=engine.encode_chat;
  engine.encode_chat=[encode](const std::string& request) -> Result<ChatRequest> {
    ZERO_ASSIGN(chat,encode(request));
    if(request.contains("weather"))chat.tokens.insert(chat.tokens.begin(),3,1);
    return chat;
  };
  ServeApi api(std::move(engine),{});
  const auto body=R"({"messages":[{"role":"user","content":"Hello"}],"tools":[{"type":"function","function":{"name":"weather","parameters":{"type":"object","properties":{}}}}]})";
  for(int i=0;i<2;++i) {
    const auto count=post(api,count_path,body);
    const auto reply=post(api,"/v1/chat/completions",body);
    simdjson::dom::parser a,b;
    uint64_t tokens=0,actual=0;
    test_require(count.status==200 && reply.status==200 && !a.parse(count.body)["prompt_tokens"].get(tokens) &&
        !b.parse(reply.body)["usage"]["prompt_tokens"].get(actual) && tokens==9 && tokens==actual,"usage includes tools and cache");
  }
}
}
int main() { inspect(); parity(); }
