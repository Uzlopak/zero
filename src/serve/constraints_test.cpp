#include "serve/constraints.hpp"
#include "serve/reply.hpp"
#include "serve/request.hpp"
#include "serve/tool_schema.hpp"
#include "reference/base/grammar.hpp"
#include "core/test_support.hpp"

#include <iostream>

using namespace zero;
using namespace zero::serve;
namespace {
const std::string tools = R"("tools":[{"type":"function","function":{"name":"run","parameters":{"type":"object",
  "properties":{"command":{"type":"string"}},"required":["command"],"additionalProperties":false}}},
  {"type":"function","function":{"name":"read","parameters":{"type":"object","properties":{"path":{"type":"string"}},
  "required":["path"],"additionalProperties":false}}}])";
Result<ApiRequest> request(std::string_view fields) {
  return parse_chat_request("{\"messages\":[{\"role\":\"user\",\"content\":\"work\"}]," + std::string(fields) + "}", {});
}
void formats() {
  const auto object=test_value(request(R"("response_format":{"type":"json_object"})"));
  test_require(object.grammar && grammar_accepts(*object.grammar,R"({"a":1})") &&
      !grammar_accepts(*object.grammar,"[]"),"JSON object response requires an object");
  test_require(!parse_completion_request(R"({"prompt":"x","response_format":{"type":"json_object"}})",{}),
      "raw text endpoint cannot apply chat constraints");
  const auto json = test_value(request(R"("response_format":{"type":"json_schema","json_schema":{"name":"result","strict":true,
    "schema":{"type":"object","properties":{"ok":{"type":"boolean"}},"required":["ok"],"additionalProperties":false}}})"));
  test_require(json.grammar && json.response_schema && json.constraint_reply == ApiRequest::ConstraintReply::json,
      "JSON Schema format must have a compiled GPU program");
  test_require(grammar_accepts(*json.grammar, R"({"ok":true})") && !grammar_accepts(*json.grammar, R"({"ok":1})"), "response schema is enforced");
  test_require(!json.format_instruction.empty(), "the model receives the output format");
  const auto precise=test_value(request(R"("response_format":{"type":"json_schema","json_schema":{"name":"x",
    "schema":{"type":"number","minimum":1.000000000000000000000000000001}}})"));
  test_require(!grammar_accepts(*precise.grammar,"1") && grammar_accepts(*precise.grammar,"1.000000000000000000000000000001"),
      "request schema extraction preserves decimal bounds");
  const auto required = test_value(request(tools + R"(,"tool_choice":"required")"));
  test_require(required.constraint_reply == ApiRequest::ConstraintReply::tool && required.grammar,
      "required tools must constrain GPU token selection");
  test_require(grammar_accepts(*required.grammar, R"({"name":"run","parameters":{"command":"echo hello"}})"), "first offered tool");
  test_require(grammar_accepts(*required.grammar, R"({"name":"read","parameters":{"path":"a.cpp"}})"), "second offered tool");
  test_require(!grammar_accepts(*required.grammar, R"({"content":"done"})") &&
      !grammar_accepts(*required.grammar, R"({"final_answer":"done"})"), "required selection excludes plain answers");
  const auto named = test_value(request(tools + R"(,"tool_choice":{"type":"function","function":{"name":"read"}})"));
  test_require(grammar_accepts(*named.grammar, R"({"name":"read","parameters":{"path":"a.cpp"}})") &&
      !grammar_accepts(*named.grammar, R"({"name":"run","parameters":{"command":"ls"}})"), "named selection excludes other tools");
  const auto strict = test_value(request(R"("tools":[{"function":{"name":"ping","strict":true}}])"));
  test_require(strict.grammar && grammar_accepts(*strict.grammar, R"({"name":"ping","parameters":{}})") &&
      grammar_accepts(*strict.grammar, R"({"final_answer":"finished"})"), "strict auto permits a checked call or a normal answer");
}
void cache_isolation() {
  ToolConstraintCache cache;
  RequestDefaults policy; policy.constrain_tools=true; policy.tool_cache=&cache;
  const auto parse=[&](std::string text,std::string fields) {
    return parse_chat_request(R"({"messages":[{"role":"user","content":")"+text+R"("}],)"+fields+"}",policy);
  };
  const auto first=test_value(parse("unique-first-message",tools));
  const auto next=test_value(parse("next",tools));
  test_require(&*first.grammar==&*next.grammar && next.validators.size()==2 &&
      next.template_json.contains("next") && !next.template_json.contains("unique-first-message"),
      "only compiled tool constraints are shared across messages");
  test_require(!parse("invalid",tools+R"(,"stop":"END")"),"cache cannot bypass stop checks");
  const auto required=test_value(parse("forced",tools+R"(,"tool_choice":"required")"));
  test_require(!grammar_accepts(*required.grammar,R"({"final_answer":"done"})"),"required calls bypass automatic cache");
  const auto thinking=test_value(parse("think",tools+R"(,"enable_thinking":true)"));
  test_require(grammar_accepts(*thinking.grammar,R"(reason</think>{"final_answer":"done"})"),"thinking mode changes cache key");
  const auto changed=test_value(parse("new",R"("tools":[{"function":{"name":"ping"}}])"));
  test_require(changed.validators.size()==1 && changed.validators.contains("ping"),"updated catalog replaces cache");
  test_require(grammar_accepts(*first.grammar,R"({"name":"read","parameters":{"path":"x"}})"),"eviction preserves live requests");
  test_require(bool(test_value(parse("again",tools)).grammar),"restore constrained policy");
  policy.constrain_tools=false;
  const auto ordinary=test_value(parse("ordinary",tools));
  test_require(!ordinary.grammar,"ordinary requests cannot inherit constraints");
  ApiRequest hit; hit.tools_json=ordinary.tools_json;
  test_require(cache.restore(hit,false) && !hit.grammar && hit.validators.size()==2 &&
      hit.constraint_reply==ApiRequest::ConstraintReply::native,"ordinary validated schemas can be reused");
}
void invalid_requests() {
  for (const auto& fields : {std::string(R"("tool_choice":"required")"),
       tools + R"(,"tool_choice":{"type":"function","function":{"name":"unknown"}})",
       tools + R"(,"tool_choice":"required","stop":"END")",
       std::string(R"("response_format":{"type":"json_schema","json_schema":{"name":"x"}})"),
       std::string(R"("response_format":{"type":"json_schema","json_schema":{"name":"x","schema":{"type":"string","format":"email"}}})"),
       tools + R"(,"tool_choice":"required","response_format":{"type":"json_schema","json_schema":{"name":"x","schema":{"type":"boolean"}}})"})
    test_require(!request(fields), "invalid or unsupported constraints must fail before streaming");
  const auto ordinary = test_value(request(R"("tools":[{"function":{"name":"ping","strict":false}}])"));
  test_require(!ordinary.grammar, "ordinary automatic calls keep the existing selection path");
  RequestDefaults policy; policy.constrain_tools=true;
  const auto forced=test_value(parse_chat_request(R"({"messages":[{"role":"user","content":"act"}],
    "tools":[{"function":{"name":"ping","strict":false}}]})",policy));
  test_require(bool(forced.grammar),"server policy can constrain ordinary OpenCode tool requests");
  test_require(grammar_accepts(*forced.grammar,R"({"final_answer":"Done."})") &&
      !grammar_accepts(*forced.grammar,R"({"content":"I will do that."})") &&
      forced.format_instruction.contains("final_answer"),"distinguish final answers from running commentary");
}
// --constrain-tools is the server's own aid: what the GPU grammar cannot express is checked after generation instead of
// failing the request. Constraints the client asked for stay exact or are refused.
void outside_the_profile() {
  const std::string read=R"({"function":{"name":"read","parameters":{"type":"object","properties":{"path":{"type":"string"}},
    "required":["path"],"additionalProperties":false}}})";
  const std::string workflow=R"({"function":{"name":"workflow","parameters":{"type":"object","properties":{
    "script":{"type":"string","maxLength":524288},"args":{}},"additionalProperties":false}}})";
  const auto mixed="\"tools\":["+read+","+workflow+"]";
  ToolConstraintCache cache;
  RequestDefaults policy; policy.constrain_tools=true; policy.tool_cache=&cache;
  const auto parse=[&](const std::string& fields) {
    return parse_chat_request(R"({"messages":[{"role":"user","content":"act"}],)"+fields+"}",policy);
  };
  const auto relaxed=test_value(parse(mixed));
  test_require(relaxed.grammar && relaxed.constraint_reply==ApiRequest::ConstraintReply::tool,
      "one tool outside the profile does not fail the request");
  test_require(grammar_accepts(*relaxed.grammar,R"({"name":"read","parameters":{"path":"a"}})") &&
      !grammar_accepts(*relaxed.grammar,R"({"name":"read","parameters":{"file":"a"}})"),"the other tools stay exact");
  test_require(grammar_accepts(*relaxed.grammar,R"({"name":"workflow","parameters":{"args":{"n":1},"script":"x"}})"),
      "a tool outside the profile takes an object");
  test_require(!grammar_accepts(*relaxed.grammar,R"({"name":"workflow","parameters":1})") &&
      !grammar_accepts(*relaxed.grammar,R"({"name":"other","parameters":{}})"),"its name and object shape stay constrained");
  test_require(bool(validate_tool_call({"workflow",R"({"script":"x"})"},relaxed.validators)) &&
      !validate_tool_call({"workflow",R"({"unknown":1})"},relaxed.validators),"the finished call meets the whole schema");
  for (const auto& fields : {mixed+R"(,"tool_choice":"required")",
       mixed+R"(,"tool_choice":{"type":"function","function":{"name":"workflow"}})",
       mixed+R"(,"response_format":{"type":"json_object"})",
       std::string(R"("tools":[{"function":{"name":"ping","strict":true}},)")+workflow+"]"})
    test_require(!parse(fields),"a constraint the client asked for is never weakened");
  std::string many="\"tools\":[";
  for (int i=0;i<33;++i) many+=std::string(i?",":"")+R"({"function":{"name":"tool)"+std::to_string(i)+R"("}})";
  many+="]";
  for (int turn=0;turn<2;++turn) {
    const auto native=test_value(parse(many));
    test_require(!native.grammar && !native.response_schema && native.validators.size()==33 &&
        native.constraint_reply==ApiRequest::ConstraintReply::native && native.format_instruction.empty() &&
        native.followup_instruction.empty(),"a catalog beyond the grammar is served without constraints");
  }
  test_require(!parse(many+R"(,"tool_choice":"required")"),"a required call still needs the grammar");
}
}
int main() {
  formats(); invalid_requests(); cache_isolation(); outside_the_profile();
  std::cout << "request constraint tests passed\n";
}
