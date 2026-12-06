#include "inference_bench_qwen35.hpp"
#include "qwen35_gpu.hpp"
#include "qwen35_ze.hpp"
#include <cstdlib>

namespace zero {
namespace {
// Both runners wait for every submission, so there is nothing left to synchronize.
template <class Model>
class Backend final : public InferenceBenchBackend {
 public:
  explicit Backend(Model& model):model_(model) {}
  // A failed Level Zero clear faults the runner, which the next step reports.
  [[nodiscard]] Status reset() override { model_.reset(); return {}; }
  [[nodiscard]] Status prefill(std::span<const uint32_t> ids,bool) override {
    ZERO_CHECK(model_.prefill(ids));
    return {};
  }
  [[nodiscard]] Status forward(uint32_t id) override {
    ZERO_CHECK(model_.forward(id));
    return {};
  }
  [[nodiscard]] Status synchronize() override { return {}; }
  uint32_t position() const override { return model_.position(); }
 private:
  Model& model_;
};
}
Result<std::vector<InferenceBenchResult>> run_qwen35_inference_bench(
    const GgufFile& file,InferenceBenchOptions& o,InferenceBenchMetadata& m) {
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
    Backend backend(*model);
    return run_inference_bench(o,policy,backend);
  }
  Qwen35Options gpu;
  gpu.prefill_width=o.ubatch;
  gpu.select=true;
  ZERO_ASSIGN(model,Qwen35Gpu::create(file,capacity,gpu));
  m.device=model->device_description();
  Backend backend(*model);
  return run_inference_bench(o,policy,backend);
}
}
