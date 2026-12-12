#include "cli/options.hpp"

#include <algorithm>
#include <charconv>
#include <optional>
#include <vector>

namespace zero {
namespace {
// The chat flags left once the Qwen4 ones are taken out.
Status parse_chat(CliOptions& o, const std::vector<const char*>& rest) {
  bool prompt=false;
  std::optional<uint32_t> context;
  std::optional<double> temperature;
  for (size_t i=1;i<rest.size();++i) {  // rest[0] is the program name
    const std::string_view flag=rest[i];
    if (flag=="--conversation") { o.chat=true; continue; }
    if (i+1==rest.size()) return failure("missing value or unknown option: "+std::string(flag));
    const std::string_view value=rest[++i];
    if (flag=="--model") o.gguf=value;
    else if (flag=="--prompt") { o.prompt=value; prompt=true; }
    else if (flag=="--predict") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,"--predict")); o.max_tokens=n; }
    else if (flag=="--ctx-size") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,"--ctx-size")); context=n; }
    else if (flag=="--temp") { ZERO_ASSIGN(n,parse_number<double>(value,"--temp")); temperature=n; }
    else if (flag=="--top-p") { ZERO_ASSIGN(n,parse_number<double>(value,"--top-p")); o.top_p=n; }
    else if (flag=="--seed") { ZERO_ASSIGN(n,parse_number<uint64_t>(value,"--seed")); o.seed=n; }
    else return failure("unknown option: "+std::string(flag));
  }
  if (!prompt) o.chat=true;  // as llama-cli: without a prompt, chat
  if (o.gguf.empty() || (prompt && o.chat))
    return failure("usage: zero -m FILE [-p TEXT | -cnv [-c N]] [-n N] [--temp T] [--top-p P] [-s N]");
  if (context && !o.chat) return failure("--ctx-size applies to --conversation");
  if (!o.max_tokens) return failure("--predict must be positive");
  o.context=context.value_or(o.context);
  o.temperature=temperature.value_or(o.chat?0.7:0.0);
  return {};
}
}

Result<CliOptions> parse_cli(int argc, const char* const* argv) {
  CliOptions o;
  std::vector<const char*> rest;
  KvCacheTypes kv;
  bool given=false;  // --spec-draft-n-max was passed
  std::string_view spec_types;  // --spec-type LIST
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
    if (flag=="--model-draft") {
      if (i+1==argc) return failure("--model-draft needs a DFlash 2 checkpoint directory");
      o.drafter=argv[++i];
      continue;
    }
    if (flag=="--spec-draft-n-max") {
      // The verify trunk takes the selected token and up to seven drafts; the MTP block chains three (checked below).
      const std::string_view n=i+1<argc?argv[++i]:"";
      given=true;
      const auto [end,error]=std::from_chars(n.data(),n.data()+n.size(),o.drafts);
      if (n.empty() || error!=std::errc() || end!=n.data()+n.size() || o.drafts<1 || o.drafts>7)
        return failure("--spec-draft-n-max needs 1 to 7 for Qwen4");
      continue;
    }
    if (flag=="--spec-type") {
      if (i+1==argc) return failure("--spec-type needs a list: ngram-mod, draft-dflash2, draft-mtp");
      spec_types=argv[++i];
      continue;
    }
    if (flag=="--spec-ngram-size-n") {
      const std::string_view n=i+1<argc?argv[++i]:"";
      const auto [end,error]=std::from_chars(n.data(),n.data()+n.size(),o.ngram);
      if (n.empty() || error!=std::errc() || end!=n.data()+n.size() || o.ngram>64) return failure("--spec-ngram-size-n needs 0 to 64");
      continue;
    }
    if (flag=="--exact" || flag.starts_with("--spec-draft"))
      return failure(std::string(flag)+" does not apply to Qwen4: its drafts stop by their probability (granit's rule)");
    rest.push_back(argv[i]);
  }
  // llama.cpp's stacking: the draftless lookup goes first, one model drafter takes the steps it leaves.
  bool dflash2_type=false;
  for (size_t at=0;at<spec_types.size();) {
    const size_t comma=std::min(spec_types.find(',',at),spec_types.size());
    const std::string_view type=spec_types.substr(at,comma-at);
    at=comma+1;
    if (type=="ngram-mod") { if (!o.ngram) o.ngram=6; }
    else if (type=="draft-mtp") o.draft=true;
    else if (type=="draft-dflash2") dflash2_type=true;
    else return failure("--spec-type: unknown type '"+std::string(type)+"' (ngram-mod, draft-dflash2, draft-mtp)");
  }
  if (dflash2_type && o.drafter.empty()) return failure("--spec-type draft-dflash2 needs --model-draft DIR");
  if ((o.prompt_cache_ro || o.prompt_cache_all) && o.prompt_cache.empty())
    return failure("--prompt-cache-ro and --prompt-cache-all need --prompt-cache FILE");
  // A DFlash 2 drafter proposes up to seven; the verify width follows its confidences (dflash2_width.hpp), so the default is the maximum.
  if ((!o.drafter.empty() || (o.ngram && !o.draft)) && !given) o.drafts=7;
  if (o.drafter.empty() && o.draft && o.drafts>3) return failure("--spec-draft-n-max needs 1 to 3 for the MTP block (up to 7 with --model-draft)");
  if (o.draft && !o.drafter.empty()) return failure("--draft (the MTP block) and --model-draft are exclusive");
  if (o.draft && !o.prompt_cache.empty()) return failure("--prompt-cache does not work with --draft yet");
  ZERO_ASSIGN(type,kv.both());
  o.kv=type;
  if (o.engram.empty()) return failure("Qwen4 needs its engram table: --ple FILE (*-engram-Q8_0.gguf_file)");
  ZERO_CHECK(parse_chat(o,rest));
  return o;
}
}
