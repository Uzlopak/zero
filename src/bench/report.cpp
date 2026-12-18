#include "bench/bench.hpp"
#include <format>
#include <iomanip>

namespace zero {
namespace {
std::string quote(std::string_view value) {
  std::string out="\"";
  constexpr char hex[]="0123456789abcdef";
  for (const char raw:value) {
    const auto c=static_cast<unsigned char>(raw);
    if (c=='"' || c=='\\') { out+='\\'; out+=char(c); }
    else if (c<32) { out+="\\u00"; out+=hex[c>>4]; out+=hex[c&15]; }
    else out+=char(c);
  }
  return out+'"';
}
std::string markdown(std::string_view value) {
  std::string out;
  for (const char c:value) {
    if (c=='\n' || c=='\r') out+=' ';
    else if (c=='|') out+="&#124;";
    else out+=c;
  }
  return out;
}
}
std::string bench_filter_settings(const SamplingFilters& filters) {
  const auto& a=filters.advanced;
  const auto list=[](const auto& strings) {
    std::string out="[";
    for (const auto& text:strings) {
      if (out.size()>1) out+=',';
      out+=quote(text);
    }
    return out+"]";
  };
  return std::format(R"("top_k":{},"min_p":{},"typical_p":{},"xtc_probability":{},"xtc_threshold":{},)"
                     R"("dry_multiplier":{},"dry_base":{},"dry_allowed_length":{},"dry_penalty_last_n":{},)"
                     R"("dry_sequence_breakers":{},"samplers":{})",
      filters.top_k,filters.min_p,a.typical_p,a.xtc_probability,a.xtc_threshold,a.dry_multiplier,a.dry_base,
      a.dry_allowed_length,a.dry_penalty_last_n,list(a.dry_sequence_breakers),list(a.samplers));
}
void write_inference_bench(std::ostream& out,const InferenceBenchOptions& o,
    const InferenceBenchMetadata& m,std::span<const InferenceBenchResult> results) {
  const auto& p=o.penalties;
  if (o.json) {
    out<<std::setprecision(17)<<"{\n  \"schema_version\": 1,\n  \"model\": "<<quote(o.model)
       <<",\n  \"model_name\": "<<quote(m.model_name)<<",\n  \"architecture\": "<<quote(m.architecture)
       <<",\n  \"model_type\": "<<quote(m.model_type)<<",\n  \"model_size_bytes\": "<<m.size_bytes
       <<",\n  \"model_params\": "<<m.n_params<<",\n  \"n_gpu_layers\": -1"
       <<",\n  \"quantization\": "<<quote(m.quantization)<<",\n  \"backend\": "<<quote(m.backend)<<",\n  \"device\": "<<quote(m.device)
       <<",\n  \"build\": "<<quote(m.build)<<",\n  \"batch_size\": "<<o.batch<<",\n  \"ubatch_size\": "<<o.ubatch
       <<",\n  \"context_depth\": "<<o.depth<<",\n  \"context_capacity\": "<<m.context_capacity
       <<",\n  \"repetitions\": "<<o.repetitions<<",\n  \"seed\": "<<o.seed<<",\n  \"vocab_size\": "<<m.vocab
       <<",\n  \"temperature\": "<<o.temperature<<",\n  \"top_p\": "<<o.top_p
       <<",\n  "<<bench_filter_settings(o.filters)
       <<",\n  \"repeat_penalty\": "<<p.repeat_penalty<<",\n  \"repeat_last_n\": "<<p.repeat_last_n
       <<",\n  \"presence_penalty\": "<<p.presence_penalty<<",\n  \"frequency_penalty\": "<<p.frequency_penalty
       <<",\n  \"bos_token_id\": "<<(m.bos?std::to_string(*m.bos):"null")
       <<",\n  \"state_precision\": "<<quote(m.state)<<",\n  \"logits\": "<<quote(m.logits)
       <<",\n  \"synchronization\": "<<quote(m.synchronization)
       <<",\n  \"runtime\": {\"speculation\": false, \"sampling\": "<<(o.temperature>0?"true":"false")
       <<", \"profiling\": "<<(m.profiling?"true":"false")<<", \"mtp_cache\": "<<(o.draft?"true":"false")
       <<", \"max_expert_cache_slots_per_layer\": "<<o.max_expert_cache
       <<", \"expert_cache_file\": "<<(m.expert_cache_file.empty()?"null":quote(m.expert_cache_file))
       <<", \"eviction_idle_seconds\": "<<o.eviction_idle_seconds
       <<", \"expert_cache_memory_reserve_mib\": "<<o.expert_cache_memory_reserve_mib
       <<", \"expert_cache_read_threads\": "<<o.expert_cache_read_threads<<", \"packed_prefill\": true";
    for (const auto& [key,value]:m.settings) out<<", "<<quote(key)<<": "<<quote(value);
    out<<"},\n  \"results\": [";
    for (size_t i=0;i<results.size();++i) {
      const auto& r=results[i];
      out<<(i?",":"")<<"\n    {\"test\": "<<quote(r.test.name())<<", \"n_prompt\": "<<r.test.prompt
         <<", \"n_gen\": "<<r.test.generation<<", \"measured_tokens\": "<<r.test.tokens()
         <<", \"mean_tokens_per_second\": "<<r.mean<<", \"stddev\": "<<r.stddev<<", \"samples\": [";
      for (size_t j=0;j<r.samples.size();++j) {
        out<<(j?", ":"")<<"{\"seconds\": "<<r.samples[j].seconds
           <<", \"tokens_per_second\": "<<r.samples[j].tokens_per_second;
        if (o.max_expert_cache) out<<", \"expert_requests\": "<<r.samples[j].reads.requests
                               <<", \"experts_read\": "<<r.samples[j].reads.experts;
        out<<"}";
      }
      out<<"]}";
    }
    out<<"\n  ]\n}\n";
    return;
  }
  const InferenceBenchOptions defaults;
  const bool batch=o.batch!=defaults.batch, ubatch=o.ubatch!=defaults.ubatch, depth=o.depth!=0;
  out<<"| model | size | params | backend | ngl |";
  if (batch) out<<" b |";
  if (ubatch) out<<" ub |";
  if (depth) out<<" depth |";
  out<<" test | t/s |\n| --- | ---: | ---: | --- | ---: |";
  if (batch) out<<" ---: |";
  if (ubatch) out<<" ---: |";
  if (depth) out<<" ---: |";
  out<<" --- | ---: |\n"<<std::fixed<<std::setprecision(2);
  std::string model=m.model_name;
  if (!m.model_type.empty() && model.find(m.model_type)==model.npos) model+=' '+m.model_type;
  for (const auto& r:results) {
    out<<"| "<<markdown(model)<<" | "<<double(m.size_bytes)/1073741824.0<<" GiB | "<<double(m.n_params)/1e9<<" B | "<<markdown(m.backend)<<" | -1 |";
    if (batch) out<<' '<<o.batch<<" |";
    if (ubatch) out<<' '<<o.ubatch<<" |";
    if (depth) out<<' '<<o.depth<<" |";
    out<<' '<<r.test.name()<<" | "<<r.mean<<" ± "<<r.stddev<<" |\n";
  }
  out<<"\nseed: "<<o.seed<<"; repetitions: "<<o.repetitions<<"; batch: "<<o.batch
     <<"; ubatch: "<<o.ubatch<<"; depth: "<<o.depth<<"; context capacity: "<<m.context_capacity
     <<"; state: "<<markdown(m.state)<<"; packed prefill; "
     <<"speculation off; sampling "<<(o.temperature>0?"on":"off")
     <<"; profiling "<<(m.profiling?"on":"off")
     <<".\n"
     <<"\nDevice: "<<markdown(m.device)<<"\n\nBuild: "<<markdown(m.build)<<"\n";
  if (o.max_expert_cache) {
    out<<"\nExperts loaded from disk with up to "<<o.max_expert_cache<<" slots per layer. "
       <<"Reader threads "<<o.expert_cache_read_threads<<". Memory reserve "<<o.expert_cache_memory_reserve_mib<<" MiB. ";
    if (o.eviction_idle_seconds) out<<"Idle eviction after "<<o.eviction_idle_seconds<<" s.\n";
    else out<<"Idle eviction disabled.\n";
  }
  else out<<"\nAll experts resident.\n";
  if (o.filters.enabled()) out<<"\nGPU filters `"<<markdown(bench_filter_settings(o.filters))<<"`\n";
  if(o.temperature>0)out<<"\nTemperature: "<<o.temperature<<"; top-p: "<<o.top_p<<"\n";
  if(p.enabled())out<<std::format("\n`--repeat-penalty {} --repeat-last-n {} --presence-penalty {} --frequency-penalty {}`\n",
      p.repeat_penalty,p.repeat_last_n,p.presence_penalty,p.frequency_penalty);
  for (const auto& [key,value]:m.settings)
    if (value!="<unset>") out<<"\n"<<markdown(key)<<": "<<markdown(value)<<"\n";
}
}
