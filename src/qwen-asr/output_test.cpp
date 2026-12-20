#include "qwen-asr/output.hpp"
#include "core/test_support.hpp"

int main() {
  using namespace zero;
  using namespace zero::asr;
  std::string joined = "very";
  append_segment(joined, "very good.", "English", "English");
  append_segment(joined, "你好", "English", "Chinese");
  append_segment(joined, "世界", "Chinese", "Chinese");
  test_require(joined == "very very good.你好世界", "separate words without deleting real repetitions");
  test_require(test_value(normalize_language(" gErMan ")) == "German", "normalize language");
  test_require(!normalize_language("Klingon") && !normalize_language(" "), "reject unsupported language");
  auto output = parse_output(" language German<asr_text> Hallo Welt. ");
  test_require(output.language == "German" && output.text == "Hallo Welt.", "parse tagged output");
  output = parse_output("language None<asr_text>");
  test_require(output.language.empty() && output.text.empty(), "silence output");
  output = parse_output("language None<asr_text>words");
  test_require(output.language.empty() && output.text == "words", "unknown language retains text");
  output = parse_output("plain words");
  test_require(output.language.empty() && output.text == "plain words", "untagged output");
  output = parse_output("\xc2\xa0language English<asr_text> hello\xe3\x80\x80");
  test_require(output.language == "English" && output.text == "hello", "trim Unicode whitespace");
  output = parse_output(" language English<asr_text>Hello ", "German");
  test_require(output.language == "German" && output.text == "language English<asr_text>Hello",
               "forced language output is plain text");
  output = parse_output("language English<asr_text>" + std::string(21, 'a'));
  test_require(output.text == "a", "collapse repeated characters");
  std::string repeated;
  for (int i = 0; i < 20; ++i) repeated += "ab";
  output = parse_output("language English<asr_text>" + repeated);
  test_require(output.text == "ab", "collapse repeated patterns");
  repeated.clear();
  for (int i = 0; i < 21; ++i) repeated += "é";
  output = parse_output("language French<asr_text>" + repeated);
  test_require(output.text == "é", "collapse repeated Unicode characters");
}
