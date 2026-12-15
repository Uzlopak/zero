#include "serve/api.hpp"
#include "serve/fake.hpp"
#include "serve/json.hpp"
#include "core/test_support.hpp"

#include <iostream>

namespace {
using namespace zero;
using namespace zero::serve;
struct Recorder : Responder {
  int status = 0;
  bool ended = false;
  std::string body;
  std::vector<std::string> events;
  bool send(int code, std::string_view, std::string_view text) override { status = code; body = text; return true; }
  bool begin_stream() override { status = 200; return true; }
  bool event(std::string_view text) override { events.emplace_back(text); return true; }
  void end_stream() override { ended = true; }
};
const std::string tools = R"([{"type":"function","function":{"name":"run","parameters":{
  "type":"object","properties":{"count":{"type":"integer","minimum":1},
    "mode":{"type":"string","enum":["read","write"]},
    "options":{"type":"object","properties":{"enabled":{"type":"boolean"}},
      "required":["enabled"],"additionalProperties":false}},
  "required":["count","mode"],"additionalProperties":false}}}])";

std::string call(std::string_view parameters, std::string_view name = "run") {
  return "<tool_call>\n<function=" + std::string(name) + ">\n" + std::string(parameters) + "</function>\n</tool_call>";
}
Recorder complete(ServeApi& api, std::string_view reply, std::string_view definitions, bool stream,
                  std::string_view stop = {}) {
  Recorder out;
  api.handle({"POST", "/v1/chat/completions", "", "application/json", "localhost",
      "{\"messages\":[{\"role\":\"user\",\"content\":" + json_quote(reply) + "}],\"tools\":" +
      std::string(definitions) + ",\"stream\":" + (stream ? "true" : "false") +
      (stop.empty() ? "" : ",\"stop\":" + json_quote(stop)) + "}"}, out);
  return out;
}
std::string text(const Recorder& out) {
  std::string result = out.body;
  for (const auto& event : out.events) result += event;
  return result;
}

void checked_calls() {
  for (const bool stream : {false, true}) {
    ServeApi api(fake_engine(), {});
    uint32_t errors = 0;
    const auto valid = call("<parameter=count>\n2\n</parameter>\n<parameter=mode>\nread\n</parameter>\n"
        "<parameter=options>\n{\"enabled\":true}\n</parameter>\n");
    const auto good = complete(api, valid, tools, stream);
    test_require(good.status == 200 && text(good).find(R"("finish_reason":"tool_calls")") != std::string::npos,
        "a valid nested call is delivered");
    const auto parameters = std::string("<parameter=count>\n2\n</parameter>\n<parameter=mode>\nread\n</parameter>\n");
    for (const auto& invalid : {call(parameters, "unknown"), call(""),
         call("<parameter=count>\n0\n</parameter>\n<parameter=mode>\nread\n</parameter>\n"),
         call("<parameter=count>\n2\n</parameter>\n<parameter=mode>\ndelete\n</parameter>\n"),
         call(parameters + "<parameter=extra>\nx\n</parameter>\n"),
         call(parameters + "<parameter=options>\n{\"enabled\":1}\n</parameter>\n"),
         call(parameters + "<parameter=count>\n3\n</parameter>\n"),
         call(parameters + "<parameter=options>\n{\"enabled\":true,\"enabled\":false}\n</parameter>\n"),
         std::string("<tool_call><function=run>") + parameters + "</function>junk</tool_call>",
         std::string("<tool_call><function=run>") + parameters,
         std::string("<tool_call>nonsense</tool_call>")}) {
      const auto bad = complete(api, invalid, tools, stream);
      const auto response = text(bad);
      test_require(bad.status == (stream ? 200 : 500) && response.find("\"error\"") != std::string::npos,
          "an invalid call is an explicit generation error");
      test_require(response.find("\"tool_calls\"") == std::string::npos, "an invalid call is never delivered");
      if (stream) test_require(bad.ended && bad.events.back() != "[DONE]", "a failed stream is not a successful finish");
      ++errors;
      const auto recovered = complete(api, valid, tools, stream);
      test_require(recovered.status == 200 && text(recovered).find("\"error\"") == std::string::npos,
          "an invalid generation does not poison the next request");
    }
    const auto none = complete(api, valid, "[]", stream);
    test_require(text(none).find("\"error\"") != std::string::npos, "no tools offered means no callable tools");
    ++errors;
    const auto discarded = complete(api, "prefix ST" + call(parameters, "unknown") + "OP", tools, stream, "STOP");
    test_require(discarded.status == 200 && text(discarded).find("\"error\"") == std::string::npos,
        "a call after a stop string is discarded before validation");
    const auto held = complete(api, "prefix ST" + call(parameters, "unknown"), tools, stream, "STOP");
    test_require(text(held).find("\"error\"") != std::string::npos, "an unmatched stop prefix releases call validation at EOF");
    ++errors;
    Recorder metrics;
    api.handle({"GET", "/metrics", "", "", "localhost", ""}, metrics);
    test_require(metrics.body.find("zero_requests_finished_total{finish_reason=\"error\"} " +
        std::to_string(errors) + "\n") != std::string::npos, "generation and EOF validation errors are counted");
  }
}

