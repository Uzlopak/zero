#include "audio/wav.hpp"
#include "bench/media_test.hpp"
#include "core/test_support.hpp"
#include <bit>
#include <cmath>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <iterator>
#include <simdjson.h>

namespace {
using namespace zero;
using namespace zero::media_test;
uint32_t frames(const std::string &path) {
  std::ifstream f(path, std::ios::binary);
  test_require(bool(f), "stub WAV open");
  std::string bytes{std::istreambuf_iterator<char>(f), std::istreambuf_iterator<char>()};
  auto pcm = test_value(
      audio::parse_wav(std::span(reinterpret_cast<const uint8_t *>(bytes.data()), bytes.size()), UINT32_MAX));
  return pcm.frames;
}
std::string mode() {
  const char *p = std::getenv("ZERO_MEDIA_TEST_MODE");
  return p ? p : "";
}
int stub(int argc, char **argv) {
  if (argc > 1 && std::string_view(argv[1]) == "asr") {
    std::string file;
    for (int i = 2; i + 1 < argc; ++i)
      if (std::string_view(argv[i]) == "--audio")
        file = argv[i + 1];
    const auto n = frames(file);
    auto m = mode();
    if (m == "repeat") {
      std::ifstream f(file, std::ios::binary);
      std::string bytes{std::istreambuf_iterator<char>(f), std::istreambuf_iterator<char>()};
      auto p = test_value(audio::parse_wav(
          std::span(reinterpret_cast<const uint8_t *>(bytes.data()), bytes.size()), UINT32_MAX));
      size_t start = file.find("segment-00001") != std::string::npos   ? 400
                     : file.find("segment-00002") != std::string::npos ? 800
                                                                       : 0;
      for (size_t i = 0; i < n; ++i) {
        uint16_t bits = uint16_t(p.bytes[2 * i]) | (uint16_t(p.bytes[2 * i + 1]) << 8);
        test_require(std::bit_cast<int16_t>(bits) == int16_t(int(((start + i) % 600) % 201) - 100),
                     "repeated segment PCM");
      }
    }
    if (m == "large") {
      bool all = file.find("continuous.wav") != std::string::npos;
      bool second = file.find("segment-00001") != std::string::npos;
      int begin = all || !second ? 0 : 800, end = all ? 1600 : second ? 1600 : 800;
      std::cout << "{\"language\":\"English\",\"exhausted\":false,\"text\":\"";
      for (int i = begin; i < end; ++i)
        std::cout << (i == begin ? "" : " ") << (second && i == 800 ? "changed" : "w" + std::to_string(i));
      std::cout << "\"}\n";
      return 0;
    }
    const char *text = n == 1200 ? "hello" : "hello world";
    if (m == "case")
      text = file.find("continuous.wav") != std::string::npos ? "hello world" : "Hello, WORLD!";
    if (m == "unicode")
      text = file.find("continuous.wav") != std::string::npos ? "Straße café" : "STRASSE CAFÉ";
    if (m == "alignment")
      text = file.find("continuous.wav") != std::string::npos  ? "one two three four"
             : file.find("segment-00000") != std::string::npos ? "one two"
                                                               : "two four";
    std::cout << "{\"language\":\"English\",\"text\":\"" << text
              << "\",\"exhausted\":" << (m == "exhaust" ? "true" : "false") << "}\n";
    return 0;
  }
  if (argc == 5 && std::string_view(argv[1]) == "stub") {
    auto n = frames(argv[2]);
    auto count = test_value(parse_number<uint32_t>(argv[3], "runs"));
    auto m = mode();
    if (const char *log = std::getenv("ZERO_MEDIA_TEST_LOG")) {
      std::ofstream f(log, std::ios::app);
      f << n << " " << count << "\n";
    }
    for (uint32_t i = 0; i < count; ++i) {
      const char *text = m == "unstable" && i == 1 ? "changed" : n == 1200 ? "whole" : "piece";
      std::cout << "{\"run\":" << i << ",\"phase\":\"" << (i ? "warm" : "first")
                << "\",\"startup_ms\":800,\"wall_ms\":" << 10 + i + n / 1000.0
                << ",\"first_ms\":3,\"decode_ms\":1,\"transcription\":{\"language\":\""
                << (n == 1200 ? "English" : "German") << "\",\"text\":\"" << text
                << "\",\"exhausted\":false}}\n";
    }
    return 0;
  }
  return -1;
}
struct Json {
  simdjson::dom::parser parser;
  simdjson::dom::element root;
  explicit Json(const std::string &s) {
    test_require(parser.parse(s).get(root) == simdjson::SUCCESS, "parse sweep JSON");
  }
  uint64_t number(const char *path) {
    uint64_t n = 0;
    test_require(root.at_pointer(path).get(n) == simdjson::SUCCESS, "JSON integer");
    return n;
  }
  double real(const char *path) {
    double n = 0;
    test_require(root.at_pointer(path).get(n) == simdjson::SUCCESS, "JSON number");
    return n;
  }
  bool flag(const char *path) {
    bool n = false;
    test_require(root.at_pointer(path).get(n) == simdjson::SUCCESS, "JSON boolean");
    return n;
  }
  std::string_view string(const char *path) {
    std::string_view n;
    test_require(root.at_pointer(path).get(n) == simdjson::SUCCESS, "JSON string");
    return n;
  }
  size_t count(const char *path) {
    simdjson::dom::element element;
    if (root.at_pointer(path).get(element) != simdjson::SUCCESS || !element.is_array()) {
      test_require(false, "JSON array");
      return 0;
    }
    for (size_t i = 0;; ++i) {
      const auto item = root.at_pointer(std::string(path) + "/" + std::to_string(i));
      if (item.error() == simdjson::INDEX_OUT_OF_BOUNDS)
        return i;
      if (item.error() != simdjson::SUCCESS) {
        test_require(false, "JSON array element");
        return 0;
      }
    }
  }
};
std::vector<std::string> command(const std::string &executable, const std::string &file,
                                 const char *backend) {
  return {MEDIA_TOOL_PATH, backend, executable, "--model", "stub", "--audio", file, "--seconds", "0.025"};
}
void cli(const std::string &self) {
  TempDir t;
  auto file = t.path + "/input.wav", ref = t.path + "/known.txt";
  wav(file, 1200, 2);
  write(ref, "hello world");
  auto cmd = command(self, file, "--zero");
  cmd.insert(cmd.end(), {"--reference", ref, "--gpu-lock", t.path + "/lock"});
  auto output = run(cmd);
  test_require(output.code == 0, "CLI sweep passes");
  Json j(output.out);
  test_require(j.number("/total_frames") == 1200 && j.count("/runs/0/segments") == 3 &&
                   j.number("/runs/0/segments/1/offset_frames") == 400,
               "CLI cuts");
  test_require(j.number("/runs/0/against_known/reference_words") == 2 &&
                   j.number("/runs/0/against_continuous/reference_words") == 1 &&
                   j.real("/runs/0/wall_seconds") >= 0,
               "CLI comparisons and time");
  ::setenv("ZERO_MEDIA_TEST_MODE", "exhaust", 1);
  output = run(cmd);
  ::unsetenv("ZERO_MEDIA_TEST_MODE");
  test_require(output.code != 0, "exhaustion fails");
  Json exhausted(output.out);
  test_require(exhausted.flag("/exhausted"), "exhaustion reported");
  wav(file, 800);
  ::setenv("ZERO_MEDIA_TEST_MODE", "alignment", 1);
  output = run(cmd);
  ::unsetenv("ZERO_MEDIA_TEST_MODE");
  test_require(output.code == 0, "alignment sweep");
  Json aligned(output.out);
  test_require(aligned.number("/runs/0/against_continuous/edits/substitutions") == 1 &&
                   aligned.string("/runs/0/against_continuous/joins/0/repeated_words/0") == "two" &&
                   aligned.string("/runs/0/against_continuous/joins/0/nearby_edits/0/operation") ==
                       "substitute",
               "join alignment");
  wav(file, 300);
  ::setenv("ZERO_MEDIA_TEST_MODE", "case", 1);
  output = run(cmd);
  ::unsetenv("ZERO_MEDIA_TEST_MODE");
  test_require(output.code == 0, "case sweep");
  Json casing(output.out);
  test_require(casing.number("/runs/0/against_continuous/distance") == 0, "case and punctuation normalized");
  ::setenv("ZERO_MEDIA_TEST_MODE", "unicode", 1);
  output = run(cmd);
  ::unsetenv("ZERO_MEDIA_TEST_MODE");
  test_require(output.code == 0, "Unicode case sweep");
  Json unicode(output.out);
  test_require(unicode.number("/runs/0/against_continuous/distance") == 0, "Unicode case folding");
  wav(file, 1000);
  output = run(cmd);
  test_require(output.code == 0, "short tail sweep");
  Json tail(output.out);
  test_require(tail.count("/runs/0/segments") == 2 && tail.number("/runs/0/segments/1/frames") == 600,
               "short tail merged");
  wav(file, 1001);
  output = run(cmd);
  test_require(output.code == 0, "201-frame tail sweep");
  Json boundary(output.out);
  test_require(boundary.count("/runs/0/segments") == 3 && boundary.number("/runs/0/segments/2/frames") == 201,
               "201-frame tail retained");
  wav(file, 200);
  test_require(run(cmd).code != 0, "short source rejected");
  wav(file, 1000);
  auto bad = command(self, file, "--zero");
  bad.back() = "0.0125";
  test_require(run(bad).code != 0, "short segments rejected");
  wav(file, 600);
  auto repeated = command(self, file, "--zero");
  repeated.insert(repeated.end(), {"--repeat", "2"});
  ::setenv("ZERO_MEDIA_TEST_MODE", "repeat", 1);
  output = run(repeated);
  ::unsetenv("ZERO_MEDIA_TEST_MODE");
  test_require(output.code == 0, "repeated recording sweep");
  Json repeat_json(output.out);
  test_require(repeat_json.number("/total_frames") == 1200 && repeat_json.count("/runs/0/segments") == 3,
               "repeated frame coverage");
  auto huge = command(self, file, "--zero");
  huge.insert(huge.end(), {"--repeat", "99999999999"});
  test_require(run(huge).code != 0, "oversized repeated WAV rejected");
  wav(file, 800);
  auto large = command(self, file, "--zero");
  ::setenv("ZERO_MEDIA_TEST_MODE", "large", 1);
  output = run(large);
  ::unsetenv("ZERO_MEDIA_TEST_MODE");
  test_require(output.code == 0, "large alignment");
  Json big(output.out);
  test_require(big.number("/runs/0/against_continuous/distance") == 1 &&
                   big.number("/runs/0/against_continuous/operations/0/hyp_index") == 800 &&
                   big.string("/runs/0/against_continuous/joins/0/nearby_edits/0/operation") == "substitute",
               "large alignment and join");
}
void bench(const std::string &self) {
  TempDir t;
  auto file = t.path + "/input.wav", log = t.path + "/calls";
  wav(file, 1200);
  auto cmd = command(self, file, "--bench");
  cmd.insert(cmd.end(), {"--runs", "2"});
  ::setenv("ZERO_MEDIA_TEST_LOG", log.c_str(), 1);
  auto output = run(cmd);
  ::unsetenv("ZERO_MEDIA_TEST_LOG");
  test_require(output.code == 0, "benchmark sweep");
  Json j(output.out);
  test_require(j.flag("/stable") && j.count("/runs") == 2 &&
                   std::abs(j.real("/runs/0/continuous/wall_ms") - 12.2) < 1e-8 &&
                   std::abs(j.real("/runs/0/warm_total_ms") - 34.2) < 1e-8 &&
                   std::abs(j.real("/runs/1/warm_total_ms") - 37.2) < 1e-8 &&
                   j.count("/runs/0/language_differences") == 3 &&
                   j.number("/runs/0/continuous/startup_ms") == 800,
               "warm samples and languages");
  std::ifstream f(log);
  std::string calls{std::istreambuf_iterator<char>(f), std::istreambuf_iterator<char>()};
  test_require(calls == "1200 3\n400 3\n400 3\n400 3\n", "one process per cut");
  ::setenv("ZERO_MEDIA_TEST_MODE", "unstable", 1);
  output = run(cmd);
  ::unsetenv("ZERO_MEDIA_TEST_MODE");
  test_require(output.code != 0, "unstable transcript fails");
  Json unstable(output.out);
  test_require(!unstable.flag("/stable"), "unstable flag");
  cmd.insert(cmd.end(), {"--language", "English"});
  test_require(run(cmd).code != 0, "benchmark language rejected");
}
} // namespace
int main(int argc, char **argv) {
  if (argc > 1) {
    int status = stub(argc, argv);
    return status >= 0 ? status : 2;
  }
  test_require(::unsetenv("ZERO_MEDIA_TEST_MODE") == 0 && ::unsetenv("ZERO_MEDIA_TEST_LOG") == 0,
               "clear inherited stub environment");
  cli(argv[0]);
  bench(argv[0]);
}
