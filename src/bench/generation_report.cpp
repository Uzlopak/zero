#include "bench/generation.hpp"
#include "bench/bench.hpp"
#include "serve/json.hpp"
#include "source_identity.hpp"

#include <format>
#include <ostream>

namespace zero::generation {
namespace {
using serve::json_quote;
std::string array(const auto& values) {
  std::string result="[";
  for (auto v:values) {
    if (result.size()>1) result+=',';
    result+=std::to_string(v);
  }
  return result+"]";
}
std::string ratio(double n,double d) {return d>0?std::format("{:.6f}",n/d):"null";}
struct Totals {
  uint64_t tokens=0,passes=0,requests=0;
  double seconds=0,ttft=0;
  serve::Speculation spec;
  void add(const Sample& sample) {
    seconds+=sample.seconds;
    for (const auto& row:sample.rows) {
      const auto& g=row.stats;
      if (g.completion_tokens) {++requests;ttft+=g.prompt_ms;}
      tokens+=g.completion_tokens;
      passes+=g.decode_passes;
      spec.accepted+=g.drafts.accepted;
      spec.proposed+=g.drafts.proposed;
      for (size_t i=0;i<serve::Speculation::positions;++i) {
        spec.proposed_at[i]+=g.drafts.proposed_at[i];
        spec.accepted_at[i]+=g.drafts.accepted_at[i];
      }
    }
  }
  std::string tps() const { return ratio(double(tokens),seconds); }
  std::string latency() const { return ratio(ttft,double(requests)); }
  std::string per_pass() const { return ratio(double(spec.accepted),double(passes)); }
  void write(std::ostream& out) const {
    out<<",\"seconds\":"<<std::format("{}",seconds)<<",\"output_tokens\":"<<tokens
       <<",\"output_tokens_per_second\":"<<tps()<<",\"mean_ttft_ms\":"<<latency()
       <<",\"decode_passes\":"<<passes<<",\"accepted_per_pass\":"<<per_pass()
       <<",\"proposed\":"<<spec.proposed<<",\"accepted\":"<<spec.accepted
       <<",\"proposed_at\":"<<array(spec.proposed_at)<<",\"accepted_at\":"<<array(spec.accepted_at)
       <<",\"acceptance_at\":[";
    for (size_t i=0;i<serve::Speculation::positions;++i)
      out<<(i?",":"")<<ratio(double(spec.accepted_at[i]),double(spec.proposed_at[i]));
    out<<']';
  }
};

void request(std::ostream& out,const Row& row,bool synthetic) {
  const auto& g=row.stats;
  out<<"{\"prompt_tokens\":"<<g.prompt_tokens<<",\"completion_tokens\":"<<g.completion_tokens
     <<",\"ttft_ms\":"<<(g.completion_tokens?std::format("{}",g.prompt_ms):"null")
     <<",\"decode_ms\":"<<std::format("{}",g.predicted_ms)
     <<",\"decode_tokens_per_second\":"<<(g.completion_tokens>1?ratio(1000.*(g.completion_tokens-1),g.predicted_ms):"null")
     <<",\"decode_passes\":"<<g.decode_passes<<",\"tool_calls\":"<<row.calls
     <<",\"finish\":"<<json_quote(g.finish==serve::Finish::length?"length":row.calls?"tool_calls":"stop")
     <<",\"proposed_at\":"<<array(g.drafts.proposed_at)<<",\"accepted_at\":"<<array(g.drafts.accepted_at);
  if (!synthetic) out<<",\"token_ids\":"<<array(row.tokens);
  out<<'}';
}
}

void report(std::ostream& out,const Options& options,const Config& config,const File& file,
            uint32_t depth,std::span<const Sample> samples) {
  Totals summary;
  const bool synthetic=!options.synthetic.empty();
  for (const auto& sample:samples) summary.add(sample);
  if (!options.json) {
    out<<"| "<<file.path<<" | "<<config.mode<<(synthetic?" (synthetic)":"")<<" | "<<config.width<<" | "<<config.parallel<<" | "<<depth
       <<" | "<<summary.tps()<<" | "<<summary.latency()<<" | "<<summary.per_pass()<<" |\n";
    return;
  }
  const auto& params=options.sampling;
  const auto& penalties=params.penalties;
  out<<"{\"benchmark\":\"generation\",\"profiled\":false,\"synthetic_acceptance\":"<<(synthetic?"true":"false")<<",\"revision\":"
     <<json_quote(ZERO_SOURCE_REVISION)<<",\"tree\":"<<json_quote(ZERO_SOURCE_TREE);
  if (!samples.empty() && samples.front().expert_slots) {
    const auto& first=samples.front();
    out<<",\"runtime\":{\"profiling\":false,\"max_expert_cache_slots_per_layer\":"<<*first.expert_slots
       <<",\"expert_cache_file\":"<<(first.expert_file.empty()?"null":json_quote(first.expert_file))<<"}";
  }
  out
     <<",\"model\":"<<json_quote(options.model)<<",\"ple\":"<<json_quote(options.ple)
     <<",\"kv\":"<<json_quote(options.kv)<<",\"context\":"<<options.context
     <<",\"fixture\":"<<json_quote(file.path)<<",\"request_file\":"<<(file.request?"true":"false")
     <<",\"mode\":"<<json_quote(config.mode)<<",\"width\":"<<config.width<<",\"parallel\":"<<config.parallel
     <<",\"depth\":"<<depth<<",\"depth_file\":"<<json_quote(options.depth_file)
     <<",\"warmups\":"<<options.warmups<<",\"repetitions\":"<<options.repetitions
     <<",\"max_tokens\":"<<params.max_tokens<<",\"seed\":"<<params.seed
     <<",\"temperature\":"<<std::format("{}",params.temperature)<<",\"top_p\":"<<std::format("{}",params.top_p)
     <<','<<bench_filter_settings(params.filters)
     <<",\"repeat_penalty\":"<<penalties.repeat_penalty<<",\"repeat_last_n\":"<<penalties.repeat_last_n
     <<",\"presence_penalty\":"<<penalties.presence_penalty<<",\"frequency_penalty\":"<<penalties.frequency_penalty
     <<",\"backend_args\":[";
  bool first=true;
  for (const auto& arg:backend_options(options,config).qwen4) {
    if (!first) out<<',';
    first=false;
    out<<json_quote(arg);
  }
  out<<']';
  if (const auto rates=options.synthetic.find(config.width);rates!=options.synthetic.end()) {
    out<<",\"synthetic_rates\":[";
    for (size_t i=0;i<rates->second.size();++i) out<<(i?",":"")<<std::format("{}",rates->second[i]);
    out<<']';
  }
  summary.write(out);
  out<<",\"samples\":[";
  for (size_t i=0;i<samples.size();++i) {
    const auto& s=samples[i];
    Totals totals;
    totals.add(s);
    if (i) out<<',';
    out<<"{\"joint_batches\":"<<s.joint_batches<<",\"paired_prefill_batches\":"<<s.paired_prefill_batches;
    totals.write(out);
    out<<",\"requests\":[";
    for (size_t j=0;j<s.rows.size();++j) {
      if (j) out<<',';
      request(out,s.rows[j],synthetic);
    }
    out<<"]}";
  }
  out<<"]}";
}
}
