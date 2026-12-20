#include "qwen-asr/transcriber.hpp"
#include "core/test_support.hpp"
#include <cstdlib>
#include "core/file_read.hpp"
#include <fstream>
#include <cstdio>

namespace {
using namespace zero;
template <class T> std::vector<T> load(const std::string& path) {
  std::ifstream in(path, std::ios::binary | std::ios::ate);
  auto bytes = in.tellg();
  test_require(in && bytes > 0 && bytes % std::streamoff(sizeof(T)) == 0, "invalid corpus fixture");
  std::vector<T> values(size_t(bytes) / sizeof(T));
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(values.data()), bytes)), "short fixture");
  return values;
}
void corpus(asr::Transcriber& model, const std::string& dir, uint32_t count) {
  uint32_t failures = 0;
  for (uint32_t i = 0; i < count; ++i) {
    auto path = dir + "/" + std::to_string(i);
    auto pcm = load<float>(path + ".f32");
    auto ids = load<uint32_t>(path + ".ids");
    std::ifstream text(path + ".txt");
    auto expected = test_value(read_text(text, path));
    auto result = test_value(model.transcribe(pcm, "", "", 256));
    bool ok = !result.exhausted && ids == result.ids && result.language + "\n" + result.text == expected;
    std::fprintf(stderr, "fixture %u %s: %zu tokens (%s)\n", i, ok ? "exact" : "mismatch", result.ids.size(),
                 result.language.c_str());
    if (!ok) {
      ++failures;
      for (size_t j = 0; j < std::min(ids.size(), result.ids.size()); ++j)
        if (ids[j] != result.ids[j]) std::fprintf(stderr, "id %zu expected %u got %u\n", j, ids[j], result.ids[j]);
      std::fprintf(stderr, "expected %s\nreceived %s\n", expected.c_str(), result.text.c_str());
    }
  }
  test_require(!failures, "native transcript, language and token IDs");
}
} // namespace
int main(int argc, char** argv) {
  using namespace zero;
  test_require(!asr::Transcriber::load("build/asr-no-such-model"), "missing ASR model");
  if (const char* root = std::getenv("ZERO_ASR_TEST_MODEL")) {
    auto model = test_value(asr::Transcriber::load(root));
    if (const char* path = std::getenv("ZERO_ASR_TEST_RECORDING")) {
      auto file = test_value(audio::WavFile::open(path));
      std::stop_source cancel;
      auto interrupted = model.transcribe_file(file, "", "", 1, 1, cancel.get_token(),
          [&](const auto&, const auto&) { cancel.request_stop(); });
      test_require(!interrupted && cancel.stop_requested(), "cancel between recording segments");
      auto limited = test_value(model.transcribe_file(file, "", "", 1, 1));
      test_require(limited.exhausted && limited.ids.size() >= 2 && limited.peak_kv_bytes > 0,
                   "one budget per chunk and successful restart");
    }
    if (argc == 2) {
      auto dir = std::getenv("ZERO_ASR_CORPUS");
      test_require(dir != nullptr, "missing corpus directory");
      corpus(model, dir, test_value(parse_number<uint32_t>(argv[1], "case count")));
    }
    std::vector<float> silence(16000);
    std::stop_source stop;
    stop.request_stop();
    test_require(!model.transcribe(silence, "", "", 8, stop.get_token()), "cancel before submission");
    test_require(!model.transcribe(silence, "NoSuchLanguage", "", 8), "unsupported language");
    test_require(!model.transcribe(silence, "", "", 65536), "prompt plus output exceeds limit");
    auto limited = test_value(model.transcribe(silence, "", "", 1));
    test_require(limited.exhausted && limited.ids.size() == 1, "bounded generation");
    auto result = test_value(model.transcribe(silence, "", "", 16));
    test_require(!result.exhausted && result.text.empty() && !result.ids.empty(), "silence, EOS and state reset");
  }
}
