#include "qwen35_graph_options.hpp"
#include <string_view>

namespace zero {
Result<Qwen35GraphOptions> parse_qwen35_graph_options(int argc, const char* const* argv) {
  Qwen35GraphOptions o;
  for (int i=1;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--exact") { o.exact=true; continue; }
    if (flag=="--mermaid-cache-counters") { o.cache_counters=true; continue; }
    if (i+1>=argc) return failure("missing value or unknown option: "+std::string(flag));
    const std::string value=argv[++i];
    if (flag=="--gguf") o.model=value;
    else if (flag=="--dump-mermaid") o.output=value;
    else if (flag=="--mermaid-profile") o.mode=value;
    else if (flag=="--prompt") o.prompt=value;
    else if (flag=="--prompt-file") o.prompt_file=value;
    else if (flag=="--mermaid-samples") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,"samples")); o.samples=n; }
    else if (flag=="--mermaid-warmup") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,"warmup")); o.warmup=n; }
    else return failure("unknown option: "+std::string(flag));
  }
  if (o.model.empty() || o.output.empty()) return failure("--gguf and --dump-mermaid are required");
  if (!o.mode.empty() && o.mode!="startup" && o.mode!="decode" && o.mode!="prefill" && o.mode!="draft")
    return failure("--mermaid-profile is startup, decode, prefill or draft");
  if (o.samples<2 || o.samples>100 || o.warmup>100) return failure("samples must be 2..100, warmup at most 100");
  if (o.cache_counters && o.mode!="decode" && o.mode!="prefill" && o.mode!="draft")
    return failure("cache counters require decode, prefill or draft");
  return o;
}
}
