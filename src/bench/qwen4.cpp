#include "bench/qwen4.hpp"
#include "bench/backend.hpp"
#include "bench/metric_stream.hpp"
#include "ze/kernels.hpp"
#include "runner/ze.hpp"
#include "runner/prefill.hpp"
#include "text/tokenizer.hpp"

namespace zero {
Result<std::vector<InferenceBenchResult>> run_qwen4_inference_bench(
    const GgufFile& file,InferenceBenchOptions& o,InferenceBenchMetadata& m) {
  if (o.engram.empty()) return failure("Qwen4 needs the engram table: --ple FILE");
  // The chunk sizes are fixed (prefill.hpp); -ub only names the widest one.
  const uint32_t widest=Qwen4ZePrefill::widths.front();
  if (!o.ubatch_set) o.ubatch=widest;
  if (o.ubatch!=widest)
    return failure("Qwen4 has fixed prompt chunks of up to "+std::to_string(widest)+" tokens",ErrorCode::unsupported);
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(capacity,inference_bench_capacity(o,config.context));
  ZERO_ASSIGN(policy,inference_bench_tokens(file,config.vocab));
  ZERO_ASSIGN(engram,Qwen4Engram::open(o.engram,config));
  Qwen4ZeOptions gpu;
  gpu.positions=capacity;
  gpu.nvfp4_kv=o.kv==KvCacheType::nvfp4;
  gpu.max_expert_cache=o.max_expert_cache;
  gpu.model_path=o.model;
  gpu.expert_cache_unpacked_path=o.expert_cache_unpacked_path;
  gpu.eviction_idle_seconds=o.eviction_idle_seconds;
  gpu.idle_core_slots=o.idle_core_slots;
  gpu.core_idle_seconds=o.core_idle_seconds;
  gpu.expert_cache_memory_reserve_mib=o.expert_cache_memory_reserve_mib;
  gpu.expert_cache_read_threads=o.expert_cache_read_threads;
  gpu.draft=o.draft;
  m.settings.emplace_back("q8_prefill_activations","int16");
  gpu.expert_activity=true;
  m.settings.emplace_back("expert_activity","on");
  ZERO_ASSIGN(capture,inference_bench_metric_stream(m));
  ZERO_ASSIGN(model,Qwen4Ze::create(file,engram,ze_kernel_directory(),gpu));
  if (o.filters.enabled()) {
    ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
    ZERO_CHECK(model->set_filters(o.filters,&tokenizer));
    model->constraint_selection(true);
  }
  m.expert_cache_file=model->expert_cache_file();
  m.context_capacity=capacity; m.vocab=policy.vocab; m.bos=policy.bos;
  m.backend="Level Zero";
  m.device=model->device_description();
  m.state=gpu.nvfp4_kv?"NVFP4 attention KV (vLLM QAT rows), FP32 recurrent state":"FP32 attention KV and recurrent state";
  m.logits="greedy token selected on the GPU after the last prompt token of each logical batch and every "
      "generation step; no CPU logit scan";
  if(o.temperature>0)m.logits="GPU temperature/top-p sampling after the last prompt token of each logical batch and "
      "every generation step; synthetic inputs remain fixed; no CPU logit scan";
  if (o.filters.enabled()) m.logits+=". GPU filters active on fixed inputs";
  m.synchronization="the host waits for every submission; prompts run in chunks of 1024 to 8 tokens, approximate, the "
      "last chunk ending at the batch's last token; the first (length mod 8) tokens use exact decode arithmetic";
  if (o.max_expert_cache) m.synchronization+=". During decode, only expert cache misses require additional host waits";
  InferenceBenchRunnerBackend backend(*model,o);
  auto results=run_inference_bench(o,policy,backend,{},capture.get());
  m.settings.emplace_back("adjacent_expert_prefill",model->has_adjacent_prefill()?"on":"off");
  return results;
}
}
