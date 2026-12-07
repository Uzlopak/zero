#include "inference_bench_qwen4.hpp"
#include "inference_bench_backend.hpp"
#include "qwen35_ze.hpp"
#include "qwen4_ze.hpp"

namespace zero {
Result<std::vector<InferenceBenchResult>> run_qwen4_inference_bench(
    const GgufFile& file,InferenceBenchOptions& o,InferenceBenchMetadata& m) {
  if (o.engram.empty()) return failure("Qwen4 needs the engram table: --ple FILE");
  if (o.backend=="vulkan") return failure("Qwen4 runs on Level Zero only",ErrorCode::unsupported);
  if (!o.ubatch_set) o.ubatch=1;
  if (o.ubatch!=1) return failure("Qwen4 prefills one token at a time: --ubatch-size 1",ErrorCode::unsupported);
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(capacity,inference_bench_capacity(o,std::min(config.context,config.indexer_top_k)));
  ZERO_ASSIGN(policy,inference_bench_tokens(file,config.vocab));
  ZERO_ASSIGN(engram,Qwen4Engram::open(o.engram,config));
  Qwen4ZeOptions gpu;
  gpu.positions=capacity;
  ZERO_ASSIGN(model,Qwen4Ze::create(file,engram,qwen35_ze_kernel_directory(),gpu));
  m.context_capacity=capacity; m.vocab=policy.vocab; m.bos=policy.bos;
  m.backend="Level Zero";
  m.device=model->device_description();
  m.state="FP32 attention KV and recurrent state";
  m.logits="greedy token selected on the GPU after the last prompt token of each logical batch and every "
      "generation step; no CPU logit scan";
  m.synchronization="the host waits for every submission; prompts run one token at a time";
  InferenceBenchRunnerBackend backend(*model);
  return run_inference_bench(o,policy,backend);
}
}
