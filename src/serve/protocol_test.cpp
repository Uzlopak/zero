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
  // Codex hints: a cache key, its turn metadata and reasoning summaries change nothing that Zero renders.
  const auto plain=post(api,"/v1/responses",R"({"input":"abc"})");
  const auto hinted=post(api,"/v1/responses",R"({"input":"abc","prompt_cache_key":"k","client_metadata":{"thread_id":"t"},)"
      R"("include":["reasoning.encrypted_content"],"reasoning":{"summary":"auto"},"store":false})");
  test_require(value(hinted.body,"/output/0/content/0/text")==value(plain.body,"/output/0/content/0/text") &&
               value(hinted.body,"/usage/input_tokens")==value(plain.body,"/usage/input_tokens") &&
               value(hinted.body,"/output/0/content/0/logprobs")=="[]","client hints change nothing");
  post(api,"/v1/responses",R"({"input":"x","prompt_cache_key":1})",400);
  post(api,"/v1/responses",R"({"input":"x","client_metadata":"t"})",400);
  post(api,"/v1/responses",R"({"input":"x","reasoning":{"summary":"auto","other":1}})",400);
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
  // Claude Code 2.1.354: effort, adaptive thinking, keep-all context management, deferred tools
  // and a system message after the first user message.
  const std::string turns=R"({"max_tokens":2,"messages":[{"role":"user","content":"hi"},)"
      R"({"role":"system","content":[{"type":"text","text":"env note"}]},{"role":"user","content":"go"}])";
  post(api,"/v1/messages",turns+R"(,"output_config":{"effort":"high"},"thinking":{"type":"adaptive","display":"omitted"},)"
      R"("context_management":{"edits":[{"type":"clear_thinking_20251015","keep":"all"}]},)"
      R"("tools":[{"name":"read","defer_loading":true,"input_schema":{"type":"object"}}]})");
  test_require(history.contains("env note") && history.find("\"hi\"")<history.find("env note") &&
      history.find("env note")<history.find("\"go\""),"a later system message keeps its place");
  for (const auto bad:{R"(,"output_config":{"effort":"huge"}})",R"(,"output_config":{"format":{}}})",
      R"(,"context_management":{"edits":[{"type":"clear_tool_uses_20250919"}]}})",
      R"(,"context_management":{"edits":[{"type":"clear_thinking_20251015","keep":1}]}})",
      R"(,"tools":[{"name":"r","defer_loading":1,"input_schema":{}}]})"})
    post(api,"/v1/messages",turns+bad,400);
}
// The compact request renders the conversation exactly as /v1/responses does, then adds one user message.
void compaction() {
  struct Render { std::string json; std::vector<int32_t> tokens; };
  std::vector<Render> renders;
  auto engine=fake_engine();
  engine.encode_chat=[&renders,encode=engine.encode_chat](const std::string& text) {
    auto chat=encode(text);
    if (chat) renders.push_back({text,chat->tokens});
    return chat;
  };
  ServeApi api(std::move(engine),{});
  const std::string conversation=
      R"("instructions":"be brief","reasoning":{"effort":"low"},"tools":[{"type":"function","name":"read","parameters":{"type":"object"}}],)"
      R"("input":[{"role":"user","content":"hi"},{"type":"function_call","call_id":"c1","name":"read","arguments":"{}"},)"
      R"({"type":"function_call_output","call_id":"c1","output":"ok"},{"role":"assistant","content":"done"},{"role":"user","content":"more"}])";
  post(api,"/v1/responses","{"+conversation+"}");
  const auto compact=post(api,"/v1/responses/compact","{"+conversation+"}");
  test_require(renders.size()==2,"each request renders once");
  const auto normal=renders[0],summary=renders[1];
  const auto end=normal.json.find("],\"");
  test_require(end!=std::string::npos && summary.json.starts_with(normal.json.substr(0,end)+",{\"role\":\"user\",\"content\":"),
    "the summary request only appends a message to the normal render");
  for (const std::string key:{"\"tools\":[{\"type\":\"function\",\"function\":{\"name\":\"read\""})
    test_require(normal.json.contains(key) && summary.json.contains(key),"same " + key);
  const auto request=protocol::translate_compact("{"+conversation+"}");
  test_require(request && request->contains("\"reasoning_effort\":\"low\""),"the reasoning setting is kept");
  test_require(normal.tokens.size()<summary.tokens.size() &&
    std::equal(normal.tokens.begin(),normal.tokens.end()-1,summary.tokens.begin()),
    "the normal prompt is a token prefix of the summary prompt");
  test_require(request->contains("\"max_completion_tokens\":2048"),"default summary cap");
  test_require(value(compact.body,"/object")=="\"response.compaction\"" && value(compact.body,"/output/0/type")=="\"compaction\"" &&
    value(compact.body,"/output/0/encrypted_content")==json_quote(protocol::compaction_instruction) &&
    value(compact.body,"/id").starts_with("\"resp_") && value(compact.body,"/output/0/id").starts_with("\"cmp_") &&
    value(compact.body,"/usage/total_tokens")!="0" && value(compact.body,"/usage/input_tokens_details/cached_tokens")!="0" &&
    value(compact.body,"/usage/output_tokens_details/reasoning_tokens")=="0","compaction response");
  const auto limited=post(api,"/v1/responses/compact",R"({"input":"x","max_output_tokens":7})");
  test_require(value(limited.body,"/usage/output_tokens")=="7","caller limit");
  for (const auto bad:{R"({"input":"x","stream":true})",R"({"input":"x","tool_choice":"required"})",
      R"({"input":"x","text":{"format":{"type":"json_object"}}})",R"({"input":[{"type":"compaction","id":"c"}]})",
      R"({"input":[{"type":"compaction","encrypted_content":3}]})"})
    post(api,"/v1/responses/compact",bad,400);
  const auto resumed=post(api,"/v1/responses",
      R"({"input":[{"type":"compaction","id":"cmp_1","encrypted_content":"the gist"},{"role":"user","content":"next"}]})");
  test_require(renders.back().json.contains(json_quote(std::string(protocol::compaction_context)+"the gist")) &&
    value(resumed.body,"/status")=="\"completed\"","compaction item becomes a user message");
  post(api,"/v1/responses",R"({"input":[{"type":"context_compaction","encrypted_content":"s"},{"role":"user","content":"q"}]})");
  post(api,"/v1/responses",R"({"input":[{"type":"compaction"}]})",400);
  // Codex's remote compaction: a /v1/responses request whose last input item asks for the summary.
  const auto trigger=[&](const std::string& rest) {
    return "{"+conversation.substr(0,conversation.size()-1)+R"(,{"type":"compaction_trigger"}])"+rest+"}";
  };
  renders.clear();
  const auto streamed=post(api,"/v1/responses",trigger(R"(,"stream":true,"tool_choice":"auto")"));
  test_require(renders.size()==1 && renders[0].json==summary.json,"the trigger renders like the compact endpoint");
  test_require(streamed.ended && streamed.names==std::vector<std::string>{"response.created","response.output_item.added",
      "response.output_item.done","response.completed"},"one compaction item is streamed");
  test_require(value(streamed.events[2],"/item/type")=="\"compaction\"" &&
      value(streamed.events[2],"/item/encrypted_content")==json_quote(protocol::compaction_instruction) &&
      value(streamed.events[3],"/response/output/0")==value(streamed.events[2],"/item") &&
      value(streamed.events[3],"/response/usage/total_tokens")!="0","streamed compaction item");
  const auto whole=post(api,"/v1/responses",trigger(""));
  test_require(value(whole.body,"/object")=="\"response\"" && value(whole.body,"/status")=="\"completed\"" &&
      value(whole.body,"/output/0/type")=="\"compaction\"","unstreamed compaction item");
  post(api,"/v1/responses",R"({"input":[{"type":"compaction_trigger"},{"role":"user","content":"q"}]})",400);
  post(api,"/v1/responses",trigger(R"(,"text":{"format":{"type":"json_object"}})"),400);
}
}
int main() {
  compaction();
  malformed_backend();
  auto engine=fake_engine();
  std::string history;
  engine.encode_chat=[&history,encode=engine.encode_chat](const std::string& text){ history=text; return encode(text); };
  ServeApi api(std::move(engine),{});
  responses(api);
  messages(api);
  calls(api,history);
}
