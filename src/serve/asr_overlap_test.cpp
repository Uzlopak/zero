#include "bench/media_test.hpp"
#include "serve/fake.hpp"
#include "serve/http.hpp"
#include <civetweb.h>
#include <simdjson.h>
#include <chrono>
#include <fstream>
#include <semaphore>
#include <thread>

namespace {
using namespace zero;
using namespace zero::serve;
using namespace std::chrono_literals;
using Connection = std::unique_ptr<mg_connection, decltype(&mg_close_connection)>;

Connection send_file(uint16_t port, const std::string& wav) {
  const auto body = "--probe\r\nContent-Disposition: form-data; name=\"file\"; filename=\"probe.wav\"\r\n"
                    "Content-Type: audio/wav\r\n\r\n" +
                    wav + "\r\n--probe--\r\n";
  const auto request =
      "POST /v1/audio/transcriptions HTTP/1.1\r\nHost: localhost\r\n"
      "Content-Type: multipart/form-data; boundary=probe\r\nConnection: close\r\nContent-Length: " +
      std::to_string(body.size()) + "\r\n\r\n" + body;
  char error[256]{};
  Connection connection(mg_connect_client("127.0.0.1", port, 0, error, sizeof error), mg_close_connection);
  test_require(bool(connection), error);
  test_require(mg_write(connection.get(), request.data(), request.size()) == int(request.size()), "upload");
  return connection;
}
std::pair<int, std::string> response(Connection c) {
  char error[256]{};
  test_require(mg_get_response(c.get(), error, sizeof error, 30000) >= 0, error);
  const auto status = mg_get_response_info(c.get())->status_code;
  std::string body;
  char buffer[1024];
  for (int n; (n = mg_read(c.get(), buffer, sizeof buffer)) > 0;) body.append(buffer, size_t(n));
  return {status, std::move(body)};
}
std::string receive(Connection c, int expected) {
  auto [status, body] = response(std::move(c));
  test_require(status == expected, "HTTP transcription status");
  return body;
}
} // namespace

