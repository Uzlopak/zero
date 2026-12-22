#include "cli/options.hpp"
#include "cli/expert_options.hpp"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <format>
#include <optional>
#include <vector>

namespace zero {
namespace {
// The chat flags left once the Qwen4 ones are taken out.
Status parse_chat(CliOptions& o, const std::vector<const char*>& rest) {
  bool prompt=false;
  std::optional<uint32_t> context;
  std::optional<double> temperature;
  PenaltyFlags penalties;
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
    else if (is_advanced_flag(flag)) { ZERO_CHECK(set_advanced_flag(o.filters.advanced,flag,value)); }
    else if (flag=="--top-k") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,flag)); o.filters.top_k=n; }
    else if (flag=="--min-p") {
      ZERO_ASSIGN(n,parse_number<double>(value,flag));
      if (!(n>=0 && n<=1)) return failure("--min-p must be between 0 and 1");
      o.filters.min_p=n;
    }
    else if (flag=="--top-p") { ZERO_ASSIGN(n,parse_number<double>(value,"--top-p")); o.top_p=n; }
    else if (flag=="--seed") { ZERO_ASSIGN(n,parse_number<uint64_t>(value,"--seed")); o.seed=n; }
    else if (is_penalty_flag(flag)) { ZERO_CHECK(penalties.set(o.penalties,flag,value)); }
    else return failure("unknown option: "+std::string(flag));
  }
  if (!prompt) o.chat=true;  // as llama-cli: without a prompt, chat
  if (o.gguf.empty() || (prompt && o.chat))
    return failure("usage: zero -m FILE [-p TEXT | -cnv [-c N]] [-n N] [--temp T] [--top-p P] [-s N]");
  if (context && !o.chat) return failure("--ctx-size applies to --conversation");
  if (context && !*context) return failure("--ctx-size must be positive");
  if (!o.max_tokens) return failure("--predict must be positive");
  if (temperature && !(std::isfinite(*temperature) && *temperature>=0)) return failure(std::format("--temp must be 0 (greedy) or more: {}",*temperature));
  if (!(o.top_p>0 && o.top_p<=1)) return failure(std::format("--top-p must be in (0, 1]: {}",o.top_p));
  o.context=context.value_or(o.context);
  o.temperature=temperature.value_or(o.chat?0.7:0.0);
  return {};
}
}

namespace {
Status add_trace(TracePhases& trace, std::string_view list) {
  for (size_t at=0;;) {
    const size_t comma=std::min(list.find(',',at),list.size());
    const std::string_view phase=list.substr(at,comma-at);
    if (phase=="startup") trace.startup=true;
    else if (phase=="vision") trace.vision=true;
    else if (phase=="prefill") trace.prefill=true;
    else if (phase=="decode") trace.decode=true;
    else return failure("--trace: unknown phase '"+std::string(phase)+"' (startup, vision, prefill, decode)");
    if (comma==list.size()) return {};
    at=comma+1;
  }
}
}

