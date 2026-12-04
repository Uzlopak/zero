#include "model_graph_options.hpp"
#include "model_prefill.hpp"
#include <cmath>
#include <set>

namespace zero {
Result<ModelGraphOptions> parse_model_graph_options(int argc, char** argv) {
  ModelGraphOptions o;
  std::set<std::string_view> seen;
  for (int i = 1; i < argc; ++i) {
    const std::string_view flag = argv[i];
    if (!seen.insert(flag).second) return failure("duplicate "+std::string(flag));
    if (flag == "--expert-prefill") { o.expert_prefill = true; continue; }
    if (flag == "--mermaid-cache-counters") { o.cache_counters = true; continue; }
    if (i+1 == argc || std::string_view(argv[i+1]).starts_with("--")) return failure("missing value for "+std::string(flag));
    const std::string_view value = argv[++i];
    if (value.empty()) return failure("empty value for "+std::string(flag));
    if (flag == "--gguf") o.model = value;
    else if (flag == "--dump-mermaid") o.destination = value;
    else if (flag == "--mermaid-profile") o.mode = value;
    else if (flag == "--prompt") o.prompt = value;
    else if (flag == "--prompt-file") o.prompt_file = value;
    else if (flag == "--prefill-batch") {
      ZERO_ASSIGN(n,parse_number<uint32_t>(value,flag));
      if (!packed_prefill_width(n)) return failure("prefill batch must be a multiple of 64 from 64 through 1024");
      o.prefill_batch=n;
    }
    else if (flag == "--mermaid-samples" || flag == "--mermaid-warmup" || flag == "--mermaid-hot-blocks" ||
             flag == "--mermaid-fusion-grf-limit") {
      ZERO_ASSIGN(n,parse_number<uint32_t>(value,flag));
      if (flag == "--mermaid-samples") { if (n < 2 || n > 100) return failure("samples must be 2..100"); o.samples = n; }
      else if (flag == "--mermaid-warmup") { if (!n || n > 100) return failure("warmup must be 1..100"); o.warmup = n; }
      else if (flag == "--mermaid-hot-blocks") { if (n > 10) return failure("hot blocks must be 0..10"); o.analytics.hot_blocks = n; }
      else { if (!n || n > 64) return failure("fusion GRF limit must be 1..64"); o.analytics.fusion_register_limit = n;
        o.analytics.threshold_provenance = "user-configured display/fusion policy; register budget from task.md"; }
    } else if (flag == "--mermaid-hot-pct" || flag == "--mermaid-warm-pct" ||
               flag == "--mermaid-block-hot-pct" || flag == "--mermaid-block-warm-pct") {
      ZERO_ASSIGN(n,parse_number<double>(value,flag));
      if (!std::isfinite(n) || n < 0) return failure("heat thresholds must be finite and nonnegative");
      if (flag == "--mermaid-hot-pct") o.analytics.hot_pct=n;
      else if (flag == "--mermaid-warm-pct") o.analytics.warm_pct=n;
      else if (flag == "--mermaid-block-hot-pct") o.analytics.block_hot_pct=n;
      else o.analytics.block_warm_pct=n;
      o.analytics.threshold_provenance = "user-configured display/fusion policy; register budget from task.md";
    } else return failure("unknown graph option: "+std::string(flag));
  }
  if (o.model.empty() || o.destination.empty()) return failure("--dump-mermaid requires --gguf FILE and an output path");
  if (!o.mode.empty() && o.mode != "decode" && o.mode != "prefill" && o.mode != "startup")
    return failure("--mermaid-profile must be decode, prefill or startup");
  if (!o.prompt.empty() && !o.prompt_file.empty()) return failure("choose --prompt or --prompt-file");
  if (o.mode.empty() && (o.expert_prefill || !o.prompt.empty() || !o.prompt_file.empty() || seen.contains("--mermaid-samples") || seen.contains("--mermaid-warmup")))
    return failure("capture options require --mermaid-profile decode|prefill");
  if (o.expert_prefill && o.mode != "decode" && o.mode != "prefill" && o.mode != "startup")
    return failure("--expert-prefill requires decode, prefill or startup profiling");
  if (o.cache_counters && o.mode!="decode" && o.mode!="prefill")
    return failure("--mermaid-cache-counters requires decode or prefill profiling");
  if (o.mode == "startup" && (!o.prompt.empty() || !o.prompt_file.empty() ||
      seen.contains("--mermaid-samples") || seen.contains("--mermaid-warmup")))
    return failure("startup captures one initialization without prompt, samples or warmup");
  if (!o.mode.empty() && o.mode != "startup" && o.prompt.empty() && o.prompt_file.empty())
    return failure("profiling requires --prompt TEXT or --prompt-file FILE");
  if (o.mode=="prefill") o.expert_prefill=true;
  if (seen.contains("--prefill-batch") && o.mode!="decode" && o.mode!="prefill" && o.mode!="startup")
    return failure("--prefill-batch requires decode, prefill or startup profiling");
  if (seen.contains("--prefill-batch")) o.expert_prefill=true;
  ZERO_CHECK(resolve_heat_policy(o.analytics,o.mode));
  return o;
}
}
