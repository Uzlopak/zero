#pragma once
#include "bench/agent_replay.hpp"
#include "bench/agent_prefill.hpp"
#include "serve/eviction_policy.hpp"
#include <iosfwd>

namespace zero {
class Qwen4Ze;
// These observations require all workers to be idle, or a single serial diagnostic request.
struct CacheInspection {
  std::vector<Qwen4Ze*> runners;
  bool streamed=false;  // logit checks only: experts may be read from disk, so no timing is valid
  [[nodiscard]] static Result<CacheInspection> bind(serve::ServeEngine& engine,bool streamed=false);
  [[nodiscard]] static Status limit_prefill(serve::ServeEngine&,size_t chunk,
      std::span<std::vector<agent::PrefillSpan>> events,bool slices_only=false);
  [[nodiscard]] Status prompt_state(size_t slot,std::iostream& stream,bool compare) const;
  void index_layout() const;
  void measure_peak() const;
  [[nodiscard]] Status rank_checkpoints(serve::EvictionPolicy,double token_ms) const;
  void enable_device_kv_copy() const;
  void force_shared_kv() const;
  [[nodiscard]] Status reset_wave(bool share,bool force) const;
  [[nodiscard]] Status resident() const;
  [[nodiscard]] Status flush_disk() const;
  [[nodiscard]] Result<std::span<const float>> logits(size_t slot) const;
  [[nodiscard]] Status memory(std::ostream&) const;
  [[nodiscard]] Status benchmark_transfers(uint32_t tokens,uint32_t repetitions) const;
  [[nodiscard]] Status benchmark_private_copy(uint32_t tokens,uint32_t repetitions) const;
  [[nodiscard]] Status benchmark_shared_copy(uint32_t tokens,uint32_t repetitions) const;
  [[nodiscard]] Status benchmark_rewind(uint32_t tokens,uint32_t repetitions) const;
};
namespace agent {
[[nodiscard]] Status oracle(Replay&,const CacheInspection&,const std::string& path);
// With a drafter no logits are kept: ids_only compares token IDs, finish reasons and prompt sizes with cold runs.
[[nodiscard]] Status verify(Replay&,const CacheInspection&,const Trace&,const std::string& directory,bool split_seeds=false,bool pair=false,bool contended=false,bool ids_only=false);
}
}
