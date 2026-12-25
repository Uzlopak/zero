#pragma once
#include "core/status.hpp"
#include <cstdint>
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

// expert_plan's rules over a trace, starting empty: the experts of a call stay, its misses take empty slots and
// then the worst ones, the most picked first, and a miss without a slot is read and not kept.
[[nodiscard]] Result<ExpertReplay> replay_experts(const ExpertTrace&,uint32_t slots,ExpertPolicy);

[[nodiscard]] Status write_expert_trace(const std::string& path,const ExpertTrace&);
[[nodiscard]] Result<ExpertTrace> read_expert_trace(const std::string& path);
}
