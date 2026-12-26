#pragma once
#include "core/status.hpp"
#include <cstdint>
#include <span>
#include <string>
#include <vector>

namespace zero {
// One planner pass over every layer, for a prompt piece or a decoded step: its rows and how many of them
// picked each expert, by layer then expert.
struct ExpertCall {
  bool decode=false;
  uint32_t rows=0;
  std::vector<uint16_t> counts{};
};

// The passes of a run, and the experts the engine read from the SSD during it with `slots` per layer (0: the
// run was all-resident).
struct ExpertTrace {
  uint32_t layers=0,experts=0,slots=0;
  uint64_t prompt_reads=0,decode_reads=0;
  std::vector<ExpertCall> calls{};
};

struct ExpertPolicy {
  uint32_t half_life=0;  // in calls; 0 evicts the least recently used
  uint32_t pools=0;      // 0: a cache per layer; n: layer i shares cache i%n with the others of that remainder
  bool whole_prompts=false;  // with a score, a prompt piece's use weighs 1 like a decoded step's
  // In a pool, a prompt piece replaces another layer's expert only while its layer holds less than `slots` and
  // that one holds more.
  bool keep_shares=false;
};

struct ExpertReplay {
  uint64_t prompt=0,decode=0;  // experts read
};

// expert_plan's rules one call at a time, starting empty: the experts of a call stay, its misses take empty slots
// and then the worst ones, the most picked first, and a miss without a slot is read and not kept. The planner
// kernels are checked against it.
class ExpertRule {
 public:
  [[nodiscard]] static Result<ExpertRule> create(uint32_t layers,uint32_t experts,uint32_t slots,ExpertPolicy);
  // One layer's pass: how many of its rows picked each of its experts. Returns the experts read.
  uint32_t step(uint32_t layer,std::span<const uint16_t> counts,bool decode,uint32_t rows);
  // The layer's cache, or the pool it shares: layer*experts+expert by slot, -1 for an empty slot.
  std::span<const int64_t> owners(uint32_t layer) const { return caches_[layer%caches_.size()].owner; }
 private:
  struct Cache {
    std::vector<int64_t> owner;
    std::vector<uint64_t> stamp;  // the call that last used the slot
  };
  uint32_t experts_=0,slots_=0;
  ExpertPolicy policy_;
  float decay_=0;
  uint64_t clock_=0;
  std::vector<Cache> caches_;
  std::vector<int64_t> where_;  // the slot of each expert, -1 without one
  std::vector<float> score_;
  std::vector<uint32_t> held_;  // slots a layer's experts occupy
  std::vector<uint32_t> misses_;
  std::vector<std::pair<double,uint32_t>> victims_;
};

[[nodiscard]] Result<ExpertReplay> replay_experts(const ExpertTrace&,uint32_t slots,ExpertPolicy);

[[nodiscard]] Status write_expert_trace(const std::string& path,const ExpertTrace&);
[[nodiscard]] Result<ExpertTrace> read_expert_trace(const std::string& path);
}
