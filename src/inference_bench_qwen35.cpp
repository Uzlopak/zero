#include "inference_bench_qwen35.hpp"
#include "inference_bench_backend.hpp"
#include "qwen35_gpu.hpp"
#include "qwen35_ze.hpp"
#include <cstdlib>

namespace zero {
Result<std::vector<InferenceBenchResult>> run_qwen35_inference_bench(
    const GgufFile& file,InferenceBenchOptions& o,InferenceBenchMetadata& m) {
  if (o.kv!=KvCacheType::f32) return failure("Qwen3.5 has an FP32 KV cache only",ErrorCode::unsupported);
  if (!o.ubatch_set) o.ubatch=Qwen35Options{}.prefill_width;
  ZERO_ASSIGN(config,Qwen35Config::create(file));
  ZERO_ASSIGN(capacity,inference_bench_capacity(o,config.context));
  ZERO_ASSIGN(policy,inference_bench_tokens(file,config.vocab));
  m.context_capacity=capacity; m.vocab=policy.vocab; m.bos=policy.bos;
  m.state="FP32 attention KV and recurrent state";
  m.logits="greedy token selected on the GPU after the last prompt token of each logical batch and every "
      "generation step; no CPU logit scan";
  m.synchronization="the host waits for every submission";
  m.settings.emplace_back("ZERO_KERNELS",std::getenv("ZERO_KERNELS")?std::getenv("ZERO_KERNELS"):"<unset>");
  if (qwen35_use_level_zero(o.backend)) {
    ZERO_ASSIGN(model,Qwen35Ze::create(file,capacity,qwen35_ze_kernel_directory(),o.ubatch));
    m.backend="Level Zero";
    m.device=model->device_description();
    InferenceBenchRunnerBackend backend(*model);
    return run_inference_bench(o,policy,backend);
  }
  Qwen35Options gpu;
  gpu.prefill_width=o.ubatch;
  gpu.select=true;
  ZERO_ASSIGN(model,Qwen35Gpu::create(file,capacity,gpu));
  m.device=model->device_description();
  InferenceBenchRunnerBackend backend(*model);
  return run_inference_bench(o,policy,backend);
}
}
