// HTTP/API semantics with a scripted CPU model; GPU selection is tested separately.
#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "serve/json.hpp"
#include "core/test_support.hpp"
#include <iostream>

using namespace zero;
using namespace zero::serve;
namespace {
class Script final : public ServeModel {
 public:
  std::string output,encoded;
  SamplingParams params;
  bool constrained=false;
  uint32_t width=0;
  size_t configurations=0;
  Status configure(const SamplingParams& p) override {params=p;at_=0;return {};}
  Status constrain(const ByteGrammar* p) override {constrained=p!=nullptr;++configurations;return {};}
  Status feed(std::span<const uint32_t> input,size_t) override {position_+=uint32_t(input.size());return {};}
  Result<int32_t> select(std::span<const uint32_t> input) override {ZERO_CHECK(feed(input,0));return next();}
  Status rewind(uint32_t position) override {
    if(position>position_)return failure("script cannot rewind forward");
    position_=position;return {};
  }
  uint32_t draft_width() const override {return width;}
  Result<std::vector<uint32_t>> draft(uint32_t) override {
    std::vector<uint32_t> result;
    for(uint32_t i=0;i<width;++i){const auto token=uint32_t(next());result.push_back(token);if(token==256)break;}
    position_+=uint32_t(result.size());return result;
  }
 private:
  int32_t next(){return at_<output.size()?int32_t(uint8_t(output[at_++])):256;}
  size_t at_=0;
  uint32_t position_=0;
};
const std::string tools=R"([{"type":"function","function":{"name":"weather","parameters":{"type":"object",
  "properties":{"city":{"type":"string"}},"required":["city"],"additionalProperties":false}}},
  {"type":"function","function":{"name":"calculate","parameters":{"type":"object",
  "properties":{"expression":{"type":"string"}},"required":["expression"],"additionalProperties":false}}}])";
ApiTestReply post(ServeApi& api,Script& model,std::string output,std::string messages,
    std::string fields,bool stream,int status=200) {
  model.output=std::move(output);ApiTestResponse response;
  const std::string body="{\"messages\":"+messages+",\"stream\":"+(stream?"true":"false")+
      ",\"stream_options\":{\"include_usage\":true},\"max_tokens\":2048,"+fields+"}";
  api.handle({"POST","/v1/chat/completions","","application/json","localhost",body},response);
  test_require(response.status==status,"unexpected HTTP status: "+response.body);
  const auto reply=test_value(response.reply());
  if(stream){test_require(response.ended,"SSE must close");test_require(reply.done!=reply.error,"SSE success/error termination");}
  return reply;
}
void run(bool stream,uint32_t width,double temperature) {
  auto engine=fake_engine(131072);auto script=std::make_unique<Script>();auto* model=script.get();model->width=width;
  auto encode=engine.encode_chat;
  engine.encode_chat=[model,encode](const std::string& text){model->encoded=text;return encode(text);};
  engine.model=std::move(script);ApiOptions policy;policy.constrain_tools=true;
  ServeApi api(std::move(engine),policy);
  const std::string sampling="\"temperature\":"+std::to_string(temperature)+",\"seed\":123";
  const std::string user=R"([{"role":"user","content":"Weather in Paris, then calculate 2+3."}])";
  auto first=post(api,*model,R"({"name":"weather","parameters":{"city":"Paris"}})",user,
      sampling+",\"tools\":"+tools+",\"tool_choice\":\"required\"",stream);
  test_require(first.finish=="tool_calls"&&first.calls.size()==1&&first.calls[0].name=="weather"&&
      first.calls[0].arguments==R"({"city":"Paris"})"&&!first.calls[0].id.empty(),"required weather call");
  test_require(model->constrained&&model->params.temperature==temperature&&model->params.seed==123,"selection configuration");
  auto history=user.substr(0,user.size()-1)+",{\"role\":\"assistant\",\"content\":null,\"tool_calls\":[{\"id\":"+
      json_quote(first.calls[0].id)+",\"type\":\"function\",\"function\":{\"name\":\"weather\",\"arguments\":"+
      json_quote(first.calls[0].arguments)+"}}]},{\"role\":\"tool\",\"tool_call_id\":"+
      json_quote(first.calls[0].id)+",\"content\":\"23 C\"}]";
  auto second=post(api,*model,R"({"name":"calculate","parameters":{"expression":"2+3"}})",history,
      sampling+",\"tools\":"+tools+R"(,"tool_choice":{"type":"function","function":{"name":"calculate"}})",stream);
  test_require(second.calls.size()==1&&second.calls[0].name=="calculate"&&second.calls[0].id!=first.calls[0].id,"named call after tool result");
  test_require(model->encoded.find(first.calls[0].id)!=std::string::npos&&model->encoded.find("23 C")!=std::string::npos,
      "tool result and call ID survive prompt serialization");
  history=history.substr(0,history.size()-1)+",{\"role\":\"assistant\",\"content\":null,\"tool_calls\":[{\"id\":"+
      json_quote(second.calls[0].id)+",\"type\":\"function\",\"function\":{\"name\":\"calculate\",\"arguments\":"+
      json_quote(second.calls[0].arguments)+"}}]},{\"role\":\"tool\",\"tool_call_id\":"+
      json_quote(second.calls[0].id)+",\"content\":\"7 (fixture override)\"}]";
  auto final=post(api,*model,R"({"content":{"answer":7,"city":"Paris"}})",history,sampling+",\"tools\":"+tools+
      R"(,"response_format":{"type":"json_schema","json_schema":{"name":"report","schema":{"type":"object","properties":{"answer":{"const":7},"city":{"const":"Paris"}},"required":["answer","city"],"additionalProperties":false}}})",stream);
  test_require(final.finish=="stop"&&final.calls.empty()&&final.content==R"({"answer":7,"city":"Paris"})","structured final answer with tools offered");
  test_require(model->encoded.find(second.calls[0].id)!=std::string::npos&&model->encoded.find("7 (fixture override)")!=std::string::npos,
      "a second tool result, including an override, survives the next prompt");
  auto invalid=post(api,*model,R"({"name":"weather","parameters":{"city":3}})",user,sampling+",\"tools\":"+tools,stream,stream?200:500);
  test_require(invalid.error&&invalid.calls.empty(),"invalid arguments never reach client execution");
  auto plain=post(api,*model,"hello",user,sampling+",\"tools\":"+tools+",\"tool_choice\":\"none\"",stream);
  test_require(plain.finish=="stop"&&plain.content=="hello"&&plain.calls.empty()&&!model->constrained,"none clears grammar after failure");
  auto raw=post(api,*model,"true",user,sampling+R"(,"response_format":{"type":"json_schema","json_schema":{"name":"ok","schema":{"type":"boolean"}}})",stream);
  test_require(raw.content=="true"&&raw.calls.empty()&&model->constrained,"raw JSON after unconstrained reply");
}
}
int main(){for(bool stream:{false,true})for(uint32_t width:{0u,3u})for(double temp:{0.,0.7})run(stream,width,temp);
  std::cout<<"8 stream/draft/sampling combinations, 48 API requests passed\n";}
