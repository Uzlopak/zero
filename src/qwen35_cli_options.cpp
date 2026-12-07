#include "qwen35_cli_options.hpp"
#include "draft_length.hpp"

#include <optional>

namespace zero {
Result<Qwen35CliOptions> parse_qwen35_cli(int argc, const char* const* argv) {
  Qwen35CliOptions o;
  bool draft=false, prompt=false;
  std::optional<uint32_t> length, minimum, context;
  std::optional<float> probability;
  std::optional<double> temperature;
  for (int i=1;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--conversation") { o.chat=true; continue; }
    if (flag=="--draft") { draft=true; continue; }
    if (flag=="--exact") { o.gpu.int8=false; continue; }
    if (i+1==argc) return failure("missing value or unknown option: "+std::string(flag));
    const std::string_view value=argv[++i];
    if (flag=="--model") o.gguf=value;
    else if (flag=="--prompt") { o.prompt=value; prompt=true; }
    else if (flag=="--predict") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,"--predict")); o.max_tokens=n; }
    else if (flag=="--ctx-size") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,"--ctx-size")); context=n; }
    else if (flag=="--temp") { ZERO_ASSIGN(n,parse_number<double>(value,"--temp")); temperature=n; }
    else if (flag=="--top-p") { ZERO_ASSIGN(n,parse_number<double>(value,"--top-p")); o.top_p=n; }
    else if (flag=="--backend") {
      if (value!="auto" && value!="level-zero" && value!="vulkan") return failure("--backend is auto, level-zero or vulkan");
      o.backend=value;
    }
    else if (flag=="--seed") { ZERO_ASSIGN(n,parse_number<uint64_t>(value,"--seed")); o.seed=n; }
    else if (flag=="--spec-draft-n-max") { ZERO_ASSIGN(n,parse_draft_length(value)); length=n; }
    else if (flag=="--spec-draft-n-min") { ZERO_ASSIGN(n,parse_draft_minimum(value)); minimum=n; }
    else if (flag=="--spec-draft-p-min") { ZERO_ASSIGN(n,parse_draft_probability(value)); probability=n; }
    else return failure("unknown option: "+std::string(flag));
  }
  if (!prompt) o.chat=true;  // as llama-cli: without a prompt, chat
  if (o.gguf.empty() || (prompt && o.chat))
    return failure("usage: zero -m FILE [-p TEXT | -cnv [-c N]] [-n N] [--temp T]\n"
                   "       [--top-p P] [-s N] [--backend auto|level-zero|vulkan] [--exact] [--draft [--spec-draft-n-max N]\n"
                   "       [--spec-draft-n-min N] [--spec-draft-p-min P]]");
  if (context && !o.chat) return failure("--ctx-size applies to --conversation");
  if (!o.max_tokens) return failure("--predict must be positive");
  
  if ((length || minimum || probability) && !draft) return failure("--spec-draft options need --draft");
  if (draft) o.gpu.draft=length.value_or(kDefaultDraftLength);
  o.gpu.draft_min=minimum.value_or(0); o.gpu.draft_p_min=probability.value_or(0.f);
  if (o.gpu.draft_min>o.gpu.draft) return failure("--spec-draft-n-min exceeds --spec-draft-n-max");
  o.context=context.value_or(o.context);
  o.temperature=temperature.value_or(o.chat?0.7:0.0);
  return o;
}
}
