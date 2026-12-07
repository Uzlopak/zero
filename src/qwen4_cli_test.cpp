#include "qwen4_cli_options.hpp"
#include "test_support.hpp"
#include <vector>

namespace {
using namespace zero;
Result<Qwen4CliOptions> parse(std::vector<const char*> arguments) {
  arguments.insert(arguments.begin(),"zero");
  return parse_qwen4_cli(int(arguments.size()),arguments.data());
}
}
int main() {
  const auto options=test_value(parse({"--model","m","--ple","e","--prompt","hi","--predict","5"}));
  test_require(options.engram=="e" && options.common.gguf=="m" && options.common.prompt=="hi" &&
      options.common.max_tokens==5,"options");
  test_require(test_value(parse({"--ple","e","--model","m","--conversation"})).common.chat,"chat");
  test_require(test_value(parse({"--model","m","--ple","e"})).common.chat,"chat without a prompt");
  test_require(!parse({"--model","m","--prompt","hi"}),"accepted no engram");
  test_require(!parse({"--model","m","--prompt","hi","--ple"}),"accepted --ple without a file");
  test_require(test_value(parse({"--model","m","--ple","e","--prompt","hi","--draft"})).draft,"drafting");
  test_require(!test_value(parse({"--model","m","--ple","e","--prompt","hi"})).draft,"drafting by default");
  // The MTP block drafts one token, greedy or sampled.
  test_require(!parse({"--model","m","--ple","e","--prompt","hi","--draft","--spec-draft-n-max","2"}),"draft length");
  test_require(bool(parse({"--model","m","--ple","e","--draft"})),"drafting in chat at the default temperature");
  test_require(bool(parse({"--model","m","--ple","e","--draft","--temp","0"})),"greedy drafting in chat");
  test_require(bool(parse({"--model","m","--ple","e","--prompt","hi","--draft","--temp","0.5"})),"sampled drafting");
  test_require(!parse({"--model","m","--ple","e","--prompt","hi","--exact"}),"accepted --exact");
  test_require(!parse({"--model","m","--ple","e","--prompt","hi","--backend","vulkan"}),"accepted Vulkan");
  test_require(bool(parse({"--model","m","--ple","e","--prompt","hi","--backend","level-zero"})),"Level Zero");
}
