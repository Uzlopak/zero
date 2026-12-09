#include "qwen4_cli_options.hpp"

#include <charconv>
#include <vector>

namespace zero {
Result<Qwen4CliOptions> parse_qwen4_cli(int argc, const char* const* argv) {
  Qwen4CliOptions o;
  std::vector<const char*> rest;
  KvCacheTypes kv;
  for (int i=0;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--ple") {
      if (i+1==argc) return failure("--ple needs a file");
      o.engram=argv[++i];
      continue;
    }
    if (is_kv_cache_type_flag(flag)) {
      if (i+1==argc) return failure(std::string(flag)+" needs a type: f32 or nvfp4");
      ZERO_CHECK(kv.set(flag,argv[++i]));
      continue;
    }
    if (flag=="--prompt-cache") {
      if (i+1==argc) return failure("--prompt-cache needs a file");
      o.prompt_cache=argv[++i];
      continue;
    }
    if (flag=="--prompt-cache-ro") { o.prompt_cache_ro=true; continue; }
    if (flag=="--prompt-cache-all") { o.prompt_cache_all=true; continue; }
    if (flag=="--draft") { o.draft=true; continue; }
    if (flag=="--spec-draft-n-max") {
      // The verify kernels take the selected token and at most three drafts.
      const std::string_view n=i+1<argc?argv[++i]:"";
      const auto [end,error]=std::from_chars(n.data(),n.data()+n.size(),o.drafts);
      if (n.empty() || error!=std::errc() || end!=n.data()+n.size() || o.drafts<1 || o.drafts>3)
        return failure("--spec-draft-n-max needs 1 to 3 for Qwen4");
      continue;
    }
    if (flag=="--exact" || flag.starts_with("--spec-draft"))
      return failure(std::string(flag)+" does not apply to Qwen4: its drafts stop by their probability (granit's rule)");
    rest.push_back(argv[i]);
  }
  if ((o.prompt_cache_ro || o.prompt_cache_all) && o.prompt_cache.empty())
    return failure("--prompt-cache-ro and --prompt-cache-all need --prompt-cache FILE");
  if (o.draft && !o.prompt_cache.empty()) return failure("--prompt-cache does not work with --draft yet");
  ZERO_ASSIGN(type,kv.both());
  o.kv=type;
  if (o.engram.empty()) return failure("Qwen4 needs its engram table: --ple FILE (*-engram-Q8_0.gguf_file)");
  ZERO_ASSIGN(common,parse_qwen35_cli(int(rest.size()),rest.data()));
  if (common.backend=="vulkan") return failure("Qwen4 runs on Level Zero only");
  o.common=std::move(common);
  return o;
}
}
