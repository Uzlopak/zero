#include "bench/bench.hpp"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <random>

namespace zero {
namespace {
[[nodiscard]] Status prompt(InferenceBenchBackend& backend,std::span<const uint32_t> ids,uint32_t batch,bool logits) {
  while (!ids.empty()) {
    const auto n=std::min<size_t>(batch,ids.size());
    ZERO_CHECK(backend.prefill(ids.first(n),logits && n==ids.size()));
    ids=ids.subspan(n);
  }
  return {};
}
[[nodiscard]] Status prepare(InferenceBenchBackend& backend,std::span<const uint32_t> depth,uint32_t batch) {
  ZERO_CHECK(backend.reset());
  if (backend.position()!=0) return failure("reset did not clear sequence position",ErrorCode::validation);
  ZERO_CHECK(prompt(backend,depth,batch,false));
  if (backend.position()!=depth.size()) return failure("depth preparation token count mismatch",ErrorCode::validation);
  return backend.synchronize();
}
[[nodiscard]] Status generate(InferenceBenchBackend& backend,std::span<const uint32_t> ids) {
  for (const auto id:ids) {
    ZERO_CHECK(backend.forward(id));
    ZERO_CHECK(backend.synchronize());
  }
  return {};
}
}
Result<std::vector<InferenceBenchResult>> run_inference_bench(const InferenceBenchOptions& o,
    InferenceBenchTokens policy,InferenceBenchBackend& backend,std::function<double()> now,InferenceBenchObserver* observer) {
  ZERO_ASSIGN(cases,inference_bench_cases(o));
  ZERO_CHECK(inference_bench_capacity(o,UINT32_MAX));
  if (!policy.vocab || (policy.bos && *policy.bos>=policy.vocab)) return failure("invalid benchmark vocabulary/BOS");
  if (!now) now=[origin=std::chrono::steady_clock::now()] {
    return std::chrono::duration<double>(std::chrono::steady_clock::now()-origin).count();
  };
  std::vector<InferenceBenchResult> results;
  for (const auto& test:cases) {
    // Generate once outside timing and replay the identical workload for every
    // repetition. mt19937_64 plus rejection mapping is library-independent.
    std::mt19937_64 rng(o.seed);
    const uint64_t threshold=(uint64_t(0)-policy.vocab)%policy.vocab;
    std::vector<uint32_t> ids(size_t(o.depth)+test.tokens());
    for (auto& id:ids) {
      uint64_t draw;
      do { draw=rng(); } while (draw<threshold);
      id=uint32_t(draw%policy.vocab);
    }
    if (policy.bos) {
      // The depth prefix, prompt, and generation each follow their synthetic
      // input contract: replace the first input ID, without adding a step.
      ids.front()=*policy.bos;
      if (test.prompt) ids[o.depth]=*policy.bos;
      if (test.generation) ids[size_t(o.depth)+test.prompt]=*policy.bos;
    }
    const auto all=std::span<const uint32_t>(ids);
    const auto depth=all.first(o.depth), prefill=all.subspan(o.depth,test.prompt);
    const auto generation=all.subspan(size_t(o.depth)+test.prompt);
    // Full prompt warmup; generation warms one forward pass, never G steps.
    ZERO_CHECK(prepare(backend,depth,o.batch));
    ZERO_CHECK(prompt(backend,prefill,o.batch,true));
    if (!generation.empty()) ZERO_CHECK(generate(backend,generation.first(1)));
    ZERO_CHECK(backend.synchronize());
    InferenceBenchResult result{test,{}};
    result.samples.reserve(o.repetitions);
    for (uint32_t repetition=0;repetition<o.repetitions;++repetition) {
      ZERO_CHECK(prepare(backend,depth,o.batch));
      if(observer)ZERO_CHECK(observer->begin(test,repetition));
      const auto before=backend.expert_reads();
      const double start=now();
      ZERO_CHECK(prompt(backend,prefill,o.batch,true));
      ZERO_CHECK(generate(backend,generation));
      ZERO_CHECK(backend.synchronize());
      const double seconds=now()-start;
      if(observer)ZERO_CHECK(observer->end());
      if (!(seconds>0) || !std::isfinite(seconds)) return failure("invalid benchmark elapsed time",ErrorCode::internal);
      if (backend.position()!=uint64_t(o.depth)+test.tokens())
        return failure("benchmark processed-token count mismatch",ErrorCode::validation);
      const double rate=double(test.tokens())/seconds;
      const auto after=backend.expert_reads();
      result.samples.push_back({seconds,rate,{after.requests-before.requests,after.experts-before.experts}});
      // Welford's arithmetic mean and sample variance of per-repetition rates.
      const double delta=rate-result.mean;
      result.mean+=delta/double(result.samples.size());
      result.stddev+=delta*(rate-result.mean);
    }
    result.stddev=result.samples.size()>1 ? std::sqrt(std::max(0.0,result.stddev)/double(result.samples.size()-1)) : 0;
    results.push_back(std::move(result));
  }
  return results;
}
}
