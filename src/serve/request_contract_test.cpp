#include "serve/request.hpp"
#include "core/test_support.hpp"
#include <cmath>
#include <iostream>

using namespace zero;
using namespace zero::serve;
namespace {
Result<ApiRequest> request(std::string_view fields) {
  return parse_chat_request("{\"messages\":[{\"role\":\"user\",\"content\":\"hello\"}],"+std::string(fields)+"}",{});
}
void session_ids() {
  const auto ordinary=test_value(request(R"("seed":42)"));
  const auto chat=test_value(request(R"("seed":42,"session_id":"98765432-10FE-4DCB-A987-0123456789AB")"));
  const auto raw=test_value(parse_completion_request(
      R"({"prompt":"x","session_id":"98765432-10fe-4dcb-a987-0123456789ab"})",{}));
  test_require(!ordinary.session_id && chat.session_id=="98765432-10fe-4dcb-a987-0123456789ab" &&
      chat.session_id==raw.session_id && chat.template_json==ordinary.template_json && raw.prompt=="x",
      "session IDs normalize without changing the model input");
  test_require(!request(R"("session_id":"98765432-10fe-4dcb-a987-0123456789ab","session_id":"bad")"),
      "ambiguous session IDs are rejected");
  for (const std::string_view value:{"null","false","42","[]",R"("")",R"("not-an-id")",
      R"("98765432-10fe-1dcb-a987-0123456789ab")",R"("98765432-10fe-4dcb-7987-0123456789ab")"}) {
    const auto field=R"("session_id":)"+std::string(value);
    test_require(!request(field),"chat accepted invalid session ID");
    test_require(!parse_completion_request(R"({"prompt":"x",)"+field+"}",{}),"completion accepted invalid session ID");
  }
}
void sampling() {
  test_require(test_value(request(R"("max_tokens":-1)")).sampling.max_tokens==0,"unlimited llama chat budget");
  for(const std::string_view temp:{"0","0.00001","0.7","2"})for(const std::string_view top:{"0.1","0.9","1"}) {
    const auto value=test_value(request("\"temperature\":"+std::string(temp)+",\"top_p\":"+std::string(top)+",\"seed\":42,\"max_tokens\":8"));
    test_require(std::isfinite(value.sampling.temperature)&&value.sampling.top_p>0&&value.sampling.max_tokens==8&&value.seed==42,
        "valid sampling settings");
  }
  for(const std::string_view seed:{"-1","0","42","9223372036854775807","-9223372036854775808"})
    test_value(request("\"seed\":"+std::string(seed)));
  for(const std::string_view limit:{"2","2.0","2e0"})
    test_require(test_value(request("\"max_tokens\":"+std::string(limit))).sampling.max_tokens==2,"integral JSON numbers remain valid budgets");
  for(const std::string_view field:{R"("temperature":-1)",R"("temperature":2.1)",R"("temperature":"0.7")",R"("top_p":0)",
      R"("top_p":1.1)",R"("top_p":false)",R"("seed":1.5)",R"("seed":"42")",R"("seed":9223372036854775808)",
      R"("max_tokens":0)",R"("max_tokens":-2)",R"("max_completion_tokens":-1)",R"("return_progress":1)",R"("max_tokens":4294967296)",R"("max_tokens":"8")",
      R"("max_tokens":2.5)",R"("max_completion_tokens":2.5)"})
    test_require(!request(field),"invalid sampling/token-budget setting accepted: "+std::string(field));
}
void penalties() {
  const auto neutral=test_value(request(R"("temperature":0)")).sampling.penalties;
  test_require(!neutral.enabled()&&neutral.repeat_last_n==64&&neutral.repeat_penalty==1&&
      neutral.presence_penalty==0&&neutral.frequency_penalty==0,"neutral penalty defaults");
  RequestDefaults defaults;
  defaults.sampling.penalties={1.25f,16,0.5f,-0.25f};
  for(bool ignore:{false,true}) {
    defaults.ignore_unsupported=ignore;
    const auto chat=test_value(parse_chat_request(R"({"messages":[{"role":"user","content":"x"}],
      "repeat_penalty":1,"repeat_last_n":-1,"presence_penalty":null,"frequency_penalty":0})",defaults)).sampling.penalties;
    test_require(chat.repeat_penalty==1&&chat.repeat_last_n==-1&&chat.presence_penalty==0.5f&&chat.frequency_penalty==0,
        "chat overrides preserve null inheritance and explicit neutral values");
    const auto raw=test_value(parse_completion_request(R"({"prompt":"x","presence_penalty":-2,"frequency_penalty":2})",defaults)).sampling.penalties;
    test_require(raw.repeat_penalty==1.25f&&raw.repeat_last_n==16&&raw.presence_penalty==-2&&raw.frequency_penalty==2,
        "completion inherits server defaults independently of prior request");
    for(const std::string_view bad:{R"("repeat_penalty":0)",R"("repeat_penalty":-1)",R"("repeat_penalty":1e-60)",
        R"("repeat_penalty":1e50)",R"("repeat_last_n":-2)",R"("repeat_last_n":0.5)",R"("repeat_last_n":2147483648)",
        R"("presence_penalty":false)",R"("frequency_penalty":"1")",R"("presence_penalty":2.1)",R"("frequency_penalty":-2.1)"})
      test_require(!parse_completion_request("{\"prompt\":\"x\","+std::string(bad)+"}",defaults),"invalid penalty accepted: "+std::string(bad));
  }
}
void bodies() {
  for(const std::string_view invalid:{"", "[]", "{}",R"({"messages":[]})",R"({"messages":[null]})",
      R"({"messages":[{"role":1,"content":"x"}]})",R"({"messages":[{"role":"user","content":"x"}],"stream":"yes"})",
      R"({"messages":[{"role":"user","content":"x"}],"stop":["a","b","c","d","e"]})",
      R"({"messages":[{"role":"user","content":"x"}],"stop":[1]})"})
    test_require(!parse_chat_request(invalid,{}),"invalid chat request accepted: "+std::string(invalid));
  for(const std::string_view invalid:{R"({"prompt":[]})",R"({"prompt":[1,2]})",R"({"prompt":{}})",R"({"prompt":""})"})
    test_require(!parse_completion_request(invalid,{}),"unsupported raw prompt shape accepted");
  const auto ordinary=test_value(parse_chat_request(R"({"messages":[{"role":"system","content":"Be brief."},
    {"role":"user","content":[{"type":"text","text":"hi"}]},{"role":"assistant","content":"Hello"},
    {"role":"user","content":"continue"}],"stream":true,"stream_options":{"include_usage":true}})",{}));
  test_require(ordinary.stream&&ordinary.include_usage&&ordinary.template_json.contains("Be brief."),"normal multi-turn text-parts chat");
}
}
int main(){session_ids();sampling();penalties();bodies();std::cout<<"normal sampling, multi-turn requests and input rejection passed\n";}
