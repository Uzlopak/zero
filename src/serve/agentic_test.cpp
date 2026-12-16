// Qwen4 cases adapted from llama.cpp tests/test-chat.cpp at d6affb538.
// Real ChatML rendering and response handling with scripted output in place of GPU sampling.
#include "core/test_support.hpp"
#include "serve/backend_files.hpp"
#include "serve/fake.hpp"
#include "serve/json.hpp"
#include "serve/response_test_fixture.hpp"
#include "text/tokenizer_fixture.hpp"

using namespace zero;
using namespace zero::serve;
namespace {
GgufFile chat_fixture() {
  auto f = fixture::qwen4_chat();
  ++f.count;
  fixture::append_string(f.metadata, "tokenizer.chat_template");
  fixture::append_le(f.metadata, uint32_t(fixture::kString));
  fixture::append_string(f.metadata, R"({% for m in messages %}<|im_start|>{{ m.role }}
{{ m.content or '' }}<|im_end|>
{% endfor %}<|im_start|>assistant
{% if enable_thinking %}<think>{% endif %})");
  return test_value(f.open());
}

struct Script final : ServeModel {
  std::vector<int32_t> tokens;
  int32_t stop = 0;
  size_t next = 0;
  Status configure(const SamplingParams&) override { next = 0; return {}; }
  Status constrain(const ByteGrammar*) override { return {}; }
  Status feed(std::span<const uint32_t>, size_t) override { return {}; }
  Result<int32_t> select(std::span<const uint32_t>) override { return next < tokens.size() ? tokens[next++] : stop; }
  Status rewind(uint32_t) override { return {}; }
};

const std::string defs = R"([{"type":"function","function":{"name":"read","parameters":{"type":"object",
  "properties":{"line":{"type":"integer"}},"required":["line"],"additionalProperties":false}}},
  {"type":"function","function":{"name":"edit","parameters":{"type":"object","properties":{
  "newString":{"type":"string"},"oldString":{"type":"string"}},"required":["newString","oldString"],"additionalProperties":false}}}])";
const std::string user = R"({"role":"user","content":"Inspect and repair the source."})";

struct Server {
  std::shared_ptr<Files> files;
  std::unique_ptr<ServeApi> api;
  Script* script;
  std::string prompt;
  bool stream;
  Server(std::shared_ptr<Files> f, bool streaming, bool constrained = false) : files(f), stream(streaming) {
    ServeEngine e;
    e.context = 32768;
    e.named_effort = true;
    test_ok(configure_chatml(e, files));
    e.encode_chat = [this, encode = e.encode_chat](const std::string& json) -> Result<ChatRequest> {
      ZERO_ASSIGN(r, encode(json));
      ZERO_ASSIGN(p, files->tokenizer->decode(r.tokens));
      prompt = std::move(p);
      return r;
    };
    auto model = std::make_unique<Script>();
    script = model.get();
    test_require(files->tokenizer->eos_id().has_value(), "missing EOS");
    script->stop = *files->tokenizer->eos_id();
    e.model = std::move(model);
    ApiOptions options;
    options.constrain_tools = constrained;
    api = std::make_unique<ServeApi>(std::move(e), options);
  }
  ApiTestReply send(const std::string& history, const std::string& output, std::string extra = "", int status = 200) {
    script->tokens = test_value(files->tokenizer->encode(output));
    ApiTestResponse r;
    const auto body = "{\"messages\":[" + history + "],\"tools\":" + defs + ",\"stream\":" +
        (stream ? "true" : "false") + extra + "}";
    api->handle({"POST","/v1/chat/completions","","application/json","localhost",body}, r);
    test_require(r.status == status, "unexpected response " + r.body);
    auto reply = test_value(r.reply());
    if (status == 200) test_require(!reply.error && (!stream || (r.ended && reply.done)), "response failed");
    else test_require(reply.error && r.events.empty(), "request must fail before streaming");
    return reply;
  }
};

