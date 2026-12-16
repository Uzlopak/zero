#include "serve/request.hpp"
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
  test_require(forced.grammar.has_value(),"server policy can constrain ordinary OpenCode tool requests");
  test_require(grammar_accepts(*forced.grammar,R"({"final_answer":"Done."})") &&
      !grammar_accepts(*forced.grammar,R"({"content":"I will do that."})") &&
      forced.format_instruction.contains("final_answer"),"distinguish final answers from running commentary");
}
}
int main() {
  formats(); invalid_requests();
  std::cout << "request constraint tests passed\n";
}
