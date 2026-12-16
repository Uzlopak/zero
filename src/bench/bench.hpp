#pragma once
#include "core/kv_cache_type.hpp"
#include "core/status.hpp"
#include "core/experts.hpp"
#include <cstdint>
#include <functional>
#include <optional>
#include <ostream>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace zero {
struct InferenceBenchCase {
  uint32_t prompt=0, generation=0;
  std::string name() const;
  uint64_t tokens() const { return uint64_t(prompt)+generation; }
};
struct InferenceBenchOptions {
  std::string model;
  uint32_t prompt=512, generation=128, depth=0, batch=2048, ubatch=512, repetitions=5;
  uint64_t seed=0;
  double temperature=0,top_p=0.9;
  std::optional<InferenceBenchCase> combined;
  bool json=false, help=false;
  bool ubatch_set=false;       // otherwise each architecture picks its own
  bool expert_activity=false;
  bool draft=false;            // maintain MTP prompt/decode caches; generation still replays fixed inputs
  std::string engram;          // --ple, which Qwen4 needs
  std::string expert_cache_unpacked_path;
  uint32_t max_expert_cache=0;     // maximum disk-backed expert slots per layer, 0 keeps all experts resident
  uint32_t eviction_idle_seconds=default_eviction_idle_seconds;
  uint32_t expert_cache_memory_reserve_mib=default_expert_cache_memory_reserve_mib;
  uint32_t expert_cache_read_threads=default_expert_cache_read_threads;
  KvCacheType kv=KvCacheType::f32;  // -ctk/-ctv; nvfp4 is Qwen4 only
};
struct InferenceBenchTokens { uint32_t vocab; std::optional<uint32_t> bos; };
struct InferenceBenchSample { double seconds, tokens_per_second; ExpertReads reads{}; };
struct InferenceBenchResult {
  InferenceBenchCase test;
  std::vector<InferenceBenchSample> samples;
  double mean=0, stddev=0;
};
// Testable sequence boundary. Production calls ModelRunner without profiling,
// speculation. Sampling is opt-in; synchronize() must complete all prior device work.
class InferenceBenchBackend {
 public:
  virtual ~InferenceBenchBackend()=default;
  [[nodiscard]] virtual Status reset()=0;
  [[nodiscard]] virtual Status prefill(std::span<const uint32_t>,bool logits)=0;
  [[nodiscard]] virtual Status forward(uint32_t)=0;
  [[nodiscard]] virtual Status synchronize()=0;
  virtual uint32_t position() const=0;
  virtual ExpertReads expert_reads() const { return {}; }
};
// Optional diagnostics bracket measured repetitions, outside their timers and excluding depth/warmup.
class InferenceBenchObserver {
 public:
  virtual ~InferenceBenchObserver()=default;
  [[nodiscard]] virtual Status begin(const InferenceBenchCase&,uint32_t repetition)=0;
  [[nodiscard]] virtual Status end()=0;
};
struct InferenceBenchMetadata {
  std::string model_name, architecture, quantization, device, build;
  uint32_t context_capacity=0, vocab=0;
  std::optional<uint32_t> bos;
  std::vector<std::pair<std::string,std::string>> settings{};
  uint64_t size_bytes=0, n_params=0;
  std::string model_type{};
  std::string expert_cache_file{};
  bool profiling=false;
  // How the measured runner works, as printed in the report; defaults describe Inkling.
  std::string backend="Level Zero";
  std::string state="FP32 KV and ShortConv";
  std::string logits="last prompt token and every generation step; full padded FP32 LM head and softcap; "
      "host-visible coherent mapped output, host barrier and fence, no staging copy or CPU logit scan; depth has no logits";
  std::string synchronization="fence per physical submission; queue idle before timing, after every generation step and at end";
};
struct InferenceBenchModelInfo {
  uint64_t size_bytes=0, n_params=0;
  std::string quantization, type_label;
};
[[nodiscard]] Result<InferenceBenchModelInfo> inference_bench_model_info(std::span<const struct GgufTensor>);
[[nodiscard]] Result<InferenceBenchOptions> parse_inference_bench(std::span<const std::string_view>);
[[nodiscard]] Result<std::vector<InferenceBenchCase>> inference_bench_cases(const InferenceBenchOptions&);
[[nodiscard]] Result<uint32_t> inference_bench_capacity(const InferenceBenchOptions&,uint32_t model_capacity);
[[nodiscard]] Result<InferenceBenchTokens> inference_bench_tokens(const class GgufFile&,uint32_t vocab);
[[nodiscard]] Result<std::vector<InferenceBenchResult>> run_inference_bench(
    const InferenceBenchOptions&,InferenceBenchTokens,InferenceBenchBackend&,
    std::function<double()> now={},InferenceBenchObserver* observer=nullptr);
void write_inference_bench(std::ostream&,const InferenceBenchOptions&,
    const InferenceBenchMetadata&,std::span<const InferenceBenchResult>);
int run_inference_bench_cli(int argc,char** argv);
}