std::string xml(int line) {
  return "<tool_call>\n<function=read>\n<parameter=line>\n" + std::to_string(line) +
      "\n</parameter>\n</function>\n</tool_call>";
}
std::string call(const ApiTestCall& c) {
  return "{\"id\":" + json_quote(c.id) + ",\"type\":\"function\",\"function\":{\"name\":" +
      json_quote(c.name) + ",\"arguments\":" + json_quote(c.arguments) + "}}";
}
std::string result(const ApiTestCall& c, std::string_view text) {
  return ",{\"role\":\"tool\",\"tool_call_id\":" + json_quote(c.id) + ",\"content\":" + json_quote(text) + "}";
}
std::string turn(const ApiTestCall& c, std::string_view text) {
  return ",{\"role\":\"assistant\",\"content\":null,\"tool_calls\":[" + call(c) + "]}" + result(c, text);
}

void disconnect(Server& s) {
  struct Gone final : ApiTestResponse {
    const Script* model = nullptr;
    bool alive() override { return model->next < model->tokens.size() / 2; }
  } gone;
  gone.model = s.script;
  s.script->tokens = test_value(s.files->tokenizer->encode(xml(1)));
  s.api->handle({"POST", "/v1/chat/completions", "", "application/json", "localhost",
      "{\"messages\":[" + user + "],\"tools\":" + defs + ",\"stream\":true}"}, gone);
  const auto reply = test_value(gone.reply());
  test_require(gone.status == 200 && !reply.done && reply.calls.empty() && s.script->next > 0 &&
      s.script->next < s.script->tokens.size(), "disconnect halfway through a call must not publish it");
  auto retry = s.send(user, xml(2));
  test_require(retry.calls.size() == 1 && retry.calls[0].arguments == R"({"line":2})", "fresh call after disconnect");
}

void native(Server& s, bool real_template) {
  for (const std::string v : {"\n", "\n\n", "\n    a();\n\n    b(); // Grüße\n\n"}) {
    auto r = s.send(user, "<tool_call>\n<function=edit>\n<parameter=newString>" + v +
        "</parameter>\n<parameter=oldString>\n007\n</parameter>\n</function>\n</tool_call>");
    const auto expected = v.size() <= 2 ? "" : v.substr(1, v.size() - 2);
    test_require(r.finish == "tool_calls" && r.calls.size() == 1 && r.calls[0].name == "edit" &&
        r.calls[0].arguments == "{\"newString\":" + json_quote(expected) + ",\"oldString\":\"007\"}", "edit changed");
  }
  auto compact = s.send(user, "plan\nnext</think>" + xml(1), R"(,"enable_thinking":true)");
  test_require(compact.reasoning == "plan\nnext" && compact.content.empty() && compact.calls.size() == 1 &&
      compact.calls[0].arguments == R"({"line":1})", "reasoning immediately followed by a call");
  auto pair = s.send(user, "Checking." + xml(1) + xml(2));
  test_require(pair.content == "Checking." && pair.calls.size() == 2 && pair.finish == "tool_calls", "adjacent calls");
  const auto& a = pair.calls[0];
  const auto& b = pair.calls[1];
  test_require(!a.id.empty() && !b.id.empty() && a.id != b.id && a.arguments == R"({"line":1})" &&
      b.arguments == R"({"line":2})", "parallel call IDs and arguments");
  auto hist = user + ",{\"role\":\"assistant\",\"content\":null,\"tool_calls\":[" + call(a) + "," + call(b) +
      "]}" + result(b, "SECOND_RESULT") + result(a, "FIRST_RESULT");
  auto done = s.send(hist, "Finished.");
  test_require(done.content == "Finished." && done.finish == "stop" && done.calls.empty(), "final response");
  test_require(s.prompt.contains("SECOND_RESULT") && s.prompt.contains("FIRST_RESULT"), "both results rendered");
  if (real_template) test_require(s.prompt.find("FIRST_RESULT") < s.prompt.find("SECOND_RESULT"), "Qwen4 result order");
  auto cut = s.send(user, xml(1), R"(,"max_tokens":5)");
  test_require(cut.finish == "length" && cut.calls.empty(), "truncated call must not execute");
  test_require(s.send(user, xml(1) + xml(2), R"(,"parallel_tool_calls":true)").calls.size() == 2, "retry after cut");
  auto single = s.send(user, xml(1) + xml(2), R"(,"parallel_tool_calls":false)");
  test_require(single.finish == "tool_calls" && single.calls.size() == 1 && single.calls[0].arguments == a.arguments &&
      s.script->next < s.script->tokens.size(), "stop generation at first call when parallel calls are disabled");
  s.send(user, "", R"(,"parallel_tool_calls":"false")", 400);
  auto parser = tagged_parser({}, false, false);
  auto combined = test_value(parser->push(0, xml(1) + "trailing" + xml(2)));
  test_require(combined.calls.size() == 1 && combined.content.empty() && test_value(parser->finish()).content.empty(),
      "ignore bytes after the first closing tag inside a single token");
}

