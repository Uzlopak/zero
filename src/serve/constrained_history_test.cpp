#include "serve/request.hpp"
#include "serve/json_document.hpp"
#include "serve/json.hpp"
#include "serve/constrained_history.hpp"
#include "text/jinja.hpp"
#include "text/tokenizer.hpp"
#include "text/inkling_chat_test_fixture.hpp"
#include "core/test_support.hpp"
#include <iostream>

using namespace zero;
using namespace zero::serve;
namespace {
constexpr std::string_view source=R"jinja({%- for m in messages -%}
{{ m.role }}:{{ m.content or '' }}{%- if m.tool_calls -%}<native>{{ m.tool_calls|tojson }}</native>{%- endif -%}
{%- endfor -%})jinja";
const std::string body=R"({"messages":[{"role":"user","content":"Read each item."},
{"role":"assistant","content":"","tool_calls":[{"id":"call-a","type":"function","function":{"name":"read","arguments":"{\"id\":\"a\",\"tool_calls\":\"preserved\"}"}}]},
{"role":"tool","tool_call_id":"call-a","content":"details for a"}],
"tools":[{"type":"function","function":{"name":"read","parameters":{"type":"object","properties":{"id":{"type":"string"}},"required":["id"]}}}]})";
std::string member(const ApiRequest& request,std::string_view pointer){
  auto doc=test_value(JsonDocument::parse(request.template_json));auto value=test_value(doc.member(pointer));
  test_require(value.has_value(),"missing template field "+std::string(pointer));return *value;
}
}
int main(){
  auto file=inkling_chat_test::fixture(false,source);const auto tokenizer=test_value(Tokenizer::create(file));
  const auto format=test_value(JinjaTemplate::compile(source,{},tokenizer.named_special_tokens()));
  RequestDefaults policy;policy.constrain_tools=true;
  const auto request=test_value(parse_chat_request(body,policy));
  test_require(member(request,"/__zero_constrained_tools")=="true","constrained history must select JSON rendering");
  const std::string envelope=R"({"name":"read","parameters":{"id":"a","tool_calls":"preserved"}})";
  test_require(member(request,"/messages/2/content")==json_quote(envelope),"past calls must use the generated JSON envelope");
  test_require(member(request,"/messages/2/tool_calls/0/id")==R"("call-a")"&&
      member(request,"/messages/3/tool_call_id")==R"("call-a")","call/result IDs must remain available for validation");
  const auto encoded=test_value(format.encode_request(tokenizer,request.template_json));
  const auto rendered=test_value(tokenizer.decode(encoded.tokens));
  test_require(rendered.contains(envelope)&&!rendered.contains("<native>"),"native tool formatting must not contradict constrained JSON history");
  test_require(encoded.call_ids.contains("call-a"),"rendering must retain validated call IDs");
  test_require(test_value(constrained_tool_history(request.template_json))==request.template_json,
      "normalizing history twice must not duplicate calls");
  const auto ordinary=test_value(parse_chat_request(body,{}));
  const auto native=test_value(format.encode_request(tokenizer,ordinary.template_json));
  test_require(test_value(tokenizer.decode(native.tokens)).contains("<native>"),"ordinary tools retain their native template");
  auto invalid=request.template_json;const auto at=invalid.find(R"("tool_call_id":"call-a")");
  test_require(at!=std::string::npos,"fixture tool result ID");
  invalid.replace(at,std::string_view(R"("tool_call_id":"call-a")").size(),R"("tool_call_id":"missing")");
  test_value(JsonDocument::parse(invalid));
  const auto unmatched=format.encode_request(tokenizer,invalid);
  test_require(!unmatched&&unmatched.error().message.contains("unmatched tool result"),
      "JSON rendering must still validate call/result matching");
  const auto multiple=test_value(constrained_tool_history(R"({"messages":[{"role":"assistant","content":"Working.",
    "tool_calls":[{"id":"a","function":{"name":"read","arguments":{"id":"a"}}},
                  {"id":"b","function":{"name":"read","arguments":{"id":"b"}}}]}]})"));
  const auto document=test_value(JsonDocument::parse(multiple));
  const auto value=test_value(document.member("/messages/0/content"));
  test_require(value&&*value==json_quote("{\"content\":\"Working.\"}\n{\"name\":\"read\",\"parameters\":{\"id\":\"a\"}}\n"
      "{\"name\":\"read\",\"parameters\":{\"id\":\"b\"}}"),"history must preserve commentary and every past call");
  std::cout<<"constrained tool history and validated rendering passed\n";
}
