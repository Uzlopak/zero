#include "qwen35_cli_options.hpp"
#include "test_support.hpp"

#include <initializer_list>
#include <vector>

namespace {
using namespace zero;
Result<Qwen35CliOptions> parse(std::initializer_list<const char*> flags) {
  std::vector<const char*> argv{"zero"};
  argv.insert(argv.end(),flags.begin(),flags.end());
  return parse_qwen35_cli(int(argv.size()),argv.data());
}
}

int main() {
  for (const char* old:{"--gguf","--max-tokens","--context"})
    test_require(!parse({"--model","m","--prompt","hi",old,"1"}),"a former spelling was accepted");
  const auto plain=test_value(parse({"--model","m","--prompt","hi"}));
  test_require(!plain.chat && plain.prompt=="hi" && plain.temperature==0 && !plain.gpu.draft && plain.gpu.int8,
      "prompt defaults");
  const auto chat=test_value(parse({"--conversation","--model","m","--ctx-size","512","--predict","9"}));
  test_require(chat.chat && chat.temperature==0.7 && chat.context==512 && chat.max_tokens==9,"chat options");
  const auto drafted=test_value(parse({"--model","m","--prompt","x","--draft","--exact"}));
  test_require(drafted.gpu.draft==3 && drafted.gpu.draft_p_min==0.f && !drafted.gpu.int8,"draft defaults");
  const auto limits=test_value(parse({"--model","m","--prompt","x","--draft","--spec-draft-n-max","5",
      "--spec-draft-n-min","2","--spec-draft-p-min","0.5","--temp","1","--seed","4","--top-p","0.5"}));
  test_require(limits.gpu.draft==5 && limits.gpu.draft_min==2 && limits.gpu.draft_p_min==0.5f &&
      limits.temperature==1 && limits.seed==4 && limits.top_p==0.5,"draft limits");
  test_require(plain.backend=="auto" && test_value(parse({"--model","m","--prompt","x","--backend","vulkan"})).backend=="vulkan","backend option");
  test_require(!parse({"--model","m","--prompt","x","--backend","cuda"}),"accepted an unknown backend");
  // As llama-cli: without a prompt, chat.
  const auto bare=test_value(parse({"--model","m"}));
  test_require(bare.chat && bare.temperature==0.7 && bare.prompt.empty(),"chat without a prompt");
  test_require(!parse({"--prompt","x"}),"accepted no model");
  test_require(!parse({"--model","m","--prompt","x","--conversation"}),"accepted both modes");
  test_require(!parse({"--model","m","--prompt","x","--spec-draft-p-min","0.5"}),"accepted p-min without --draft");
  test_require(!parse({"--model","m","--prompt","x","--draft","--spec-draft-n-max","2","--spec-draft-n-min","3"}),
      "accepted a minimum above the maximum");
  test_require(!parse({"--model","m","--prompt","x","--ctx-size","9"}),"accepted --ctx-size without chat");
  test_require(!parse({"--model","m","--prompt","x","--mtp","f"}),"accepted an Inkling option");
  test_require(!parse({"--model","m","--prompt"}),"accepted a missing value");
  return 0;
}
