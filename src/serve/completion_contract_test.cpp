// Functional adaptations of llama.cpp completion/chat/context/metrics tests.
#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "serve/json.hpp"
#include "core/test_support.hpp"
#include <array>
#include <cmath>
#include <iostream>
#include <simdjson.h>

using namespace zero;
using namespace zero::serve;
namespace {
ApiTestResponse complete(ServeApi& api,bool chat,std::string_view prompt,std::string_view fields,bool stream) {
  const std::string input=chat?"\"messages\":[{\"role\":\"user\",\"content\":"+json_quote(prompt)+"}]":"\"prompt\":"+json_quote(prompt);
  ApiTestResponse response;
  api.handle({"POST",chat?"/v1/chat/completions":"/v1/completions","","application/json","localhost",
      "{"+input+",\"stream\":"+(stream?"true":"false")+",\"stream_options\":{\"include_usage\":true}"+
      (fields.empty()?"":","+std::string(fields))+"}"},response);
  return response;
}
std::array<uint64_t,3> usage(const ApiTestResponse& response) {
  std::array<uint64_t,3> result{};size_t found=0;
  std::vector<std::string> frames=response.events;if(!response.body.empty())frames.push_back(response.body);
  std::string id;uint64_t created=0;
  for(const auto& frame:frames) {
    if(frame=="[DONE]")continue;
    simdjson::dom::parser parser;simdjson::dom::element root,value;
    test_require(!parser.parse(frame).get(root),"response frame must be JSON");
    std::string_view current,object,model;uint64_t timestamp=0;
    test_require(!root["id"].get(current)&&!current.empty()&&!root["object"].get(object)&&
        !root["model"].get(model)&&model=="zero-fake"&&!root["created"].get(timestamp),"standard response fields");
    if(id.empty()){id=current;created=timestamp;}
    test_require(current==id&&timestamp==created,"stream identity and timestamp must be stable");
    if(!root["usage"].get(value)&&!value.is_null()) {
      test_require(!value["prompt_tokens"].get(result[0])&&!value["completion_tokens"].get(result[1])&&
          !value["total_tokens"].get(result[2])&&result[2]==result[0]+result[1],"usage sums");++found;
      uint64_t cached=0,read=0,predicted=0;
      test_require(!value["prompt_tokens_details"]["cached_tokens"].get(cached)&&cached<result[0]&&
          !root["timings"]["cache_n"].get(read)&&read==cached&&
          !root["timings"]["prompt_n"].get(read)&&read+cached==result[0]&&
          !root["timings"]["predicted_n"].get(predicted)&&predicted==result[1],"cache and timing token accounting");
      for(const char* key:{"prompt_ms","predicted_ms","prompt_per_second","predicted_per_second"}) {
        double number=-1;test_require(!root["timings"][key].get(number)&&std::isfinite(number)&&number>=0,"finite timings");
      }
    }
  }
  test_require(found==1,"exactly one usage result");return result;
}
void generation() {
  for(bool chat:{false,true})for(bool stream:{false,true}) {
    ServeApi api(fake_engine(256),{});
    for(const std::string prompt:{std::string("Hello world"),std::string("Bäume 妈 🤗\nnext"),std::string("a\0b",3)}) {
      const auto response=complete(api,chat,prompt,R"("seed":42,"temperature":0.7,"top_p":0.8,"repeat_penalty":1.1,"repeat_last_n":-1,"presence_penalty":1,"frequency_penalty":0.5)",stream);
      test_require(response.status==200,"ordinary generation succeeds");
      const auto reply=test_value(response.reply());
      test_require(reply.content==prompt&&reply.finish=="stop"&&reply.calls.empty(),"chat/raw generation reaches EOS");
      test_require(!stream||(response.ended&&reply.done),"SSE completes");
      const auto counts=usage(response);test_require(counts[1]==prompt.size(),"byte fixture token count");
    }
    const auto invalid=complete(api,chat,"hello",R"("repeat_last_n":0,"repeat_penalty":0)",stream);
    test_require(invalid.status==400&&invalid.events.empty(),"invalid penalty rejected before streaming even with disabled window");
    for(const std::string_view limit:{R"("max_tokens":2)",R"("max_completion_tokens":2)"}) {
      const auto response=complete(api,chat,"abcdef",limit,stream);const auto reply=test_value(response.reply());
      test_require(reply.content=="ab"&&reply.finish=="length"&&usage(response)[1]==2,"both token-limit spellings");
    }
    for(const auto& pair:std::array<std::pair<std::string,std::string>,4>{{
      {"prefix END suffix","prefix "},{"prefix EN","prefix EN"},{"xxababa tail","xx"},{"abc😀tail","abc"}}}) {
      const auto stops=pair.first.starts_with("xx")?R"("stop":["aba","ab"])":pair.first.starts_with("abc")?R"("stop":"😀")":R"("stop":"END")";
      const auto reply=test_value(complete(api,chat,pair.first,stops,stream).reply());
      test_require(reply.content==pair.second&&reply.finish=="stop","stop matching and unmatched-prefix release");
    }
    const auto partial=test_value(complete(api,chat,"éX",R"("max_tokens":1)",stream).reply());
    test_require(partial.finish=="length"&&simdjson::validate_utf8(partial.content),"truncated UTF-8 remains valid JSON text");
  }
}
void context() {
  for(bool chat:{false,true})for(bool stream:{false,true}) {
    ServeApi api(fake_engine(8),{});
    const auto edge=complete(api,chat,"abcdef",R"("max_tokens":99)",stream);
    const auto reply=test_value(edge.reply());
    if(reply.content!="a")std::cerr<<"context=8, seven prompt tokens, got "<<reply.content<<'\n';
    test_require(edge.status==200&&reply.content=="a"&&reply.finish=="length"&&usage(edge)[2]==8,"generation stops exactly at capacity");
    for(const std::string_view prompt:{"abcdefg","abcdefghijk"}) {
      const auto rejected=complete(api,chat,prompt,{},stream);
      test_require(rejected.status==400&&rejected.events.empty()&&!rejected.ended&&
          rejected.body.contains("context_length_exceeded"),"full/overflow context fails before SSE begins");
    }
    const auto recovered=test_value(complete(api,chat,"z",{},stream).reply());
    test_require(recovered.content=="z"&&recovered.finish=="stop","request after overflow succeeds");
  }
}
}
int main(){generation();context();std::cout<<"chat/raw generation, stream parity, stops, usage and context contracts passed\n";}
