#include "core/test_support.hpp"
#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include <future>
#include <semaphore>
#include <simdjson.h>

using namespace zero;
using namespace zero::serve;
namespace {
std::string get(ServeApi& api, std::string path) {
  ApiTestResponse response;
  api.handle({"GET", path, "", "", "localhost", ""}, response);
  test_require(response.status == 200, path);
  return response.body;
}
void metadata() {
  auto engine = fake_engine();
  engine.named_effort = true;
  ServeApi api(std::move(engine), {});
  const auto props = get(api, "/props");
  test_require(props.contains(R"("role":"model")") && props.contains("chat_template") &&
               props.contains("enable_thinking") && props.contains("reasoning_effort_levels") &&
               props.contains("xhigh") && props.contains(R"("max_tokens":-1)"), "UI capabilities");
  test_require(get(api, "/v1/models").contains(R"("input_modalities":["text"])"), "text only");
  ApiOptions pictures;
  pictures.image_page=true;
  ServeApi both(fake_engine(),pictures);
  test_require(!props.contains("image_page") && get(both,"/props").contains(R"("image_page":true)"),
               "the UI links to the picture page only where there is one");
  auto capable=fake_engine();
  capable.vision=true;
  ServeApi vision(std::move(capable),{});
  test_require(get(vision,"/props").contains(R"("vision":true)") &&
      get(vision,"/v1/models").contains(R"("input_modalities":["text","image"])"),"image capabilities agree");
  ApiTestResponse tokens;
  api.handle({"POST","/tokenize","","application/json","localhost",R"({"content":"abc"})"},tokens);
  test_require(tokens.status == 200 && tokens.body == R"({"tokens":[97,98,99]})", "no synthetic answer token");
  ApiTestResponse bad;
  api.handle({"POST","/tokenize","","application/json","localhost",R"({"content":42})"},bad);
  test_require(bad.status == 400, "reject non-text");
}
void progress() {
  ServeApi api(fake_engine(), {});
  for (int pass = 0; pass < 2; ++pass) {
    ApiTestResponse out;
    api.handle({"POST","/v1/chat/completions","","application/json","localhost",
      R"({"stream":true,"return_progress":true,"max_tokens":1,"messages":[{"role":"user","content":")" +
      std::string(600,'x') + R"("}]})"},out);
    test_require(test_value(out.reply()).content == "x" && out.events.back() == "[DONE]", "SSE reply");
    uint64_t previous = 0;
    size_t events = 0, timings = 0;
    for (const auto& event : out.events) {
      if (event == "[DONE]") continue;
      simdjson::dom::parser parser;
      simdjson::dom::element root, value;
      test_require(!parser.parse(event).get(root) && !event.contains("\"usage\""), "usage stays opt-in");
      if (!root["timings"].get(value)) ++timings;
      if (root["prompt_progress"].get(value)) continue;
      uint64_t total = 0, cache = 0, processed = 0;
      double ms = -1;
      test_require(!value["total"].get(total) && total == 601 && !value["cache"].get(cache) &&
        cache == (pass ? 600u : 0u) && !value["processed"].get(processed) && processed >= cache &&
        processed >= previous && processed <= total && !value["time_ms"].get(ms) && ms >= 0, "prefill accounting");
      previous = processed;
      ++events;
    }
    test_require(previous == 601 && (pass || events >= 3) && timings == 1, "progress and final timings");
  }
  ApiTestResponse plain;
  api.handle({"POST","/v1/completions","","application/json","localhost",R"({"prompt":"a","stream":true})"},plain);
  test_require(plain.events.size() >= 3 && plain.events[plain.events.size()-2].contains("\"timings\""), "final timing");
  for (const auto& event : plain.events) test_require(!event.contains("prompt_progress"), "opt-in only");
}
void interrupted_prefill() {
  ServeApi api(fake_engine(), {});
  struct Disconnect final : ApiTestResponse {
    ServeApi& api;
    explicit Disconnect(ServeApi& server) : api(server) {}
    bool event(std::string_view text) override {
      if (!text.contains("prompt_progress")) return ApiTestResponse::event(text);
      const auto slots = get(api, "/slots");
      test_require(slots.contains(R"("phase":"prompt")") && slots.contains(R"("processed":0)") &&
                   text.contains(R"("processed":0)"), "live status before the first chunk");
      return false;
    }
  } out(api);
  api.handle({"POST","/v1/completions","","application/json","localhost",
      R"({"stream":true,"return_progress":true,"prompt":")" + std::string(512, 'a') + R"("})"},out);
  test_require(out.events.empty() && get(api, "/slots").contains(R"("phase":"idle")"), "progress disconnect releases slot");
}
void queue() {
  ServeApi api(fake_engine(), {});
  struct Blocked final : ApiTestResponse {
    std::binary_semaphore entered{0}, resume{0};
    bool event(std::string_view text) override {
      if (text.contains("\"text\":\"p\"")) { entered.release(); resume.acquire(); }
      return ApiTestResponse::event(text);
    }
  } first;
  const auto post = [&](ApiTestResponse& out) {
    api.handle({"POST","/v1/completions","","application/json","localhost",
                R"({"prompt":"private","stream":true,"return_progress":true,"max_tokens":1})"},out);
  };
  auto running = std::async(std::launch::async,[&]{ post(first); });
  first.entered.acquire();
  const auto busy = get(api, "/slots");
  test_require(busy.starts_with("[{") && busy.contains("\"is_processing\":true") &&
    busy.contains("\"phase\":\"answering\"") && busy.contains("\"n_ctx\":") &&
    busy.contains("\"processed\":8") && !busy.contains("private"), "slot snapshot during decode");
  struct Queued final : ApiTestResponse {
    std::binary_semaphore entered{0};
    bool event(std::string_view text) override {
      if (text.contains("\"queue_position\":1")) entered.release();
      return ApiTestResponse::event(text);
    }
  } second;
  auto waiting = std::async(std::launch::async,[&]{ post(second); });
  second.entered.acquire();
  const auto state = get(api,"/queue");
  test_require(state.contains("\"position\":1") && !state.contains("private"), "queue position");
  first.resume.release();
  running.get(); waiting.get();
  test_require(get(api,"/queue") == "[]" && get(api,"/slots").contains("\"is_processing\":false"), "leases released");
  simdjson::dom::parser parser;
  std::string_view id;
  test_require(!second.events.empty() && !parser.parse(second.events.front())["id"].get(id) && state.contains(id),
               "visible request identity");
  double live = 0, queued = 0, first_ms = 0, immediate = 0;
  const auto history = get(api,"/requests");
  simdjson::dom::element rows;
  test_require(!parser.parse(state).at(0)["queue_ms"].get(live) && live >= 0 &&
               !parser.parse(history).get(rows) && !rows.at(0)["queue_ms"].get(queued) && queued >= live &&
               !rows.at(0)["ttft_ms"].get(first_ms) && first_ms >= queued &&
               !rows.at(1)["queue_ms"].get(immediate) && immediate == 0, "queue time runs only while waiting for a slot");
}
}
int main() { metadata(); progress(); interrupted_prefill(); queue(); }
