// What the server logs: request metadata and refusals, never prompt or reply text.
#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <mutex>

using namespace zero;
using namespace zero::serve;
namespace {
// One refused or broken request is one line that says why.
void one_failure_line() {
  std::string log;
  ApiOptions options;
  options.log = [&](std::string_view line) { log += std::string(line) + '\n'; };
  auto engine = fake_engine(512);
  engine.piece = [](int32_t) -> Result<std::string> { return failure("broken piece"); };
  ServeApi api(std::move(engine), std::move(options));
  for (const bool stream : {false, true}) {
    log.clear();
    ApiTestResponse response;
    api.handle({"POST", "/v1/chat/completions", "", "application/json", "localhost",
                std::string(R"({"messages":[{"role":"user","content":"hi"}],"stream":)") + (stream ? "true}" : "false}")},
               response);
    size_t lines = 0;
    for (auto at = log.find("broken piece"); at != std::string::npos; at = log.find("broken piece", at + 1)) ++lines;
    test_require(lines == 1, std::string(stream ? "streamed" : "plain") + " failure logged once: " + log);
  }
}
}
int main() {
  one_failure_line();
  std::string log;
  std::mutex mutex;
  ApiOptions options;
  options.log = [&](std::string_view line) {
    const std::lock_guard lock(mutex);
    log += std::string(line) + '\n';
  };
  ServeApi api(fake_engine(512), std::move(options));
  const auto call = [&](std::string path, std::string body) {
    ApiTestResponse response;
    api.handle({"POST", std::move(path), "", "application/json", "localhost", std::move(body)}, response);
    return response.status;
  };
  test_require(call("/v1/chat/completions", R"({"messages":[{"role":"user","content":"secretword"}]})") == 200, "completion");
  for (const auto* part : {"chatcmpl-", "POST /v1/chat/completions", "prompt tokens", "reading", "stop", "decode", "total"})
    test_require(log.contains(part), std::string("logs ") + part + "\n" + log);
  test_require(!log.contains("secretword"), "no prompt or reply text: " + log);
  log.clear();
  test_require(call("/v1/chat/completions", "{}") == 400 && log.contains("400 POST /v1/chat/completions: "), "refusal: " + log);
  log.clear();
  ApiTestResponse polled;
  api.handle({"GET", "/metrics", "", "", "localhost", ""}, polled);
  test_require(polled.status == 200 && log.empty(), "polling is quiet: " + log);
}
