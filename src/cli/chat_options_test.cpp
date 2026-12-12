#include "cli/chat_options.hpp"
#include "core/test_support.hpp"

#include <initializer_list>
#include <vector>

namespace {
using namespace zero;
Result<ChatCliOptions> parse(std::initializer_list<const char*> flags) {
  std::vector<const char*> argv{"zero"};
  argv.insert(argv.end(),flags.begin(),flags.end());
  return parse_chat_cli(int(argv.size()),argv.data());
}
}

int main() {
  for (const char* old:{"--gguf","--max-tokens","--context"})
    test_require(!parse({"--model","m","--prompt","hi",old,"1"}),"a former spelling was accepted");
  const auto plain=test_value(parse({"--model","m","--prompt","hi"}));
  test_require(!plain.chat && plain.prompt=="hi" && plain.temperature==0,"prompt defaults");
  const auto chat=test_value(parse({"--conversation","--model","m","--ctx-size","512","--predict","9"}));
  test_require(chat.chat && chat.temperature==0.7 && chat.context==512 && chat.max_tokens==9,"chat options");
  const auto sampled=test_value(parse({"--model","m","--prompt","x","--temp","1","--seed","4","--top-p","0.5"}));
  test_require(sampled.temperature==1 && sampled.seed==4 && sampled.top_p==0.5,"sampling options");
  // As llama-cli: without a prompt, chat.
  const auto bare=test_value(parse({"--model","m"}));
  test_require(bare.chat && bare.temperature==0.7 && bare.prompt.empty(),"chat without a prompt");
  test_require(!parse({"--prompt","x"}),"accepted no model");
  test_require(!parse({"--model","m","--prompt","x","--conversation"}),"accepted both modes");
  test_require(!parse({"--model","m","--prompt","x","--ctx-size","9"}),"accepted --ctx-size without chat");
  test_require(!parse({"--model","m","--prompt","x","--draft"}),"accepted an option this parser does not own");
  test_require(!parse({"--model","m","--prompt"}),"accepted a missing value");
  return 0;
}