Result<CliOptions> parse_cli(int argc, const char* const* argv) {
  CliOptions o;
  std::vector<const char*> rest;
  KvCacheTypes kv;
  bool given=false;  // --spec-draft-n-max was passed
  std::string_view spec_types;  // --spec-type LIST
  bool disk_size=false,start_size=false,disk_age=false,start_age=false,disk_min=false;
  bool lookup_off=false;  // --spec-ngram-size-n 0 was passed
  for (int i=0;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--mmproj" || flag=="--image") {
      if (++i==argc || !*argv[i]) return failure(std::string(flag)+" needs a file");
      if (flag=="--image") o.images.emplace_back(argv[i]);
      else if (!o.mmproj.empty()) return failure("duplicate --mmproj");
      else o.mmproj=argv[i];
      continue;
    }
    if (flag=="--ple") {
      if (i+1==argc) return failure("--ple needs a file");
      o.engram=argv[++i];
      continue;
    }
    if (is_expert_cache_flag(flag)) {
      if (i+1==argc) return failure(std::string(flag)+" needs a value");
      ZERO_CHECK(set_expert_cache_option(o,flag,argv[++i]));
      if (expert_cache_flag(flag)=="--expert-cache-max-slots") o.expert_slots_explicit=true;
      if (flag=="--expert-cache-memory-reserve-mib") o.explicit_reserve_mib=o.expert_cache_memory_reserve_mib;
      continue;
    }
    if (flag=="--fit" || flag=="--fit-dry-run" || flag=="--fit-target") {
      o.fit=true;
      if (flag=="--fit-dry-run") o.fit_dry_run=true;
      if (flag=="--fit-target") {
        if (i+1==argc) return failure("--fit-target needs a reserve in MiB");
        ZERO_ASSIGN(target,parse_number<uint32_t>(argv[++i],flag));
        o.fit_target_mib=target;
      }
      continue;
    }
    if (is_kv_cache_type_flag(flag)) {
      if (i+1==argc) return failure(std::string(flag)+" needs a type: f32 or nvfp4");
      ZERO_CHECK(kv.set(flag,argv[++i]));
      continue;
    }
    if (flag=="--grammar-depth") {
      if (i+1==argc) return failure("--grammar-depth needs a number");
      ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],flag));
      if (!n || n>64) return failure("--grammar-depth must be from 1 to 64");
      o.grammar_depth=n;
      continue;
    }
    if (flag=="--cache-disk" || flag=="--json-schema-file" || flag=="--grammar-file") {
      if (i+1==argc || !*argv[i+1]) return failure(std::string(flag)+" needs a path");
      if (flag=="--cache-disk") o.cache_disk=argv[++i];
      else if (flag=="--grammar-file") o.grammar_file=argv[++i];
      else o.json_schema_file=argv[++i];
      continue;
    }
    if (flag=="--cache-disk-max-size") {
      if (i+1==argc) return failure("--cache-disk-max-size needs a size in MiB");
      ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],flag));
      if (!n) return failure("--cache-disk-max-size must be positive");
      o.cache_disk_mib=n;
      disk_size=true;
      continue;
    }
    if (flag=="--cache-disk-max-age" || flag=="--start-cache-max-age") {
      if (i+1==argc) return failure(std::string(flag)+" needs a number of days");
      ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],flag));
      const bool start=flag=="--start-cache-max-age";
      (start?o.start_cache_days:o.cache_disk_days)=n;
      (start?start_age:disk_age)=true;
      continue;
    }
    if (flag=="--cache-disk-min-tokens") {
      if (i+1==argc) return failure("--cache-disk-min-tokens needs a number of tokens");
      ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],flag));
      o.cache_disk_min_tokens=n;
      disk_min=true;
      continue;
    }
    if (flag=="--start-cache-dir") {
      if (i+1==argc || !*argv[i+1]) return failure("--start-cache-dir needs a directory");
      o.start_cache_dir=argv[++i];
      continue;
    }
    if (flag=="--start-cache-max-size") {
      if (i+1==argc) return failure("--start-cache-max-size needs a size in MiB");
      ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],flag));
      if (!n) return failure("--start-cache-max-size must be positive");
      o.start_cache_mib=n;
      start_size=true;
      continue;
    }
    if (flag=="--prompt-cache") {
      if (i+1==argc) return failure("--prompt-cache needs a file");
      o.prompt_cache=argv[++i];
      continue;
    }
    if (flag=="--cache-ram" || flag=="--ctx-checkpoints") {
      if (i+1==argc) return failure(std::string(flag)+" needs a number");
      ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],flag));
      if (flag=="--cache-ram") o.cache_ram_mib=n;
      else o.checkpoints=n;
      continue;
    }
    if (flag=="--trace") {
      if (i+1==argc) return failure("--trace needs a list: startup, vision, prefill, decode");
      ZERO_CHECK(add_trace(o.trace,argv[++i]));
      continue;
    }
    if (flag=="--trace-graph") {
      if (i+1==argc || !*argv[i+1]) return failure("--trace-graph needs a directory");
      o.trace.graph_dir=argv[++i];
      continue;
    }
    if (flag=="--prompt-cache-ro") { o.prompt_cache_ro=true; continue; }
    if (flag=="--start-prompt-cache") { o.start_prompt_cache=true; continue; }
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
      if (i+1==argc || !*argv[i+1]) return failure("--spec-type needs a list: ngram-mod, draft-dflash2, draft-mtp");
      spec_types=argv[++i];
      continue;
    }
    if (flag=="--spec-ngram-size-n") {
      const std::string_view n=i+1<argc?argv[++i]:"";
      const auto [end,error]=std::from_chars(n.data(),n.data()+n.size(),o.ngram);
      if (n.empty() || error!=std::errc() || end!=n.data()+n.size() || o.ngram>64) return failure("--spec-ngram-size-n needs 0 to 64");
      lookup_off=!o.ngram;
      continue;
    }
    if (flag=="--exact" || flag.starts_with("--spec-draft"))
      return failure(std::string(flag)+" does not apply to Qwen4: its drafts stop by their probability (granit's rule)");
    rest.push_back(argv[i]);
    // Keep chat option values paired, even when they look like a model flag.
    if (i && flag!="--conversation" && i+1<argc) rest.push_back(argv[++i]);
  }
  // llama.cpp's stacking: the draftless lookup goes first, one model drafter takes the steps it leaves.
  bool dflash2_type=false;
  for (size_t at=0;at<spec_types.size();) {
    const size_t comma=std::min(spec_types.find(',',at),spec_types.size());
    const std::string_view type=spec_types.substr(at,comma-at);
    at=comma+1;
    if (type=="ngram-mod") {
      if (lookup_off) return failure("--spec-type ngram-mod conflicts with --spec-ngram-size-n 0");
      if (!o.ngram) o.ngram=6;
    }
    else if (type=="draft-mtp") o.draft=true;
    else if (type=="draft-dflash2") dflash2_type=true;
    else return failure("--spec-type: unknown type '"+std::string(type)+"' (ngram-mod, draft-dflash2, draft-mtp)");
  }
  if (o.grammar_depth && o.grammar_file.empty()) return failure("--grammar-depth needs --grammar-file FILE");
  if (!o.json_schema_file.empty() && !o.grammar_file.empty()) return failure("--grammar-file and --json-schema-file are exclusive");
  if (disk_size && o.cache_disk.empty()) return failure("--cache-disk-max-size requires --cache-disk DIR");
  if (disk_min && o.cache_disk.empty()) return failure("--cache-disk-min-tokens requires --cache-disk DIR");
  if (disk_age && o.cache_disk.empty()) return failure("--cache-disk-max-age requires --cache-disk DIR");
  if (start_age && o.start_cache_dir.empty()) return failure("--start-cache-max-age requires --start-cache-dir DIR");
  if (!o.start_cache_dir.empty() && !o.start_prompt_cache) return failure("--start-cache-dir requires --start-prompt-cache");
  if (start_size && o.start_cache_dir.empty()) return failure("--start-cache-max-size requires --start-cache-dir DIR");
  if (!o.start_cache_dir.empty() && o.start_cache_dir==o.cache_disk) return failure("--start-cache-dir and --cache-disk need different directories");
  if (dflash2_type && o.drafter.empty()) return failure("--spec-type draft-dflash2 needs --model-draft DIR");
  if ((o.prompt_cache_ro || o.prompt_cache_all) && o.prompt_cache.empty())
    return failure("--prompt-cache-ro and --prompt-cache-all need --prompt-cache FILE");
  if (given && !o.draft && o.drafter.empty() && !o.ngram)
    return failure("--spec-draft-n-max needs a drafter: --draft, --model-draft or --spec-ngram-size-n");
  // A DFlash 2 drafter proposes up to seven; the verify width follows its confidences (dflash2_width.hpp), so the default is the maximum.
  if ((!o.drafter.empty() || (o.ngram && !o.draft)) && !given) o.drafts=7;
  if (o.drafter.empty() && o.draft && o.drafts>3) return failure("--spec-draft-n-max needs 1 to 3 for the MTP block (up to 7 with --model-draft)");
  if (o.draft && !o.drafter.empty()) return failure("--draft (the MTP block) and --model-draft are exclusive");
  ZERO_ASSIGN(type,kv.both());
  o.kv=type;
  if (!o.trace.graph_dir.empty() && !o.trace.startup && !o.trace.vision && !o.trace.prefill && !o.trace.decode)
    return failure("--trace-graph needs --trace LIST");
  if (!o.expert_cache_unpacked_path.empty() && !o.max_expert_cache && (!o.fit || o.expert_slots_explicit))
    return failure("--expert-cache-unpacked-path requires a positive --expert-cache-max-slots");
  ZERO_CHECK(parse_chat(o,rest));
  if (!o.images.empty() && o.mmproj.empty()) return failure("--image requires --mmproj FILE");
  if (o.trace.vision && o.images.empty()) return failure("--trace vision requires --mmproj FILE and --image FILE");
  if (!o.images.empty() && (!o.prompt_cache.empty() || !o.cache_disk.empty())) return failure("image prompts cannot use persistent prompt caches");
  if (!o.mmproj.empty() && (!o.drafter.empty() || o.ngram))
    return failure("--mmproj supports only the built-in MTP drafter (--draft)");
  ZERO_CHECK(o.filters.advanced.validate());
  o.filters.advanced.seed=o.seed;
  if (o.engram.empty()) return failure("Qwen4 needs its engram table: --ple FILE (Q8_0 or BF16)");
  return o;
}
}
