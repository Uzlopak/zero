#include "cli/cli.hpp"
#include "core/test_support.hpp"

namespace {
void maps(std::vector<const char*> in, const std::vector<std::string>& expected) {
  zero::test_require(zero::cli_llama_aliases(in)==expected,expected.empty()?"empty":expected.back());
}
}
int main() {
  maps({"zero","-m","a.gguf","-p","hi","-n","5","-c","64","-s","7","-cnv"},
       {"zero","--model","a.gguf","--prompt","hi","--predict","5","--ctx-size","64","--seed","7",
        "--conversation"});
  maps({"zero","--n-predict","1","--conversation"},{"zero","--predict","1","--conversation"});
  // Former zero spellings, and llama.cpp options no parser takes, stay as typed; the parsers reject them.
  maps({"zero","--gguf","a","--chat","--max-tokens","1","-f","x","-sys","y"},
       {"zero","--gguf","a","--chat","--max-tokens","1","-f","x","-sys","y"});
  // A value that looks like an option stays as typed.
  maps({"zero","-p","-n","--alias","-m","--api-key","-c","--draft","-n","3"},
       {"zero","--prompt","-n","--alias","-m","--api-key","-c","--draft","--predict","3"});
  // llama.cpp's KV cache types; the value after each stays as typed.
  maps({"zero","-ctk","nvfp4","-ctv","nvfp4","-n","1"},
       {"zero","--cache-type-k","nvfp4","--cache-type-v","nvfp4","--predict","1"});
  maps({"zero","--trace","-n","-n","2"},{"zero","--trace","-n","--predict","2"});
  maps({"zero","--expert-cache-max-slots","-n","-n","2"},{"zero","--expert-cache-max-slots","-n","--predict","2"});
  maps({"zero","--expert-cache-idle-timeout","-n","-n","2"},{"zero","--expert-cache-idle-timeout","-n","--predict","2"});
  zero::test_require(zero::cli_help().contains("--expert-cache-idle-timeout"),"idle timeout missing from help");
  zero::test_require(zero::cli_help().contains("split-experts"),"missing expert splitter");
  for (const char* flag:{"--repeat-penalty","--repeat-last-n","--presence-penalty","--frequency-penalty"}) {
    maps({"zero",flag,"-n","-n","2"},{"zero",flag,"-n","--predict","2"});
    zero::test_require(zero::cli_help().contains(flag),"missing penalty flag");
  }
  for (const char* flag:{"--expert-cache-memory-reserve-mib","--expert-cache-read-threads","--expert-cache-unpacked-path"}) {
    maps({"zero",flag,"-n","-n","2"},{"zero",flag,"-n","--predict","2"});
    zero::test_require(zero::cli_help().contains(flag),"missing expert tuning flag");
  }
  maps({"zero","-m"},{"zero","--model"});
  maps({},{});
  maps({"zero","serve","-np","2","--parallel","-n","-n","3"},
       {"zero","serve","--parallel","2","--parallel","-n","--predict","3"});
  // The help names every option a model run needs, Qwen4's engram table included.
  for (const char* option:{"-m,","-p,","-cnv,","-n,","-c,","--ple","--expert-cache-max-slots","--temp","--top-p","--top-k","--min-p","--inspect-model","--fit","--grammar-file","--json-schema-file","--cache-disk","--generate","--trace","--trace-graph","-ctk,","-ctv,","-s,","serve","bench"})
    zero::test_require(zero::cli_help().find(option)!=std::string_view::npos,option);
}