void referenced_parameters() {
  const std::string definitions = R"([{"function":{"name":"run","parameters":{
    "$defs":{"number":{"type":"integer"},"text":{"type":"string"}},
    "type":"object","properties":{"count":{"$ref":"#/$defs/number"},
      "mode":{"$ref":"#/$defs/text"},"optional":{"type":["string","null"]}},
    "required":["count","mode","optional"]}}}])";
  ServeApi api(fake_engine(), {});
  const auto reply = call("<parameter=count>\n3\n</parameter>\n<parameter=mode>\n42\n</parameter>\n"
      "<parameter=optional>\nnull\n</parameter>\n");
  const auto out = complete(api, reply, definitions, false);
  test_require(out.status == 200 && text(out).find("\"error\"") == std::string::npos,
      "referenced and nullable parameter types preserve argument types");
}

void channel_calls() {
  auto engine = fake_engine();
  engine.parser = [](const ChatRequest&, const ApiRequest&) {
    return channel_parser({1, 2, 3, 4, 5, [](int32_t id) { return id < 6; }}, {});
  };
  ServeApi api(std::move(engine), {});
  const auto reply = [](std::string_view arguments) {
    return std::string("\1run\4{\"name\":\"run\",\"args\":") + std::string(arguments) + "}\5";
  };
  const auto valid = complete(api, reply(R"({"count":1,"mode":"read"})"), tools, false);
  test_require(valid.status == 200, "a channel call uses the same validation");
  const auto invalid = complete(api, reply(R"({"count":0,"mode":"read"})"), tools, true);
  test_require(text(invalid).find("\"error\"") != std::string::npos &&
      text(invalid).find("\"tool_calls\"") == std::string::npos, "channel arguments are checked before streaming");
  const auto incomplete = complete(api, "\1run\4{", tools, false);
  test_require(incomplete.status == 500, "an incomplete channel call at EOF is an error");
}

void rejected_definitions() {
  for (const auto* strict : {"false", "null"}) {
    ServeApi api(fake_engine(), {});
    const auto out = complete(api, call("", "f"),
        std::string("[{\"function\":{\"name\":\"f\",\"strict\":") + strict + "}}]", false);
    test_require(out.status == 200, "an unset or false strict flag leaves automatic tool generation available");
  }
  {
    ServeApi api(fake_engine(), {});
    const auto out = complete(api, call("<parameter=unexpected>\nx\n</parameter>\n", "f"),
        R"([{"function":{"name":"f"}}])", false);
    test_require(out.status == 500, "an omitted parameter list accepts no arguments");
  }
  for (const auto* invalid : {R"([{"function":{"name":"f","parameters":{"type":"typo"}}}])",
       R"([{"function":{"name":"f","parameters":{"$ref":"file:///etc/passwd"}}}])",
       R"([{"function":{"name":"f","strict":true}}])",
       R"([{"function":{"name":"f"}},{"function":{"name":"f"}}])",
       R"([{"function":{"parameters":{}}}])", R"([{"function":{"name":"f","parameters":[]}}])"}) {
    ServeApi api(fake_engine(), {});
    const auto out = complete(api, "hi", invalid, true);
    test_require(out.status == 400 && out.events.empty(), "invalid definitions fail before streaming");
  }
}
}

int main() {
  checked_calls();
  referenced_parameters();
  channel_calls();
  rejected_definitions();
  std::cout << "tool validation tests passed\n";
}
