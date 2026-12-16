#include "serve/reply.hpp"
#include "serve/json.hpp"
#include "core/test_support.hpp"
#include <iostream>

using namespace zero;
using namespace zero::serve;
namespace {
Result<ReplyDelta> feed(ReplyParser& parser,std::string_view bytes,bool truncated=false) {
  ReplyDelta result;
  const auto append=[&](ReplyDelta value) {
    test_require(utf8_complete(value.content)==value.content.size(),"content splits must preserve UTF-8");
    test_require(utf8_complete(value.reasoning)==value.reasoning.size(),"reasoning splits must preserve UTF-8");
    result.content+=value.content; result.reasoning+=value.reasoning;
    for(auto& call:value.calls)result.calls.push_back(std::move(call));
  };
  for(char byte:bytes) { ZERO_ASSIGN(delta,parser.push(uint8_t(byte),std::string_view(&byte,1))); append(std::move(delta)); }
  ZERO_ASSIGN(last,parser.finish(truncated)); append(std::move(last));
  return result;
}
const std::string tool_request=R"({"messages":[{"role":"user","content":"act"}],"tools":[{"function":{"name":"run","strict":true,
  "parameters":{"type":"object","properties":{"command":{"type":"string"}},"required":["command"],"additionalProperties":false}}}]})";
void tool_calls() {
  const auto request=test_value(parse_chat_request(tool_request,{}));
  auto parser=test_value(constrained_parser(request));
  const auto result=test_value(feed(*parser,R"({"name":"run","parameters":{"command":"echo é"}})"));
  test_require(result.content.empty() && result.calls.size()==1 && result.calls[0].name=="run" &&
      result.calls[0].arguments==R"({"command":"echo é"})","structured tool envelope becomes a normal API call");
  auto answer=test_value(constrained_parser(request));
  test_require(test_value(feed(*answer,R"({"final_answer":"done"})")).content=="done","auto final answers are unwrapped");
  for(const auto* invalid:{R"({"name":"unknown","parameters":{}})",R"({"name":"run","parameters":{}})",R"({"name":"run","parameters":)"}) {
    auto broken=test_value(constrained_parser(request)); test_require(!feed(*broken,invalid),"invalid output must fail final validation");
  }
  auto partial=test_value(constrained_parser(request));
  test_require(test_value(feed(*partial,R"({"name":"run","parameters":)",true)).calls.empty(),"a cut-off envelope must not execute a call");
}
void json_and_reasoning() {
  const auto request=test_value(parse_chat_request(R"({"messages":[{"role":"user","content":"answer"}],"enable_thinking":true,
    "response_format":{"type":"json_schema","json_schema":{"name":"answer","schema":{"type":"boolean"}}}})",{}));
  auto parser=test_value(constrained_parser(request));
  const auto result=test_value(feed(*parser,"réason\n</think>\ntrue"));
  test_require(result.reasoning=="réason\n" && result.content=="\ntrue","reasoning and JSON content remain separate");
  auto partial=test_value(constrained_parser(request));
  test_require(test_value(feed(*partial,"still thinking",true)).content.empty(),"reasoning truncation is explicit");
  auto invalid=test_value(constrained_parser(request));
  test_require(!feed(*invalid,"reason</think>\"false\""),"JSON output has a final independent schema check");
  const auto combined=test_value(parse_chat_request(R"({"messages":[{"role":"user","content":"answer"}],
    "tools":[{"function":{"name":"ping"}}],"response_format":{"type":"json_schema","json_schema":{"name":"x","schema":{"type":"boolean"}}}})",{}));
  auto answer=test_value(constrained_parser(combined));
  test_require(test_value(feed(*answer,R"({"content":true})")).content=="true","tools and a JSON final answer can coexist");
}
}
int main() { tool_calls();json_and_reasoning();std::cout<<"constrained reply tests passed\n"; }
