#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"
#include <semaphore>
#include <chrono>
#include <thread>

namespace {
using namespace zero;
using namespace zero::serve;

std::string wave(char sample) {
  std::string wav("RIFF\x24\x02\0\0WAVEfmt \x10\0\0\0\1\0\1\0\x80\x3e\0\0\0\x7d\0\0\2\0\x10\0data\0\2\0\0", 44);
  return wav + std::string(512, sample);
}
std::string part(std::string name, std::string data) {
  return "--xyz\r\nContent-Disposition: form-data; name=\"" + name + "\"" +
         (name == "file" ? "; filename=\"ignore.wav\"\r\nContent-Type: audio/wav" : "") + "\r\n\r\n" + data +
         "\r\n";
}
HttpCall upload(std::string body) {
  return {"POST",      "/v1/audio/transcriptions", "Bearer key", "multipart/form-data; boundary=\"xyz\"",
          "localhost", body + "--xyz--\r\n"};
}
ApiTestResponse call(ServeApi& api, HttpCall req) {
  ApiTestResponse r;
  api.handle(req, r);
  return r;
}
std::string audio_part(char sample) {
  constexpr std::string_view table = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  unsigned bits = 0, live = 0;
  std::string out;
  for (char c : wave(sample)) {
    bits = (bits << 8) | static_cast<unsigned char>(c);
    live += 8;
    while (live >= 6) {
      live -= 6;
      out += table[(bits >> live) & 63];
    }
  }
  if (live) out += table[(bits << (6 - live)) & 63];
  while (out.size() % 4) out += '=';
  return R"({"type":"input_audio","input_audio":{"data":")" + out + R"(","format":"wav"}})";
}
HttpCall chat(std::string body) {
  return {"POST",       "/v1/chat/completions",
          "Bearer key", "application/json",
          "localhost",  R"({"messages":[{"role":"user","content":[)" + body + "]}]}"};
}
} // namespace
int main() {
  const auto file = part("file", wave(1));
  ApiOptions options;
  options.api_key = "key";
  ServeApi off(fake_engine(), options);
  test_require(call(off, upload(file)).status == 404 && call(off, chat(audio_part(1))).status == 400, "disabled");
  auto engine = fake_engine();
  std::binary_semaphore entered(0), resume(0);
  unsigned calls = 0;
  engine.transcribe = [&](const AudioUpload& input, const auto& cancelled) -> Result<asr::Transcription> {
    ++calls;
    const auto sample = input.pcm.bytes.front();
    if (sample == 3) {
      entered.release();
      resume.acquire();
      if (cancelled()) return failure("cancelled");
    }
    if (sample == 6) {
      test_require(cancelled(), "client disconnect is visible during inference");
      return failure("cancelled");
    }
    if (sample == 4) return failure("private server detail", ErrorCode::level_zero);
    asr::Transcription output{};
    output.language = "English";
    output.text = sample == 1 ? "a\"b\n" : "second";
    output.exhausted = sample == 5;
    if (!input.prompt.empty()) test_require(input.prompt == "hint" && input.language == "English", "options");
    return output;
  };
  auto paired = fake_engine();
  paired.asr_pairs = true;
  std::counting_semaphore<2> two(0), finish(0);
  paired.transcribe = [&](const AudioUpload&, const auto&) -> Result<asr::Transcription> {
    two.release();
    finish.acquire();
    return asr::Transcription{};
  };
  ServeApi concurrent(std::move(paired), options);
  {
    std::jthread first([&] { test_require(call(concurrent, upload(file)).status == 200, "first ASR"); });
    std::jthread second([&] { test_require(call(concurrent, upload(file)).status == 200, "second ASR"); });
    for (int i = 0; i < 2; ++i) test_require(two.try_acquire_for(std::chrono::seconds(5)), "two ASR slots");
    test_require(call(concurrent, upload(file)).status == 429 && call(concurrent, chat(audio_part(1))).status == 429,
                 "both audio routes share the admission limit");
    finish.release(2);
  }
  ServeApi api(std::move(engine), options);
  auto req = upload(file);
  req.authorization.clear();
  test_require(call(api, req).status == 401, "protected");
  req = upload(file);
  req.method = "GET";
  test_require(call(api, req).status == 405, "method");
  req = upload(file);
  req.content_type = "application/json";
  test_require(call(api, req).status == 415, "media type");
  req = upload(file);
  req.body.resize((8u << 20) + 1);
  test_require(call(api, req).status == 413, "size bound");
  req = upload(file);
  req.body.resize(req.body.size() - 4);
  test_require(call(api, req).status == 400, "missing end");
  for (auto invalid : {file + file, part("file", "http://host/test.wav"), part("file", "/tmp/file"),
                       part("language", "abc") + file, part("response_format", "srt") + file,
                       part("url", "test") + file, part("prompt", std::string(4097, 'x')) + file,
                       part("prompt", std::string(1, '\xff')) + file, part("model", "wrong") + file}) {
    test_require(call(api, upload(invalid)).status == 400, "bad multipart");
  }
  test_require(
      call(api, chat(audio_part(1) + R"(,{"type":"input_audio","input_audio":{"data":"AA==","format":"wav"}})"))
                  .status == 400 &&
          !calls,
      "validate before submission");
  struct Disconnect : ApiTestResponse {
    unsigned checks = 0;
    bool alive() override { return ++checks == 1; }
  } gone;
  api.handle(upload(part("file", wave(6))), gone);
  test_require(!gone.status && calls == 1, "disconnect suppresses output");
  auto good =
      call(api, upload(file + part("language", "english") + part("prompt", "hint") + part("model", "qwen3-asr")));
  test_require(good.status == 200 && good.body.contains(R"("text":"a\"b\n")") &&
                   good.body.contains("\"exhausted\":false"),
               "JSON");
  auto plain = call(api, upload(part("response_format", "text") + part("file", wave(2))));
  test_require(plain.status == 200 && plain.body == "second", "plain text");
  auto combined = call(api, chat(audio_part(1) + R"(,{"type":"text","text":"+"},)" + audio_part(2)));
  test_require(combined.status == 200 && combined.body.contains(R"(a\"b\n+second)"),
               "ordered escaped transcripts");
  auto bad = call(api, upload(part("file", wave(4))));
  test_require(bad.status == 500 && !bad.body.contains("private"), "private error");
  test_require(call(api, chat(audio_part(5))).status == 422, "no truncated handoff");
  std::thread runner([&] { call(api, upload(part("file", wave(3)))); });
  test_require(entered.try_acquire_for(std::chrono::seconds(5)), "ASR entered");
  test_require(call(api, upload(file)).status == 429 && call(api, chat(audio_part(2))).status == 429,
               "no audio backlog");
  test_require(call(api, chat(R"({"type":"text","text":"independent"})")).status == 200, "text still serves");
  api.cancel();
  resume.release();
  runner.join();
  test_require(call(api, upload(file)).status == 503, "shutdown");
}
