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
  const auto drafting=test_value(parse({"--model","m","--ple","e","--prompt","hi","--draft"}));
  test_require(drafting.draft && drafting.drafts==3,"drafting: three chained drafts by default");
  test_require(!test_value(parse({"--model","m","--ple","e","--prompt","hi"})).draft,"drafting by default");
  // The MTP block chains 1 to 3 drafts (the verify kernels take four tokens), greedy or sampled.
  test_require(test_value(parse({"--model","m","--ple","e","--prompt","hi","--draft","--spec-draft-n-max","1"})).drafts==1,
      "one draft");
  test_require(test_value(parse({"--model","m","--ple","e","--draft","--spec-draft-n-max","2"})).drafts==2,"two drafts");
  test_require(!parse({"--model","m","--ple","e","--draft","--spec-draft-n-max","4"}),"accepted four drafts");
  test_require(!parse({"--model","m","--ple","e","--draft","--spec-draft-n-max","0"}),"accepted no drafts");
  test_require(!parse({"--model","m","--ple","e","--draft","--spec-draft-n-max","x"}),"accepted a draft count of x");
  test_require(!parse({"--model","m","--ple","e","--draft","--spec-draft-n-max"}),"accepted no draft count");
  test_require(!parse({"--model","m","--ple","e","--draft","--spec-draft-p-min","0.5"}),"accepted a draft threshold");
  test_require(bool(parse({"--model","m","--ple","e","--draft"})),"drafting in chat at the default temperature");
  test_require(bool(parse({"--model","m","--ple","e","--draft","--temp","0"})),"greedy drafting in chat");
  test_require(bool(parse({"--model","m","--ple","e","--prompt","hi","--draft","--temp","0.5"})),"sampled drafting");
  test_require(!parse({"--model","m","--ple","e","--prompt","hi","--exact"}),"accepted --exact");
  test_require(!parse({"--model","m","--ple","e","--prompt","hi","--backend","vulkan"}),"accepted Vulkan");
  test_require(bool(parse({"--model","m","--ple","e","--prompt","hi","--backend","level-zero"})),"Level Zero");
  test_require(test_value(parse({"--model","m","--ple","e"})).kv==KvCacheType::f32,"the KV cache defaults to FP32");
  test_require(test_value(parse({"--model","m","--ple","e","--cache-type-k","nvfp4","--cache-type-v","nvfp4"})).kv==
      KvCacheType::nvfp4,"NVFP4 KV cache");
  test_require(!parse({"--model","m","--ple","e","--cache-type-v","nvfp4"}),"accepted NVFP4 values alone");
  test_require(!parse({"--model","m","--ple","e","--cache-type-k"}),"accepted --cache-type-k without a type");
  test_require(test_value(parse({"--model","m","--ple","e","--prompt-cache","c.state"})).prompt_cache=="c.state","the prompt cache file");
  test_require(test_value(parse({"--model","m","--ple","e"})).prompt_cache.empty(),"no prompt cache by default");
  test_require(!parse({"--model","m","--ple","e","--prompt-cache"}),"accepted --prompt-cache without a file");
  test_require(!parse({"--model","m","--ple","e","--prompt-cache","c.state","--draft"}),"accepted a prompt cache with --draft");
  const auto flags=test_value(parse({"--model","m","--ple","e","--prompt-cache","c.state","--prompt-cache-ro","--prompt-cache-all"}));
  test_require(flags.prompt_cache_ro && flags.prompt_cache_all,"the companion flags");
  test_require(!test_value(parse({"--model","m","--ple","e","--prompt-cache","c.state"})).prompt_cache_ro,"read-write by default");
  test_require(!parse({"--model","m","--ple","e","--prompt-cache-ro"}),"accepted --prompt-cache-ro without a file");
  test_require(!parse({"--model","m","--ple","e","--prompt-cache-all"}),"accepted --prompt-cache-all without a file");
}
