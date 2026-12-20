#include "cli/asr.hpp"
#include "core/test_support.hpp"
#include <array>
#include <initializer_list>
using namespace zero;
using namespace zero::cli;
namespace {
Result<AsrOptions> parse(std::initializer_list<std::string_view> args) {
  return parse_asr({args.begin(), args.size()});
}
void reject(std::initializer_list<std::string_view> args) {
  test_require(!parse(args), "invalid ASR arguments rejected");
}
} // namespace
int main() {
  auto defaults = test_value(parse({"--model", "model", "--audio", "speech.wav"}));
  test_require(defaults.model == "model" && defaults.audio == "speech.wav" && defaults.language.empty() &&
                   defaults.context.empty() && defaults.max_tokens == 1024 && !defaults.json,
               "ASR defaults");
  auto all = test_value(parse({"--audio", "a.wav", "-m", "dir", "--language", "German", "--context",
                               "proper nouns", "--max-tokens", "25", "--output", "json"}));
  test_require(all.model == "dir" && all.audio == "a.wav" && all.language == "German" &&
                   all.context == "proper nouns" && all.max_tokens == 25 && all.json,
               "all ASR options");
  test_require(!test_value(parse({"--model", "m", "--audio", "a", "--output", "text"})).json,
               "explicit text output");
  test_require(test_value(parse({"--model", "m", "--audio", "a", "--context", "-prefix"})).context == "-prefix",
               "dash in context");
  auto stream = test_value(parse({"-m","m","--audio","-","--stream"}));
  test_require(stream.stream && stream.json,"streaming JSON lines");
  test_require(defaults.chunk_seconds == 1200 &&
                   test_value(parse({"-m","m","--audio","x","--chunk-seconds","60"})).chunk_seconds == 60,
               "offline chunk target");
  for (auto value : {"0", "-1", "1201", "60s", "1.5"})
    reject({"-m","m","--audio","x","--chunk-seconds",value});
  reject({"-m","m","--audio","x","--chunk-seconds","60","--stream"});
  reject({"-m","m","--audio","x","--chunk-seconds","60","--chunk-seconds","10"});
  reject({"-m","m","--audio","-"});
  reject({"-m","m","--audio","x","--stream","--stream"});
  reject({"-m","m","--audio","x","--stream","--output","text"});
  reject({});
  reject({"--model", "m"});
  reject({"--audio", "a"});
  reject({"--model", "", "--audio", "a"});
  reject({"--model", "m", "--audio", ""});
  reject({"--model", "m", "--audio"});
  reject({"--model", "--audio", "a"});
  reject({"--model", "m", "--audio", "a", "--wat", "x"});
  reject({"--model", "m", "--audio", "a", "stray"});
  reject({"--model", "m", "--audio", "a", "-m", "n"});
  reject({"--model", "m", "--audio", "a", "--audio", "b"});
  reject({"--model", "m", "--audio", "a", "--language", "German", "--language", "French"});
  reject({"--model", "m", "--audio", "a", "--context", "x", "--context", "y"});
  reject({"--model", "m", "--audio", "a", "--output", "text", "--output", "json"});
  reject({"--model", "m", "--audio", "a", "--max-tokens", "1", "--max-tokens", "2"});
  for (auto n : {"0", "-1", "+1", "1x", "4294967296", ""})
    reject({"--model", "m", "--audio", "a", "--max-tokens", n});
  reject({"--model", "m", "--audio", "a", "--output", "yaml"});
  reject({"--model", "m", "--audio", "a", "--language", ""});
  test_require(test_value(format_asr("German", "Hallo", false, false)) == "Hallo\n", "plain transcription");
  test_require(test_value(format_asr("German", "Hi \"there\"\n\\\t\x01", true, true)) ==
                   "{\"language\":\"German\",\"text\":\"Hi \\\"there\\\"\\n\\\\\\t\\u0001\",\"exhausted\":true}\n",
               "JSON escaping and status");
  test_require(test_value(format_asr("日本語", "こんにちは", false, true)) ==
                   "{\"language\":\"日本語\",\"text\":\"こんにちは\",\"exhausted\":false}\n",
               "UTF-8 preserved");
  test_require(!format_asr("", std::string_view("\xff", 1), false, true), "invalid UTF-8 rejected in JSON");
  for (auto invalid : {std::string_view("\xc0\x80", 2), std::string_view("\xed\xa0\x80", 3),
                       std::string_view("\xf4\x90\x80\x80", 4), std::string_view("\xe2\x82", 2)})
    test_require(!format_asr(invalid, "", false, true), "malformed UTF-8 rejected");
  test_require(asr_help().find("--audio") != std::string_view::npos, "ASR help");
}
