#include "core/test_support.hpp"
#include "serve/fake.hpp"
#include "serve/json.hpp"
#include "serve/protocol.hpp"
#include "serve/response_test_fixture.hpp"
#include <algorithm>
#include <simdjson.h>

using namespace zero;
using namespace zero::serve;
namespace {
using Element = simdjson::dom::element;
struct Capture final : ApiTestResponse {
  std::vector<std::string> names;
  size_t limit = SIZE_MAX;
  bool named_event(std::string_view name, std::string_view data) override {
    names.emplace_back(name);
    return event(data) && events.size() < limit;
  }
  bool alive() override { return events.size() < limit; }
};

Element parse(simdjson::dom::parser& parser, const std::string& body) {
  Element value;
  test_require(!parser.parse(body).get(value), "invalid wire JSON " + body);
  return value;
}
std::string value(const std::string& body, std::string_view key) {
  simdjson::dom::parser parser;
  Element item;
  test_require(!parse(parser,body).at_pointer(key).get(item), "missing " + std::string(key) + " in " + body);
  return simdjson::minify(item);
}
Capture post(ServeApi& api, std::string path, std::string body, int expected=200, size_t limit=SIZE_MAX) {
  Capture r;
  r.limit=limit;
  api.handle({"POST",path,"","application/json","localhost",body},r);
  test_require(r.status==expected, path + " status " + std::to_string(r.status) + " " + r.body);
  test_require(r.events.size()==r.names.size(), "every protocol event needs an SSE event name");
  for (size_t i=0;i<r.events.size();++i) {
    test_require(value(r.events[i],"/type")==json_quote(r.names[i]), "event name mismatch");
    if (path=="/v1/responses") test_require(value(r.events[i],"/sequence_number")==std::to_string(i),"event order");
  }
  return r;
}
void responses(ServeApi& api) {
  const std::string probabilities=R"({"input":"abc","include":["message.output_text.logprobs"],"top_logprobs":2)";
  const auto scored=post(api,"/v1/responses",probabilities+"}");
  const auto stream=post(api,"/v1/responses",probabilities+R"(,"stream":true})");
  const auto scores=value(scored.body,"/output/0/content/0/logprobs");
  test_require(value(scored.body,"/output/0/content/0/logprobs/0/token")=="\"a\"" &&
               value(scored.body,"/output/0/content/0/logprobs/0/bytes/0")=="97" &&
               value(stream.events.back(),"/response/output/0/content/0/logprobs")==scores,
               "Responses preserves selected token bytes and scores");
  std::string tokens;
  for (size_t i=0;i<stream.names.size();++i) {
    if (stream.names[i]=="response.output_text.delta") {
      simdjson::dom::parser parser;
      simdjson::dom::array rows;
      test_require(!parse(parser,stream.events[i])["logprobs"].get(rows),"delta scores");
      for (auto row:rows) {std::string_view token;test_require(!row["token"].get(token),"token");tokens+=token;}
    }
    if (stream.names[i]=="response.output_text.done") test_require(value(stream.events[i],"/logprobs")==scores,"done scores");
  }
  test_require(tokens=="abc","delta scores describe just the delta");
  const auto selected=post(api,"/v1/responses",R"({"input":"abc","include":["message.output_text.logprobs"]})");
  const auto top=post(api,"/v1/responses",R"({"input":"abc","top_logprobs":0})");
  test_require(value(selected.body,"/output/0/content/0/logprobs")==scores &&
               value(top.body,"/output/0/content/0/logprobs")==scores,"selected scores without alternatives");
  post(api,"/v1/responses",R"({"input":"x","top_logprobs":1.5})",400);
  post(api,"/v1/responses",R"({"input":"x","top_logprobs":21})",400);
  post(api,"/v1/responses",R"({"input":"x","include":["unsupported"]})",400);
  post(api,"/v1/responses",R"({"input":"x","include":[1]})",400);
  const std::string body=R"({"instructions":"help","input":[{"role":"user","content":[{"type":"input_text","text":"café"}]}])";
  auto r=post(api,"/v1/responses",body+"}");
  test_require(value(r.body,"/output/0/content/0/logprobs")=="[]","probabilities are opt-in");
  auto object=post(api,"/v1/responses/input_tokens",body+R"(,"text":{"format":{"type":"json_object"}}})");
  test_require(value(object.body,"/input_tokens")!=value(r.body,"/usage/input_tokens"),"structured output prep must inject schema instructions");
  test_require(value(r.body,"/output/0/content/0/text")=="\"café\"" && value(r.body,"/status")=="\"completed\"","text reply");
  auto count=post(api,"/v1/responses/input_tokens",body+"}");
  test_require(value(count.body,"/object")=="\"response.input_tokens\"" &&
    value(count.body,"/input_tokens")==value(r.body,"/usage/input_tokens"),"count agrees with chat");
  auto s=post(api,"/v1/responses",body+R"(,"stream":true,"max_output_tokens":2})");
  test_require(s.ended && s.names.size()>=8 && s.names.front()=="response.created" && s.names.back()=="response.incomplete" &&
    value(s.events.back(),"/response/incomplete_details/reason")=="\"max_output_tokens\"" &&
    value(s.events.back(),"/response/output/0/content/0/text")=="\"ca\"" &&
    value(s.events.back(),"/response/usage/output_tokens")=="2","truncated response and usage");
  auto cut=post(api,"/v1/responses",body+R"(,"stream":true})",200,3);
  test_require(cut.events.size()==3 && cut.names.back()=="response.output_item.added","stop writing after a closed stream");
  post(api,"/v1/responses",R"({"input":"x","previous_response_id":"resp_1"})",400);
  post(api,"/v1/responses",R"({"input":"x","tools":[{"type":"web_search"}]})",400);
  post(api,"/v1/responses",R"({"input":"x","input":"y"})",400);
  post(api,"/v1/responses",R"({"input":[{"role":"user","content":[{"type":"input_image"}]}]})",400);
}
void messages(ServeApi& api) {
  const std::string body=R"({"system":[{"type":"text","text":"help"}],"messages":[{"role":"user","content":"hello"}])";
  auto count=post(api,"/v1/messages/count_tokens",body+"}");
  auto r=post(api,"/v1/messages",body+R"(,"max_tokens":32})");
  test_require(value(r.body,"/content/0/text")=="\"hello\"" && value(r.body,"/stop_reason")=="\"end_turn\"" &&
    value(count.body,"/input_tokens")==value(r.body,"/usage/input_tokens"),"message and count");
  auto s=post(api,"/v1/messages",body+R"(,"max_tokens":1,"stream":true})");
  const std::vector<std::string> expected={"message_start","content_block_start","content_block_delta",
      "content_block_stop","message_delta","message_stop"};
  test_require(s.ended && s.names==expected && value(s.events[0],"/message/usage/input_tokens")==value(count.body,"/input_tokens") &&
    value(s.events[2],"/delta/text")=="\"h\"" && value(s.events[4],"/delta/stop_reason")=="\"max_tokens\"" &&
    value(s.events[4],"/usage/output_tokens")=="1","message event order and usage");
  auto stopped=post(api,"/v1/messages",body+R"(,"max_tokens":32,"stop_sequences":["xx","lo"]})");
  test_require(value(stopped.body,"/stop_reason")=="\"stop_sequence\"" &&
    value(stopped.body,"/stop_sequence")=="\"lo\"","matched stop sequence");
  auto error=post(api,"/v1/messages",body+"}",400);
  test_require(value(error.body,"/type")=="\"error\"" && value(error.body,"/error/type")=="\"invalid_request_error\"","typed error");
  post(api,"/v1/messages",R"({"max_tokens":2,"messages":[{"role":"user","content":[{"type":"image"}]}]})",400);
}
void malformed_backend() {
  Capture capture;
  serve_protocol({"POST","/v1/responses/input_tokens","","application/json","localhost",R"({"input":"x"})"},
    capture,[](const HttpCall&,Responder& adapter){ adapter.send(200,"application/json","{}"); });
  test_require(capture.status==500 && value(capture.body,"/error/type")=="\"server_error\"",
    "invalid internal count must not be followed by a second successful response");
}
void calls(ServeApi& api,std::string& history) {
  const std::string xml="<tool_call><function=read><parameter=line>4</parameter></function></tool_call>";
  const std::string schema=R"({"type":"object","properties":{"line":{"type":"integer"}}})";
  const auto tool=R"("name":"read","parameters":)"+schema;
  const auto body="{\"input\":"+json_quote(xml)+",\"tools\":[{\"type\":\"function\","+tool+"}]";
  const auto r=post(api,"/v1/responses",body+R"(,"stream":true})");
  test_require(r.ended && r.names.size()>=7 && r.names.back()=="response.completed" &&
    std::ranges::contains(r.names,"response.function_call_arguments.delta"),"Responses tool stream");
  auto item=value(r.events.back(),"/response/output/0");
  test_require(value(item,"/arguments")==json_quote(R"({"line":4})"),"string arguments");
  auto id=value(item,"/call_id");
  post(api,"/v1/responses","{\"input\":["+item+",{\"type\":\"function_call_output\",\"call_id\":"+id+",\"output\":\"ok\"}]}");
  test_require(history.contains("\"tool_call_id\":"+id) && history.contains("\"id\":"+id),"Responses preserves call IDs");
  const auto request="{\"messages\":[{\"role\":\"user\",\"content\":"+json_quote(xml)+
    "}],\"tools\":[{\"name\":\"read\",\"input_schema\":"+schema+"}]";
  auto a=post(api,"/v1/messages",request+R"(,"max_tokens":200})");
  item=value(a.body,"/content/0");
  id=value(item,"/id");
  test_require(value(item,"/input/line")=="4" && value(a.body,"/stop_reason")=="\"tool_use\"","typed tool input");
  post(api,"/v1/messages","{\"max_tokens\":1,\"messages\":[{\"role\":\"assistant\",\"content\":["+item+
    "]},{\"role\":\"user\",\"content\":[{\"type\":\"tool_result\",\"tool_use_id\":"+id+",\"content\":\"ok\"}]}]}");
  test_require(history.contains("\"tool_call_id\":"+id) && history.contains("\"id\":"+id),"Messages preserves call IDs");
  auto s=post(api,"/v1/messages",request+R"(,"max_tokens":200,"stream":true})");
  test_require(s.events.size()>=6 && value(s.events[2],"/delta/partial_json")==json_quote(R"({"line":4})"),"tool argument delta");
  auto truncated=post(api,"/v1/messages",request+R"(,"max_tokens":20,"stream":true})");
  test_require(!std::ranges::contains(truncated.names,"content_block_start"),"no truncated call leakage");
  auto invalid=post(api,"/v1/responses","{\"input\":"+json_quote(xml)+",\"stream\":true}");
  test_require(invalid.ended && !invalid.events.empty() && invalid.names.back()=="error" &&
    !std::ranges::contains(invalid.names,"response.completed"),"invalid generated tool is a terminal error");
}
}
int main() {
  malformed_backend();
  auto engine=fake_engine();
  std::string history;
  engine.encode_chat=[&history,encode=engine.encode_chat](const std::string& text){ history=text; return encode(text); };
  ServeApi api(std::move(engine),{});
  responses(api);
  messages(api);
  calls(api,history);
}