void resume(const std::shared_ptr<Files>& files, bool stream, bool constrained) {
  Server first(files, stream, constrained), restarted(files, stream, constrained);
  auto r = first.send(user, constrained ? R"({"name":"read","parameters":{"line":1}})" : xml(1));
  test_require(r.calls.size() == 1, "missing first call");
  auto history = user + turn(r.calls[0], "Read failed. Retry with line 2.");
  const auto retry = constrained ? R"({"name":"read","parameters":{"line":2}})" : xml(2);
  for (auto* server : {&first, &restarted}) {
    auto next = server->send(history, retry);
    test_require(next.calls.size() == 1 && next.calls[0].id != r.calls[0].id && !next.calls[0].id.empty() &&
        server->prompt.contains("Read failed"), "retry must have a fresh ID even after restart");
    auto full = history + turn(next.calls[0], "BEGIN_FILE " + std::string(12000, 'x') + " END_FILE");
    auto final = server->send(full, constrained ? R"({"final_answer":"Finished."})" : "Finished.");
    test_require(final.content == "Finished." && final.finish == "stop" && final.calls.empty() &&
        server->prompt.contains("BEGIN_FILE") && server->prompt.contains("END_FILE"), "long tool result continuation");
    server->send(history + turn(r.calls[0], "duplicate"), "", "", 400);
  }
}

void resumed_pair(bool stream) {
  ServeApi api(fake_engine(4096), {});
  const ApiTestCall a{"call_1_0", "read", R"({"line":1})"}, b{"call_1_1", "read", R"({"line":2})"};
  const auto history = user + turn(a, "first") + turn(b, xml(3) + xml(4));
  ApiTestResponse response;
  api.handle({"POST", "/v1/chat/completions", "", "application/json", "localhost",
      "{\"messages\":[" + history + "],\"tools\":" + defs + ",\"stream\":" + (stream ? "true" : "false") + "}"}, response);
  const auto reply = test_value(response.reply());
  test_require(reply.calls.size() == 2 && reply.calls[0].id != reply.calls[1].id, "two distinct IDs");
  for (const auto& c : reply.calls)
    test_require(!c.id.empty() && c.id != a.id && c.id != b.id, "skip all historical IDs in the echo backend");
}
}

int main(int argc, char** argv) {
  test_require(argc == 1 || argc == 2, "optional Qwen4 GGUF path");
  auto files = std::make_shared<Files>();
  files->file = argc == 2 ? test_value(GgufFile::open(argv[1])) : chat_fixture();
  files->tokenizer = test_value(Tokenizer::create(files->file));
  for (bool stream : {false, true}) {
    resumed_pair(stream);
    for (bool constrained : {false, true}) resume(files, stream, constrained);
    Server server(files, stream);
    if (stream) disconnect(server);
    native(server, argc == 2);
  }
}
