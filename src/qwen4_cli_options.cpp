#include "qwen4_cli_options.hpp"

#include <vector>

namespace zero {
Result<Qwen4CliOptions> parse_qwen4_cli(int argc, const char* const* argv) {
  Qwen4CliOptions o;
  std::vector<const char*> rest;
  for (int i=0;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--ple") {
      if (i+1==argc) return failure("--ple needs a file");
      o.engram=argv[++i];
      continue;
    }
    if (flag=="--draft") { o.draft=true; continue; }
    if (flag=="--exact" || flag.starts_with("--spec-draft"))
      return failure(std::string(flag)+" does not apply to Qwen4: its MTP block drafts one token");
    rest.push_back(argv[i]);
  }
  if (o.engram.empty()) return failure("Qwen4 needs its engram table: --ple FILE (*-engram-Q8_0.gguf_file)");
  ZERO_ASSIGN(common,parse_qwen35_cli(int(rest.size()),rest.data()));
  if (common.backend=="vulkan") return failure("Qwen4 runs on Level Zero only");
  if (o.draft && common.temperature!=0) return failure("Qwen4's --draft is greedy only for now: add --temp 0");
  o.common=std::move(common);
  return o;
}
}
