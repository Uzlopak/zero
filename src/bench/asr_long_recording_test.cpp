#include "audio/wav_file.hpp"
#include "bench/media_test.hpp"
#include <iostream>
#include <string_view>

namespace {
using namespace zero;
using namespace zero::media_test;
int stub(int argc, char **argv) {
  if (argc != 5)
    return -1;
  const std::string_view path = argv[2];
  auto wav = test_value(audio::WavFile::open(std::string(path)));
  const auto pcm = wav.pcm();
  std::string text, language;
  if (path.ends_with("jfk.wav")) {
    text = "hello";
    language = "English";
  } else if (path.ends_with("asr_zh.wav")) {
    text = "世界";
    language = "Chinese";
  } else {
    test_require(pcm.frames == 1195 * 16000 + 2 * 16000 + 64001, "boundary length");
    const auto offset = 1195 * 32000 - size_t(400) * 2;
    test_require(pcm.bytes[offset - 1] == 0 && pcm.bytes[offset] == 0x9c && pcm.bytes[offset + 1] == 0xff,
                 "boundary clip placement");
    text = "hello世界";
    language = "English,Chinese";
  }
  std::cout << "{\"audio_seconds\":" << double(pcm.frames) / 16000 << ",\"transcription\":{\"text\":\""
            << text << "\",\"language\":\"" << language << "\",\"exhausted\":false}}\n";
  return 0;
}
} // namespace
int main(int argc, char **argv) {
  if (argc > 1)
    return stub(argc, argv);
  TempDir t;
  wav(t.path + "/jfk.wav", 400);
  wav(t.path + "/asr_zh.wav", 64001);
  auto cmd = std::vector<std::string>{MEDIA_TOOL_PATH, argv[0], "model", t.path};
  auto result = run(cmd);
  test_require(result.code == 0, result.err);
  test_require(result.out.contains("hello世界"), "boundary and isolated transcripts");
  auto copy = cmd;
  const auto path = t.path + "/fixture.wav";
  copy.insert(copy.end(), {"--save-wav", path});
  test_require(run(copy).code == 0 && test_value(audio::WavFile::open(path)).pcm().frames == 1201 * 16000 + 1,
               "export the same production boundary fixture for upload benchmarks");
  test_require(run(copy).code != 0, "do not replace an existing WAV");
  const auto saved = t.path + "/saved.json";
  write(
      saved,
      R"({"audio_seconds":1201,"transcription":{"text":"hello世界","language":"English,Chinese","exhausted":false}})");
  cmd.insert(cmd.end(), {"--result", saved});
  result = run(cmd);
  test_require(result.code == 0, "saved result");
  write(
      saved,
      R"({"audio_seconds":1201,"transcription":{"text":"wrong","language":"English,Chinese","exhausted":false}})");
  result = run(cmd);
  test_require(result.code != 0 && result.err.contains("differs"), "incorrect join rejected");
}