int main() {
  media_test::TempDir tmp;
  auto path = tmp.path + "/speech.wav";
  std::optional<asr::Transcriber> model;
  const auto* dir = std::getenv("ZERO_ASR_TEST_MODEL");
  const auto* source = std::getenv("ZERO_ASR_TEST_WAV");
  test_require(!source || dir, "ZERO_ASR_TEST_WAV requires ZERO_ASR_TEST_MODEL");
  if (dir && source) {
    path = source;
    model.emplace(test_value(asr::Transcriber::load(dir)));
  } else {
    if (dir) std::cerr << "Skipping real ASR overlap: ZERO_ASR_TEST_WAV is not set\n";
    media_test::wav(path, 16000);
  }
  std::ifstream in(path, std::ios::binary);
  test_require(bool(in), "open WAV");
  const std::string wav{std::istreambuf_iterator<char>(in), {}};
  std::binary_semaphore entered(0), proceed(0), disconnected(0);
  unsigned calls = 0;
  auto engine = fake_engine();
  engine.transcribe = [&](const AudioUpload& input, const auto& cancelled) -> Result<asr::Transcription> {
    ++calls;
    // Hold admission until the second HTTP request has actually reached the server.
    if (calls == 2 || calls == 3) {
      entered.release();
      test_require(proceed.try_acquire_for(10s), "overlap probe timed out");
      if (calls == 3) {
        const auto limit = std::chrono::steady_clock::now() + 5s;
        while (!cancelled() && std::chrono::steady_clock::now() < limit) std::this_thread::sleep_for(1ms);
        test_require(cancelled(), "client disconnect must reach the transcriber");
        disconnected.release();
        return failure("cancelled");
      }
    }
    if (model && calls == 5) {
      unsigned polls = 0;
      const auto real_cancelled = [&] {
        // The second poll occurs inside the decoder loop after audio encoding.
        if (++polls == 2) {
          entered.release();
          test_require(proceed.try_acquire_for(10s), "real cancellation probe timed out");
          const auto limit = std::chrono::steady_clock::now() + 5s;
          while (!cancelled() && std::chrono::steady_clock::now() < limit) std::this_thread::sleep_for(1ms);
        }
        return cancelled();
      };
      auto result = model->transcribe(input.pcm, input.language, input.prompt, 1024, {}, real_cancelled);
      test_require(!result && result.error().message.contains("cancelled") && polls >= 2,
                   "real transcriber must observe disconnect after encoding");
      disconnected.release();
      return result;
    }
    if (model) return model->transcribe(input.pcm, input.language, input.prompt, 1024, {}, cancelled);
    asr::Transcription result{};
    result.text = "hello";
    result.language = "English";
    return result;
  };
  ServeApi api(std::move(engine), {});
  auto server = test_value(HttpServer::start(api, "127.0.0.1", 0));
  const auto send = [&] { return send_file(server->port(), wav); };
  auto baseline = receive(send(), 200);
  simdjson::dom::parser parser;
  simdjson::dom::element document;
  std::string_view text, language;
  bool exhausted = true;
  test_require(!parser.parse(baseline).get(document) && !document["text"].get(text) && !text.empty() &&
                   !document["language"].get(language) && !document["exhausted"].get(exhausted) && !exhausted,
               "baseline needs a nonempty transcript and language field, without exhaustion");
  for (bool cancel : {false, true}) {
    auto first = send();
    test_require(entered.try_acquire_for(5s), "wait for admission");
    test_require(receive(send(), 429).contains("busy"), "reject simultaneous transcription");
    if (cancel) first.reset();
    proceed.release();
    if (cancel)
      test_require(disconnected.try_acquire_for(6s), "observe cancellation");
    else
      test_require(receive(std::move(first), 200) == baseline, "overlap winner");
  }
  // The callback can signal just before releasing the admission mutex.
  const auto check_recovery = [&] {
    const auto limit = std::chrono::steady_clock::now() + 5s;
    for (;;) {
      auto [status, result] = response(send());
      if (status == 200) {
        test_require(result == baseline, "transcription recovery after disconnect");
        break;
      }
      test_require(status == 429 && std::chrono::steady_clock::now() < limit, "ASR admission did not recover");
      std::this_thread::sleep_for(1ms);
    }
  };
  check_recovery();
  if (model) {
    auto first = send();
    test_require(entered.try_acquire_for(60s), "wait for real transcriber after encoding");
    test_require(receive(send(), 429).contains("busy"), "real transcriber holds admission");
    first.reset();
    proceed.release();
    test_require(disconnected.try_acquire_for(6s), "real transcriber did not observe cancellation");
    check_recovery();
  }
  // The native backend advertises two slots. Hold both callbacks at admission
  // so a third upload cannot race an early completion.
  std::counting_semaphore<2> ready(0), release(0);
  auto paired = fake_engine();
  paired.asr_pairs = true;
  paired.transcribe = [&](const AudioUpload& input, const auto& cancelled) -> Result<asr::Transcription> {
    ready.release();
    test_require(release.try_acquire_for(10s), "paired admission timeout");
    if (model) {
      ZERO_ASSIGN(result, model->transcribe(input.pcm, input.language, input.prompt, 1024, {}, cancelled));
      test_require(result.paired_steps > 0, "native HTTP requests shared decoder steps");
      return result;
    }
    asr::Transcription result{};
    result.text = "hello";
    result.language = "English";
    return result;
  };
  ServeApi paired_api(std::move(paired), {});
  auto paired_server = test_value(HttpServer::start(paired_api, "127.0.0.1", 0));
  auto upload = [&] { return send_file(paired_server->port(), wav); };
  auto a = upload(), b = upload();
  test_require(ready.try_acquire_for(5s) && ready.try_acquire_for(5s), "two transcriptions admitted");
  test_require(receive(upload(), 429).contains("busy"), "third transcription rejected");
  release.release(2);
  test_require(receive(std::move(a), 200) == baseline && receive(std::move(b), 200) == baseline,
               "independent HTTP results match serial");
}
