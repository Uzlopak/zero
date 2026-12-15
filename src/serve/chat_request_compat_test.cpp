// Semantic adaptations of pinned llama.cpp chat/template request scenarios.
#include "serve/fake.hpp"
#include "serve/json.hpp"
#include "serve/response_test_fixture.hpp"
#include "text/inkling_chat_test_fixture.hpp"
#include "text/tokenizer.hpp"
#include "core/test_support.hpp"
#include <array>
#include <iostream>

using namespace zero;
using namespace zero::serve;
namespace {
constexpr std::string_view text_template=R"jinja({%- for m in messages -%}
{{ m.role }}:{{- '' -}}
{%- if m.content is string -%}{{ m.content }}
{%- elif m.content -%}{%- for p in m.content -%}{{ p if p is string else p.text }}{%- endfor -%}{%- endif -%}
{%- if m.tool_calls -%}{%- for c in m.tool_calls -%}[{{ c.id }}:{{ c.function.name }}:{{ c.function.arguments.n }}]{%- endfor -%}{%- endif -%}
{%- if m.tool_call_id -%}[{{ m.tool_call_id }}]{%- endif -%};
{%- endfor -%}{%- if add_generation_prompt -%}assistant:{%- endif -%})jinja";
ApiTestResponse send(ServeApi& api,std::string_view messages,bool stream,uint32_t limit=1) {
  ApiTestResponse response;
  api.handle({"POST","/v1/chat/completions","","application/json","localhost",
      "{\"messages\":"+std::string(messages)+",\"max_tokens\":"+std::to_string(limit)+",\"stream\":"+(stream?"true":"false")+"}"},response);
  return response;
}
void invalid_shapes() {
  constexpr std::array invalid{
    std::string_view("null"),std::string_view(R"("string")"),std::string_view("[123]"),std::string_view("[{}]"),
    std::string_view(R"([{"role":123}])"),std::string_view(R"([{"role":"system","content":123}])"),
    std::string_view(R"([{"role":"system","content":"test"},{}])"),
    std::string_view(R"([{"content":"hello"}])"),std::string_view(R"([{"role":"user"}])"),
    std::string_view(R"([{"role":"user","content":null}])"),
    std::string_view(R"([{"role":"user","content":true}])"),std::string_view(R"([{"role":"user","content":{}}])"),
    std::string_view(R"([{"role":"user","content":[null]}])"),std::string_view(R"([{"role":"user","content":[12]}])"),
    std::string_view(R"([{"role":"user","content":[{}]}])"),
    std::string_view(R"([{"role":"user","content":[{"type":"text"}]}])"),
    std::string_view(R"([{"role":"user","content":[{"type":"text","text":false}]}])"),
    std::string_view(R"([{"role":"user","content":[{"type":7,"text":"hidden"}]}])"),
    std::string_view(R"([{"role":"user","content":[{"type":"image_url","image_url":{"url":"file:///unused"}}]}])"),
    std::string_view(R"([{"role":"user","content":[{"type":"text","text":"hi"},{"type":"image_url","text":"must not disappear"}]}])"),
    std::string_view(R"([{"role":"user","content":[{"type":"input_audio","input_audio":{"data":"AAAA","format":"wav"}}]}])")};
  for(bool stream:{false,true}) {
    size_t encodes=0;
    auto engine=fake_engine();auto encode=engine.encode_chat;
    engine.encode_chat=[&](const std::string& json)->Result<ChatRequest>{++encodes;return encode(json);};
    ServeApi api(std::move(engine),{});
    for(const auto messages:invalid) {
      const size_t before=encodes;const auto response=send(api,messages,stream);
      test_require(response.status==400&&response.events.empty()&&!response.ended&&response.body.contains("error"),
          "invalid message must fail before SSE: "+std::string(messages));
      test_require(encodes==before,"universal content validation must precede template encoding");
      const auto good=send(api,R"([{"role":"user","content":"ok"}])",stream);
      test_require(good.status==200&&test_value(good.reply()).content=="o"&&encodes==before+1,
          "the next valid request recovers without stale reply data");
    }
  }
}
void rendered_history() {
  auto file=inkling_chat_test::fixture(false,text_template);const auto tokenizer=test_value(Tokenizer::create(file));
  const auto format=test_value(JinjaTemplate::compile(text_template,{},tokenizer.named_special_tokens()));
  struct Case {std::string_view messages,expected,reply;uint32_t limit=1;};
  constexpr std::array cases{
    Case{R"([{"role":"system","content":"brief"},{"role":"user","content":"first"},{"role":"assistant","content":"answer"},{"role":"user","content":"next"}])",
      "system:brief;user:first;assistant:answer;user:next;assistant:","n"},
    Case{R"([{"role":"developer","content":"brief"},{"role":"user","content":[{"type":"text","text":"Hé"},{"type":"input_text","text":"世界"}]}])",
      "system:brief;user:Hé世界;assistant:","H"},
    Case{R"([{"role":"user","content":["a",{"text":"b"},{"type":"input_text","text":"c"},{"type":"text","text":""}]}])","user:abc;assistant:","abc",3},
    Case{R"([{"role":"user","content":[]},{"role":"assistant","content":null},{"role":"assistant"},{"role":"user","content":"next"}])",
      "user:;assistant:;assistant:;user:next;assistant:","n"},
    Case{R"([{"role":"user","content":"read"},{"role":"assistant","content":null,"tool_calls":[{"id":"c","type":"function","function":{"name":"read","arguments":"{\"n\":7}"}}]},{"role":"tool","tool_call_id":"c","content":"found"},{"role":"user","content":"next"}])",
      "user:read;assistant:[c:read:7];tool:found[c];user:next;assistant:","n"},
    Case{R"([{"role":"user","content":"read"},{"role":"assistant","tool_calls":[{"id":"c","function":{"name":"read","arguments":{"n":7}}}]},{"role":"tool","tool_call_id":"c","content":"found"},{"role":"user","content":"next"}])",
      "user:read;assistant:[c:read:7];tool:found[c];user:next;assistant:","n"}};
  for(bool stream:{false,true})for(const auto& item:cases) {
    auto engine=fake_engine();auto echo=engine.encode_chat;size_t encodes=0;
    engine.encode_chat=[&](const std::string& json)->Result<ChatRequest>{
      ZERO_ASSIGN(encoded,format.encode_request(tokenizer,json));
      ZERO_ASSIGN(rendered,tokenizer.decode(encoded.tokens));
      test_require(rendered==item.expected,"real Jinja/tokenizer must render normalized history exactly: "+rendered);
      ++encodes;return echo(json);
    };
    ServeApi api(std::move(engine),{});const auto response=send(api,item.messages,stream,item.limit);
    const auto reply=test_value(response.reply());
    test_require(response.status==200&&encodes==1&&reply.finish=="length"&&reply.content==item.reply,
        "valid rendered history reply: expected "+std::string(item.reply)+", got "+reply.content);
  }
  for(bool fill:{false,true}) {
    RequestDefaults defaults;defaults.fill_empty_assistant=fill;
    const auto request=test_value(parse_chat_request(R"({"messages":[{"role":"assistant","content":null}]})",defaults));
    const auto encoded=test_value(format.encode_request(tokenizer,request.template_json));
    test_require(test_value(tokenizer.decode(encoded.tokens))=="assistant:;assistant:","both empty-assistant policies remain renderable");
  }
}
void renderer_rejections() {
  // Alternation belongs to this template, not the universal request parser.
  constexpr auto strict=R"jinja({% for m in messages %}{% if (m.role == 'user') != (loop.index0 % 2 == 0) %}{{ raise_exception('roles must alternate') }}{% endif %}{{ m.content }}{% endfor %})jinja";
  auto file=inkling_chat_test::fixture(false,strict);const auto tokenizer=test_value(Tokenizer::create(file));
  const auto format=test_value(JinjaTemplate::compile(strict,{},tokenizer.named_special_tokens()));
  for(bool stream:{false,true}) {
    auto engine=fake_engine();auto echo=engine.encode_chat;
    engine.encode_chat=[&](const std::string& json)->Result<ChatRequest>{ZERO_ASSIGN(encoded,format.encode_request(tokenizer,json));(void)encoded;return echo(json);};
    ServeApi api(std::move(engine),{});
    for(const std::string_view messages:{
      R"([{"role":"user","content":"x"},{"role":"assistant","content":"a"},{"role":"assistant","content":"b"}])",
      R"([{"role":"tool","tool_call_id":"unknown","content":"x"}])"}) {
      test_value(parse_chat_request("{\"messages\":"+std::string(messages)+"}",{}));
      const auto rejected=send(api,messages,stream);
      test_require(rejected.status==400&&rejected.events.empty()&&!rejected.ended&&rejected.body.contains("error"),
          "renderer history failure precedes SSE/generation");
      const auto recovered=send(api,R"([{"role":"user","content":"ok"}])",stream);
      test_require(recovered.status==200&&test_value(recovered.reply()).content=="o","recovery after renderer rejection");
    }
  }
}
}
int main(){invalid_shapes();rendered_history();renderer_rejections();std::cout<<"42 malformed-message cases plus recovery, 12 rendered histories, 2 empty-assistant policies and 4 renderer rejection/recovery cases passed\n";}
