#include "serve/request.hpp"
#include "serve/json_document.hpp"
#include "serve/json.hpp"
#include "serve/constrained_history.hpp"
#include "text/jinja.hpp"
#include "text/tokenizer.hpp"
#include "text/tokenizer_fixture.hpp"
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
void checkpoint(const JinjaTemplate& format,const Tokenizer& tokenizer) {
  const std::string messages=R"({"messages":[{"role":"system","content":"Help with the project."},
    {"role":"user","content":"Checkpoint: diagnosis complete. Next steps: edit the file and run tests."},
    {"role":"user","content":[{"type":"text","text":"Apply the fix and run the tests."}]})";
  const std::string tools=R"(],"tools":[{"function":{"name":"edit"}},{"function":{"name":"shell"}}])";
  const auto history=messages+tools;
  RequestDefaults policy;policy.constrain_tools=true;
  const auto request=test_value(parse_chat_request(history+"}",policy));
  const auto encoded=test_value(format.encode_request(tokenizer,request.template_json));
  const auto prompt=test_value(tokenizer.decode(encoded.tokens));
  const auto summary=prompt.find("Checkpoint: diagnosis complete");
  const auto boundary=prompt.find("system:",summary);
  const auto task=prompt.find("user:",boundary);
  test_require(summary<boundary&&boundary<task&&task!=std::string::npos&&
      prompt.find("tool results",boundary)<task&&
      member(request,"/messages/3/content/0/text")==R"("Apply the fix and run the tests.")",
      "distinguish planned actions in compacted history from observed results for the current request");
  test_require(encoded.call_ids.empty(),"a checkpoint does not create tool results");
  const auto result=test_value(parse_chat_request(messages+R"(,
    {"role":"assistant","tool_calls":[{"id":"a","function":{"name":"edit","arguments":{}}}]},
    {"role":"tool","tool_call_id":"a","content":"Edit failed"})"+tools+"}",policy));
  const auto retry=test_value(format.encode_request(tokenizer,result.template_json));
  const auto replay=test_value(tokenizer.decode(retry.tokens));
  test_require(replay.starts_with(prompt)&&replay.ends_with("tool:Edit failed")&&
      replay.find("system:",task)==std::string::npos&&retry.call_ids.contains("a"),
      "preserve the prefix and actual results when continuing the same request");
  const auto unchanged=[&](const ApiRequest& other) {
    test_require(member(other,"/messages/2/role")==R"("user")"&&
        member(other,"/messages/2/content/0/text")==R"("Apply the fix and run the tests.")",
        "leave other output modes intact");
  };
  unchanged(test_value(parse_chat_request(history+"}",{})));
  unchanged(test_value(parse_chat_request(history+R"(,"tool_choice":"required"})",policy)));
  unchanged(test_value(parse_chat_request(history+R"(,"tool_choice":"none"})",policy)));
  unchanged(test_value(parse_chat_request(history+R"(,"response_format":{"type":"json_schema",
    "json_schema":{"name":"answer","schema":{"type":"boolean"}}}})",policy)));
}
}
int main(){
  auto file=test_value(fixture::qwen4_chat().open());const auto tokenizer=test_value(Tokenizer::create(file));
  const auto format=test_value(JinjaTemplate::compile(source,{},tokenizer.named_special_tokens()));
  checkpoint(format,tokenizer);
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
  const std::string continued=R"({"messages":[{"role":"user","content":"Check."},
    {"role":"assistant","content":[{"type":"text","text":"Passed."}]},{"role":"user","content":"Next."}],
    "tools":[{"function":{"name":"check"}}]})";
  const auto next=test_value(parse_chat_request(continued,policy));
  const std::string answer=R"({"final_answer":"Passed."})";
  const auto replay=test_value(format.encode_request(tokenizer,next.template_json));
  const auto transcript=test_value(tokenizer.decode(replay.tokens));
  test_require(member(next,"/messages/2/content")==json_quote(answer) &&
      transcript.contains("assistant:"+answer+"system:")&&transcript.ends_with("user:Next."),
      "replay completed answers in the same envelope as generation");
  test_require(test_value(constrained_tool_history(next.template_json,true))==next.template_json,
      "normalizing a completed answer twice must not add another envelope");
  test_require(!test_value(parse_chat_request(continued,{})).template_json.contains("final_answer"),
      "native history remains unwrapped");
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
  const std::string calls=R"({"role":"assistant","tool_calls":[
    {"id":"a","function":{"name":"read","arguments":{}}},
    {"id":"b","function":{"name":"read","arguments":{}}}]})";
  const std::string a=R"({"role":"tool","tool_call_id":"a","content":[{"type":"text","text":"first"}]})";
  const std::string b=R"({"role":"tool","tool_call_id":"b","content":"second"})";
  const std::string name_only=R"({"role":"tool","name":"read","content":"unranked"})";
  const auto replay_batch=[&](const std::string& results) {
    return test_value(constrained_tool_history("{\"messages\":["+calls+","+results+"]}"));
  };
  test_require(replay_batch(b+","+a)==replay_batch(a+","+b)&&replay_batch(a+","+b).contains(a+","+b),
      "move whole parallel results with their IDs and structured content");
  const auto mixed=b+","+a+","+name_only;
  test_require(replay_batch(mixed).contains(mixed),"a name-only result preserves the entire batch's arrival order");
  const auto other=b+R"(,{"role":"tool","tool_call_id":"a","content":[{"type":"input_text","text":"first"}]})";
  test_require(replay_batch(other).contains(other),"Qwen4 only sorts strings and explicit text parts");
  const std::string more=R"({"role":"tool","tool_call_id":"a","content":"more"})";
  test_require(replay_batch(b+","+a+","+more).contains(a+","+more+","+b),
      "preserve arrival order among results for the same ID");
  const auto split=b+R"(,{"role":"user","content":"continue"},)"+a;
  test_require(replay_batch(split).contains(split),"results must not cross a conversation boundary");
  std::cout<<"constrained tool history and validated rendering passed\n";
}
