#include "bench/bench.hpp"
#include "cli/expert_options.hpp"
#include <algorithm>
#include <set>
#include <cmath>

namespace zero {
std::string InferenceBenchCase::name() const {
  if (!prompt) return "tg"+std::to_string(generation);
  if (!generation) return "pp"+std::to_string(prompt);
  return "pg"+std::to_string(prompt)+","+std::to_string(generation);
}
Result<std::vector<InferenceBenchCase>> inference_bench_cases(const InferenceBenchOptions& o) {
  if (!o.batch || !o.repetitions) return failure("batch size and repetitions must be positive");
  if(!std::isfinite(o.temperature) || o.temperature<0 || !std::isfinite(o.top_p) || !(o.top_p>0 && o.top_p<=1))
    return failure("benchmark temperature must be finite and nonnegative; top-p must be in (0,1]");
  if (!(o.filters.min_p>=0 && o.filters.min_p<=1)) return failure("min_p must be in [0,1]");
  ZERO_CHECK(o.filters.advanced.validate());
  const auto& p=o.penalties;
  ZERO_CHECK(PenaltyParams::create(p.repeat_penalty,p.repeat_last_n,p.presence_penalty,p.frequency_penalty));
  // The union of what the architectures accept; each runner checks its own range.
  if (o.ubatch!=1 && (!o.ubatch || o.ubatch%16 || o.ubatch>1024))
    return failure("--ubatch-size must be 1 or a multiple of 16 up to 1024",ErrorCode::unsupported);
  std::vector<InferenceBenchCase> cases;
  if (o.prompt) cases.push_back({o.prompt,0});
  if (o.generation) cases.push_back({0,o.generation});
  if (o.combined) {
    if (!o.combined->prompt || !o.combined->generation) return failure("-pg requires positive P,G");
    cases.push_back(*o.combined);
  }
  if (cases.empty()) return failure("no benchmark tests enabled");
  return cases;
}
Result<uint32_t> inference_bench_capacity(const InferenceBenchOptions& o,uint32_t maximum) {
  ZERO_ASSIGN(cases,inference_bench_cases(o));
  uint64_t capacity=0;
  for (const auto& test:cases) capacity=std::max(capacity,uint64_t(o.depth)+test.tokens());
  if (capacity>maximum) return failure("benchmark needs "+std::to_string(capacity)+
      " context positions; model supports "+std::to_string(maximum),ErrorCode::unsupported);
  return uint32_t(capacity);
}
Result<InferenceBenchOptions> parse_inference_bench(std::span<const std::string_view> args) {
  InferenceBenchOptions o;
  std::set<std::string> seen;
  bool explicit_prompt=false,explicit_gen=false;
  KvCacheTypes kv;
  PenaltyFlags penalties;
  for (size_t i=0;i<args.size();++i) {
    const auto flag=args[i];
    if (flag=="--help" || flag=="-h") { o.help=true; continue; }
    if (is_advanced_flag(flag)) {
      if (++i==args.size()) return failure("missing value: "+std::string(flag));
      const auto name=flag=="--typical"?"--typical-p":std::string(flag);
      if (flag!="--dry-sequence-breaker" && !seen.insert(name).second) return failure("duplicate "+name);
      ZERO_CHECK(set_advanced_flag(o.filters.advanced,flag,args[i]));
      continue;
    }
    if (is_penalty_flag(flag)) {
      if (++i==args.size()) return failure("missing value: "+std::string(flag));
      ZERO_CHECK(penalties.set(o.penalties,flag,args[i]));
      continue;
    }
    if (flag=="--expert-activity") {
      if(!seen.insert("expert-activity").second) return failure("duplicate --expert-activity");
      o.expert_activity=true; continue;
    }
    if (flag=="--draft") {
      if(!seen.insert("draft").second) return failure("duplicate --draft");
      o.draft=true; continue;
    }
    std::string key;
    if (flag=="-m" || flag=="--model") key="model";
    else if (flag=="-p" || flag=="--n-prompt") key="prompt";
    else if (flag=="-n" || flag=="--n-gen") key="generation";
    else if (flag=="-pg") key="combined";
    else if (flag=="-d" || flag=="--n-depth") key="depth";
    else if (flag=="-b" || flag=="--batch-size") key="batch";
    else if (flag=="-ub" || flag=="--ubatch-size") key="ubatch";
    else if (flag=="-r" || flag=="--repetitions") key="repetitions";
    else if (flag=="--ple") key="ple";
    else if (is_expert_cache_flag(flag)) key=expert_cache_flag(flag);
    else if (is_kv_cache_type_flag(flag)) key=flag.ends_with('k')?"ctk":"ctv";
    else if (flag=="--seed") key="seed";
    else if (flag=="--temp") key="temperature";
    else if (flag=="--top-p") key="top_p";
    else if (flag=="--top-k" || flag=="--min-p") key=flag;
    else if (flag=="-o" || flag=="--output") key="output";
    else return failure("unknown benchmark option: "+std::string(flag));
    if (!seen.insert(key).second || ++i==args.size())
      return failure("duplicate option or missing value: "+std::string(flag));
    const auto value=args[i];
    if (key=="--top-k") { ZERO_ASSIGN(k,parse_number<uint32_t>(value,flag)); o.filters.top_k=k; continue; }
    if (key=="--min-p") { ZERO_ASSIGN(p,parse_number<double>(value,flag)); o.filters.min_p=p; continue; }
    if (key=="model") { o.model=value; continue; }
    if (key=="ple") { o.engram=value; continue; }
    if (is_expert_cache_flag(flag)) { ZERO_CHECK(set_expert_cache_option(o,flag,value)); continue; }
    if (key=="ctk" || key=="ctv") { ZERO_CHECK(kv.set(flag,value)); continue; }
    if (key=="output") {
      if (value!="markdown" && value!="json") return failure("--output must be markdown or json");
      o.json=value=="json"; continue;
    }
    if (key=="seed") { ZERO_ASSIGN(seed,parse_number<uint64_t>(value,flag)); o.seed=seed; continue; }
    if(key=="temperature" || key=="top_p") {
      ZERO_ASSIGN(n,parse_number<double>(value,flag));
      if(key=="temperature")o.temperature=n;else o.top_p=n;
      continue;
    }
    if (key=="combined") {
      const auto comma=value.find(',');
      if (comma==value.npos) return failure("-pg expects P,G");
      ZERO_ASSIGN(p,parse_number<uint32_t>(value.substr(0,comma),"-pg prompt"));
      ZERO_ASSIGN(g,parse_number<uint32_t>(value.substr(comma+1),"-pg generation"));
      o.combined=InferenceBenchCase{p,g}; continue;
    }
    ZERO_ASSIGN(n,parse_number<uint32_t>(value,flag));
    if (key=="prompt") { o.prompt=n; explicit_prompt=true; }
    else if (key=="generation") { o.generation=n; explicit_gen=true; }
    else if (key=="depth") o.depth=n;
    else if (key=="batch") o.batch=n;
    else if (key=="ubatch") { o.ubatch=n; o.ubatch_set=true; }
    else if (key=="repetitions") o.repetitions=n;
  }
  if (o.help) return o;
  if (!o.expert_cache_unpacked_path.empty() && !o.max_expert_cache)
    return failure("--expert-cache-unpacked-path requires a positive --expert-cache-max-slots");
  ZERO_ASSIGN(type,kv.both());
  o.kv=type;
  if (o.model.empty()) return failure("zero bench requires -m FILE (or --model FILE)");
  if (o.combined) {
    if (!explicit_prompt) o.prompt=0;
    if (!explicit_gen) o.generation=0;
  }
  o.filters.advanced.seed=o.seed;
  ZERO_CHECK(inference_bench_cases(o));
  return o;
}
}
