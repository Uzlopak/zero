#include "serve/response_test_fixture.hpp"
#include <simdjson.h>

namespace zero::serve {
Result<ApiTestReply> ApiTestResponse::reply() const {
  ApiTestReply result;
  const auto consume=[&](std::string_view text,bool stream)->Status {
    if(text=="[DONE]"){result.done=true;return {};}
    simdjson::dom::parser parser;
    simdjson::dom::element root,value;
    if(parser.parse(text).get(root))return failure("invalid response JSON");
    if(!root["error"].get(value)){result.error=true;return {};}
    simdjson::dom::array choices;
    if(root["choices"].get(choices))return failure("response has no choices");
    if(!choices.size())return {}; // streamed usage-only event
    const auto choice=*choices.begin();
    std::string_view finish;
    if(!choice["finish_reason"].get(finish))result.finish=finish;
    std::string_view raw_piece;
    if(!choice["text"].get(raw_piece))result.content+=raw_piece;
    const auto message=choice[stream?"delta":"message"];
    const auto append=[&](const char* key,std::string& output){
      std::string_view piece;if(!message[key].get(piece))output+=piece;
    };
    append("content",result.content);append("reasoning_content",result.reasoning);
    simdjson::dom::array calls;
    if(!message["tool_calls"].get(calls)) {
      size_t sequential=0;
      for(const auto call:calls) {
        uint64_t index=sequential++;
        if(stream&&call["index"].get(index))return failure("streamed call has no index");
        if(index>=16)return failure("too many tool calls in a test response");
        if(result.calls.size()<=index)result.calls.resize(size_t(index)+1);
        auto& out=result.calls[size_t(index)];std::string_view part;
        if(!call["id"].get(part))out.id+=part;
        if(!call["function"]["name"].get(part))out.name+=part;
        if(!call["function"]["arguments"].get(part))out.arguments+=part;
      }
    }
    return {};
  };
  if(!body.empty())ZERO_CHECK(consume(body,false));
  for(const auto& event:events)ZERO_CHECK(consume(event,true));
  return result;
}
}
