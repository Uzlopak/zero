#include "cli/cli.hpp"
#include "core/test_support.hpp"

namespace {
void maps(std::vector<const char*> in, const std::vector<std::string>& expected) {
  zero::test_require(zero::cli_llama_aliases(in)==expected,expected.empty()?"empty":expected.back());
}
}
int main() {
  maps({"zero","-m","a.gguf","-p","hi","-n","5","-c","64","-s","7","-f","x","-sys","y","-cnv"},
       {"zero","--model","a.gguf","--prompt","hi","--predict","5","--ctx-size","64","--seed","7",
        "--file","x","--system-prompt","y","--conversation"});
  maps({"zero","--n-predict","1","--conversation"},{"zero","--predict","1","--conversation"});
  // Former zero spellings are not translated; the parsers reject them.
  maps({"zero","--gguf","a","--chat","--max-tokens","1"},{"zero","--gguf","a","--chat","--max-tokens","1"});
  // A value that looks like an option stays as typed.
  maps({"zero","-p","-n","-sys","-m","--api-key","-c","--draft","-n","3"},
       {"zero","--prompt","-n","--system-prompt","-m","--api-key","-c","--draft","--predict","3"});
  // llama.cpp's KV cache types; the value after each stays as typed.
  maps({"zero","-ctk","nvfp4","-ctv","nvfp4","-n","1"},
       {"zero","--cache-type-k","nvfp4","--cache-type-v","nvfp4","--predict","1"});
  maps({"zero","-m"},{"zero","--model"});
  maps({},{});
  // The help names every option a model run needs, Qwen4's engram table included.
  for (const char* option:{"-m,","-p,","-cnv,","-n,","-c,","--ple","--temp","--top-p","-ctk,","-ctv,","-s,","serve","bench"})
    zero::test_require(zero::cli_help().find(option)!=std::string_view::npos,option);
}
