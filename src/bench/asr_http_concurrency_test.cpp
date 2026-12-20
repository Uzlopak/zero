#include "bench/media_test.hpp"
#include "core/test_support.hpp"
#include "serve/http.hpp"
#include <simdjson.h>
#include <atomic>
#include <chrono>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

namespace {
using namespace zero;
using namespace zero::serve;
using namespace zero::media_test;
struct Server {
  std::atomic<int> active{0}, maximum{0}, audio_calls{0};
  std::atomic<bool> bad{false}, mutate{false}, busy{false}, history_enabled{true}, history_error{false},
      omit_id{false};
  std::mutex mutex;
  int next = 0;
  std::vector<std::pair<std::string, int>> history;
  size_t sequence_count() const { return 3; }
  void handle(const HttpCall& call, Responder& out) {
    if (call.path == "/requests") {
      if (history_error) {
        out.send(503, "application/json", "{}");
        return;
      }
      std::string json = "[";
      {
        std::lock_guard lock(mutex);
        if (history_enabled)
          for (const auto& [id, ms] : history) {
            if (json.size() > 1) json += ',';
            json += "{\"request_id\":\"" + id + "\",\"queue_ms\":" + std::to_string(ms) + "}";
          }
      }
      if (json.size() > 1) json += ',';
      json += R"({"request_id":"unrelated","queue_ms":999}])";
      out.send(200, "application/json", json);
      return;
    }
    const int count = ++active;
    int seen = maximum;
    while (seen < count && !maximum.compare_exchange_weak(seen, count)) {
    }
    std::this_thread::sleep_for(std::chrono::milliseconds(40));
    if (call.path == "/v1/audio/transcriptions") {
      test_require(call.body.contains("Content-Disposition: form-data; name=\"file\"") &&
                       call.body.contains("RIFF"),
                   "multipart WAV request");
      if (busy)
        out.send(429, "application/json", "{}");
      else {
        std::string text = mutate && ++audio_calls > 2 ? "wrong transcript" : "one transcript";
        out.send(200, "application/json",
                 "{\"text\":\"" + text +
                     "\",\"language\":\"English\",\"exhausted\":" + (bad ? "true}" : "false}"));
      }
    } else if (call.path == "/v1/chat/completions") {
      const bool image = call.body.contains("image_url");
      std::string id;
      {
        std::lock_guard lock(mutex);
        id = "chat-" + std::to_string(++next);
        history.emplace_back(id, image ? 19 : 7);
      }
      out.send(200, "application/json",
               "{\"id\":" + (omit_id ? std::string("null") : "\"" + id + "\"") +
                   ",\"choices\":[{\"message\":{\"content\":\"" + (image ? "blue" : "hello") +
                   "\"},\"finish_reason\":\"stop\"}],\"usage\":{\"completion_tokens\":2}}");
    } else
      out.send(404, "application/json", "{}");
    --active;
  }
};
} // namespace
int main() {
  using namespace zero;
  using namespace zero::media_test;
  TempDir tmp;
  const auto wavfile = tmp.path + "/speech.wav", image = tmp.path + "/image.png";
  wav(wavfile, 320);
  write(image, std::string_view("\x89PNG\r\n\x1a\nexample", 15));
  Server api;
  auto server = test_value(serve::HttpServer::start(api, "127.0.0.1", 0));
  const auto url = "http://127.0.0.1:" + std::to_string(server->port());
  const auto check = [&](bool invalid = false) {
    std::vector<std::string> args = {
        MEDIA_TOOL_PATH,     "--url",     url, "--wav", wavfile, "--image", image, "--runs",
        invalid ? "0" : "2", "--warmups", "0"};
    return run(std::move(args));
  };
  auto ok = check();
  test_require(ok.code == 0, ok.err);
  test_require(api.maximum >= 2, "mixed requests overlap");
  simdjson::dom::parser parser;
  simdjson::dom::element root;
  test_require(!parser.parse(ok.out).get(root), "benchmark returns JSON");
  std::string_view transcript, evidence;
  uint64_t count = 0;
  double text = 0, image_queue = 0, rate = 0;
  simdjson::dom::array waves;
  test_require(
      !root.at_pointer("/validation/transcript").get(transcript) && transcript == "one transcript" &&
          !root.at_pointer("/mixed/by_kind/text/queue_measurements").get(count) && count == 2 &&
          !root.at_pointer("/mixed/by_kind/text/mean_queue_seconds").get(text) &&
          test_fp32_close(float(text), .007f) &&
          !root.at_pointer("/mixed/by_kind/image/mean_queue_seconds").get(image_queue) &&
          test_fp32_close(float(image_queue), .019f) && !root.at_pointer("/mixed/requests_per_second").get(rate) &&
          rate > 0 && !root.at_pointer("/mixed/waves").get(waves) && waves.size() == 2 &&
          root.at_pointer("/isolated/audio").is_object() && root.at_pointer("/isolated/text").is_object() &&
          root.at_pointer("/isolated/image").is_object() &&
          !root.at_pointer("/mixed/waves/0/requests/text/queue_evidence").get(evidence) && evidence == "matched" &&
          root.at_pointer("/mixed/waves/0/requests/audio/queue_seconds").is_null(),
      "matched queue evidence");
  api.bad = true;
  auto bad = check();
  test_require(bad.code != 0 && bad.err.contains("exhausted"), "exhausted transcription rejected");
  api.bad = false;
  api.mutate = true;
  bad = check();
  test_require(bad.code != 0 && bad.err.contains("differs from isolated"), "mixed response mismatch rejected");
  api.mutate = false;
  api.busy = true;
  bad = check();
  test_require(bad.code != 0 && bad.err.contains("HTTP 429"), "busy transcriber reported");
  api.busy = false;
  const auto missing = [&](const char* reason) {
    auto result = check();
    test_require(result.code == 0, result.err);
    simdjson::dom::parser p;
    simdjson::dom::element data;
    std::string_view actual;
    uint64_t measurements = 1;
    test_require(!p.parse(result.out).get(data) &&
                     !data.at_pointer("/mixed/waves/0/requests/image/queue_evidence").get(actual) &&
                     actual == reason &&
                     !data.at_pointer("/mixed/by_kind/image/queue_measurements").get(measurements) &&
                     !measurements && data.at_pointer("/mixed/by_kind/image/mean_queue_seconds").is_null(),
                 "missing evidence reported");
  };
  api.history_enabled = false;
  missing("no_match");
  api.history_enabled = true;
  api.history_error = true;
  missing("history_unavailable");
  api.history_error = false;
  api.omit_id = true;
  missing("missing_response_id");
  api.omit_id = false;
  test_require(check(true).code != 0, "invalid runs rejected");
}
