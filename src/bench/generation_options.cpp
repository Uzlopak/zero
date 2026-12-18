#include "bench/generation.hpp"
#include "bench/bench.hpp"
#include "cli/expert_options.hpp"
#include "speculation/synthetic.hpp"

#include <algorithm>
#include <set>

namespace zero::generation {
namespace {
[[nodiscard]] Result<std::vector<std::string>> split(std::string_view input) {
  std::vector<std::string> list;
  for (;;) {
    const auto at=input.find(',');
    const auto value=input.substr(0,at);
    if (value.empty() || std::ranges::contains(list,value)) return failure("empty or duplicate sweep value");
    list.emplace_back(value);
    if (at==input.npos) return list;
    input.remove_prefix(at+1);
  }
}
[[nodiscard]] Result<std::vector<uint32_t>> sweep(std::string_view flag,std::string_view input,uint32_t low,uint32_t high) {
  ZERO_ASSIGN(values,split(input));
  std::vector<uint32_t> result;
  for (const auto& value:values) {
    ZERO_ASSIGN(n,parse_number<uint32_t>(value,flag));
    if (n<low || n>high || std::ranges::contains(result,n)) return failure("invalid sweep value for "+std::string(flag));
    result.push_back(n);
  }
  return result;
}
[[nodiscard]] Result<std::string> spec_type(std::string_view input) {
  ZERO_ASSIGN(values,split(input));
  bool ngram=false;
  std::string drafter;
  for (const auto& v:values) {
    if (v=="ngram-mod") ngram=true;
    else if (!drafter.empty()) return failure("only one model drafter may be selected");
    else if (v=="draft-dflash2") drafter="dflash2";
    else if (v=="draft-mtp") drafter="mtp";
    else return failure("unknown --spec-type: "+v);
  }
  if (!ngram) return drafter;
  return drafter.empty()?"ngram":"ngram+"+drafter;
}
}

Result<Options> parse_options(std::span<const std::string_view> args) {
  Options o;
  std::set<std::string_view> seen;
  std::vector<std::string_view> shared;
  std::optional<double> length;
  std::string_view rates;
  bool repetitions=false,mode_list=false;
  for (size_t i=0;i<args.size();++i) {
    auto flag=args[i];
    if (flag=="--help" || flag=="-h") {o.help=true;return o;}
    if (flag=="--draft") {
      if (!seen.insert("--modes").second) return failure("duplicate generation mode");
      o.modes={"mtp"};continue;
    }
    if (++i==args.size() || args[i].empty()) return failure("missing value for "+std::string(flag));
    const auto value=args[i];
    if (flag=="--prompt-file" || flag=="--request-file") {
      o.files.push_back({std::string(value),flag=="--request-file"});continue;
    }
    if (flag=="-m" || flag=="--model" || flag=="--ple" || flag=="-r" || flag=="--repetitions" ||
        flag=="-n" || flag=="--n-gen" || flag=="-o" || flag=="--output" || flag=="--seed" ||
        flag=="--temp" || flag=="--top-p" || flag=="--top-k" || flag=="--min-p" || is_advanced_flag(flag) ||
         is_kv_cache_type_flag(flag) || is_expert_cache_flag(flag) || is_penalty_flag(flag)) {
      shared.insert(shared.end(),{flag,value});
      if (flag=="-r" || flag=="--repetitions") repetitions=true;
      if (is_expert_cache_flag(flag)) o.expert_flags.insert(o.expert_flags.end(),{std::string(flag),std::string(value)});
      continue;
    }
    if (flag=="-d") flag="--n-depth";
    if (flag=="-md") flag="--model-draft";
    if (flag=="-c") flag="--ctx-size";
    if (flag=="-np") flag="--parallel";
    if (!seen.insert(flag=="--spec-type"?"--modes":flag).second) return failure("duplicate "+std::string(flag));
    if (flag=="--modes") {ZERO_ASSIGN(modes,split(value));o.modes=std::move(modes);mode_list=true;}
    else if (flag=="--spec-type") {ZERO_ASSIGN(mode,spec_type(value)); o.modes={std::move(mode)};}
    else if (flag=="--parallel") {ZERO_ASSIGN(p,sweep(flag,value,1,8));o.parallel=std::move(p);}
    else if (flag=="--n-depth") {ZERO_ASSIGN(d,sweep(flag,value,0,UINT32_MAX));o.depths=std::move(d);}
    else if (flag=="--spec-draft-n-max") {ZERO_ASSIGN(w,sweep(flag,value,1,7));o.widths=std::move(w);}
    else if (flag=="--model-draft") o.drafter=value;
    else if (flag=="--depth-file") o.depth_file=value;
    else if (flag=="--warmups") {ZERO_ASSIGN(n,parse_number<uint32_t>(value,flag));o.warmups=n;}
    else if (flag=="--spec-synth-len") {ZERO_ASSIGN(n,parse_number<double>(value,flag));length=n;}
    else if (flag=="--spec-synth-rates") rates=value;
    else if (flag=="--ctx-size") {ZERO_ASSIGN(c,parse_number<uint32_t>(value,flag));o.context=c;}
    else if (flag=="--spec-ngram-size-n") {
      ZERO_ASSIGN(n,parse_number<uint32_t>(value,flag));
      if (!n || n>64) return failure("ngram size must be 1..64");
      o.ngram=n;
    } else return failure("unknown --generate option: "+std::string(flag));
  }
  if (o.files.empty()) return failure("--generate needs --prompt-file TEXT or --request-file JSON");
  ZERO_ASSIGN(common,parse_inference_bench(shared));
  if (common.engram.empty()) return failure("--generate needs --ple FILE");
  if (common.max_expert_cache && std::ranges::max(o.parallel)>1) return failure("disk-backed experts need one sequence");
  if (common.temperature>2 || !common.generation || uint64_t(std::ranges::max(o.depths))+common.generation>=o.context)
    return failure("need temperature 0..2, positive output count and space for the prompt");
  o.model=common.model;o.ple=common.engram;o.json=common.json;
  o.kv=common.kv==KvCacheType::f32?"f32":"nvfp4";
  o.sampling={common.temperature,common.top_p,common.seed,common.generation,common.penalties};
  o.sampling.filters=std::move(common.filters);
  if (repetitions) o.repetitions=common.repetitions;
  if (!o.depth_file.empty() && !std::ranges::max(o.depths)) return failure("--depth-file needs a nonzero depth");
  if (o.modes.empty()) {
    if (!o.drafter.empty()) o.modes={"dflash2"};
    else if (seen.contains("--spec-ngram-size-n")) o.modes={"ngram"};
    else o.modes={"plain"};
  }
  if (!mode_list && seen.contains("--spec-ngram-size-n") && !o.modes.front().starts_with("ngram"))
    o.modes.front()="ngram+"+o.modes.front();
  bool has_ngram=false,has_dflash=false;
  for (const auto& mode:o.modes) {
    if (mode!="plain" && mode!="ngram" && mode!="mtp" && mode!="dflash2" && mode!="ngram+mtp" && mode!="ngram+dflash2")
      return failure("unknown generation mode: "+mode);
    has_ngram|=mode.starts_with("ngram");has_dflash|=mode.ends_with("dflash2");
    if (mode.ends_with("mtp") && !o.widths.empty() && std::ranges::max(o.widths)>3)
      return failure("MTP supports draft widths 1..3");
  }
  if (has_dflash==o.drafter.empty()) return failure("supply --model-draft DIR exactly when running DFlash2");
  if (!has_ngram && seen.contains("--spec-ngram-size-n")) return failure("ngram length needs an ngram mode");
  if (!o.widths.empty() && o.modes.size()==1 && o.modes.front()=="plain") return failure("draft widths need a drafter");
  if (length || !rates.empty()) {
    if (o.sampling.filters.enabled()) return failure("synthetic acceptance cannot run with sampler filters");
    for (const auto& config:configurations(o)) {
      if (o.synthetic.contains(config.width)) continue;
      ZERO_ASSIGN(probabilities,synthetic_probabilities(config.width,length,rates));
      o.synthetic.emplace(config.width,std::move(probabilities));
    }
  }
  return o;
}

std::vector<Config> configurations(const Options& o) {
  std::vector<Config> result;
  for (const auto& mode:o.modes) for (auto parallel:o.parallel) {
    if (mode=="plain") result.push_back({mode,parallel,0});
    else if (o.widths.empty()) result.push_back({mode,parallel,mode.ends_with("mtp")?3u:7u});
    else for (auto width:o.widths) result.push_back({mode,parallel,width});
  }
  return result;
}

serve::BackendOptions backend_options(const Options& o,const Config& config) {
  serve::BackendOptions backend;
  backend.gguf=o.model;backend.context=o.context;backend.parallel=config.parallel;
  if (const auto rates=o.synthetic.find(config.width);rates!=o.synthetic.end()) {
    backend.synthetic_rates=rates->second;
    backend.synthetic_seed=o.sampling.seed;
  }
  auto& args=backend.qwen4;
  args={"--ple",o.ple,"--cache-type-k",o.kv,"--cache-type-v",o.kv,"--cache-ram","0","--ctx-checkpoints","0"};
  args.insert(args.end(),o.expert_flags.begin(),o.expert_flags.end());
  if (config.mode.ends_with("mtp")) args.push_back("--draft");
  if (config.mode.ends_with("dflash2")) args.insert(args.end(),{"--model-draft",o.drafter});
  if (config.mode.starts_with("ngram")) args.insert(args.end(),{"--spec-ngram-size-n",std::to_string(o.ngram)});
  if (config.width) args.insert(args.end(),{"--spec-draft-n-max",std::to_string(config.width)});
  return backend;
}
}
