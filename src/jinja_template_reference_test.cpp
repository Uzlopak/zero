#include "gguf.hpp"
#include "model_cli.hpp"
#include "test_support.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <iostream>
#include <simdjson.h>

namespace {
using namespace zero;
using model_cli_detail::InklingChat;
using Element = simdjson::dom::element;

template<class T>
T field(Element object, std::string_view key) {
  T value{};
  test_require(!object[key].get(value), key);
  return value;
}

void compare(InklingChat& chat, const Tokenizer& tokenizer, Element row) {
  const auto name = field<std::string_view>(row, "name");
  const auto mode = field<std::string_view>(row, "mode");
  const auto request = field<Element>(row, "request");
  std::vector<int32_t> actual;
  if (mode == "request") {
    actual = test_value(chat.request(simdjson::minify(request))).tokens;
  } else {
    test_require(mode == "first" || mode == "followup", "unknown reference mode");
    const auto messages = field<simdjson::dom::array>(request, "messages");
    std::optional<std::string_view> system;
    bool first = true;
    for (const auto message : messages) {
      const auto role = field<std::string_view>(message, "role");
      const auto content = field<std::string_view>(message, "content");
      if (role == "system") system = content;
      if (role == "assistant") {
        for (auto id : test_value(tokenizer.encode(content))) (void)test_value(chat.push(id));
      }
      if (role == "user") {
        actual = test_value(chat.turn(content, system, first));
        first = false;
      }
    }
  }

  std::vector<int32_t> expected;
  for (const auto item : field<simdjson::dom::array>(row, "ids")) {
    int64_t id;
    test_require(!item.get(id) && id >= 0 && id <= INT32_MAX, "invalid reference token ID");
    expected.push_back(static_cast<int32_t>(id));
  }
  const auto mismatch = std::ranges::mismatch(actual, expected);
  if (mismatch.in1 != actual.end() || mismatch.in2 != expected.end()) {
    std::cerr << name << " at token " << mismatch.in1 - actual.begin()
              << ": expected " << (mismatch.in2 == expected.end() ? -1 : *mismatch.in2)
              << ", got " << (mismatch.in1 == actual.end() ? -1 : *mismatch.in1) << '\n';
    test_require(false, "Inkling token IDs differ from reference");
  }
}
}

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc == 3, "usage: jinja_template_reference_test MODEL REFERENCE.json");
  auto file = test_value(GgufFile::open(argv[1]));
  auto tokenizer = test_value(Tokenizer::create(file));
  auto probe = test_value(JinjaTemplate::compile("H{% generation %}all{% endgeneration %}o"));
  const auto masked = test_value(probe.encode_request(tokenizer,
      R"({"messages":[{"role":"user","content":""}],"return_assistant_tokens_mask":true})"));
  test_require(masked.tokens == std::vector<int32_t>{91836} && masked.assistant_masks &&
               *masked.assistant_masks == std::vector<uint8_t>{1}, "partial BPE overlap marks the intact Hallo token");
  auto capture = test_value(JinjaTemplate::compile(
      "{% set v %}{% generation %}abc{% endgeneration %}{% endset %}{{ v|length }}"));
  const auto length = test_value(capture.encode_request(tokenizer,
      R"({"messages":[{"role":"user","content":""}],"return_assistant_tokens_mask":true})"));
  test_require(test_value(tokenizer.decode(length.tokens)) == "3", "tracking cannot change captured string values");
  auto chat = test_value(model_cli_detail::InklingChat::create(file, tokenizer));
  simdjson::dom::parser parser;
  simdjson::dom::array cases;
  test_require(!parser.load(argv[2]).get(cases) && cases.size(), "missing reference cases");
  for (const auto row : cases) compare(chat, tokenizer, row);
  std::cout << cases.size() << " reference token sequences matched\n";
}
