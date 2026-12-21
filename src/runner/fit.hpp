#pragma once
#include "core/status.hpp"

namespace zero {
struct CliOptions;

// All sizes are bytes across the requested sequences. The trunk weights are
// shared, while each slot owns its state, prefill buffers and draft workspace.
struct FitSizes {
  uint64_t weights=0,experts=0,state_start=0,state_full=0,workspace=0,draft=0,loading=0,checkpoints=0;
  uint64_t stream_fixed=0,reader=0;
  uint32_t layers=0,min_slots=0,max_slots=0;
  uint64_t gate_bytes=0,down_bytes=0,page=0;
  uint64_t joint=0,prefill=0,stream_loading=0;
  uint64_t startup_guard=0,growth_guard=0;
  uint64_t disk_limit=0;
  uint64_t adjacent_prefill=0; // optional, allocated only from available headroom
};
struct FitRequest {
  uint64_t available=0,reserve=0;
  uint32_t parallel=1;
  std::optional<uint32_t> slots{}; // Explicit zero pins resident placement.
  bool require_stream=false;
};
struct FitPlan {
  uint32_t slots=0;
  uint64_t startup=0,peak=0,expert_bytes=0,required=0;
  uint64_t disk_staging=0;
};
[[nodiscard]] Result<FitPlan> fit_memory(const FitSizes&,const FitRequest&);
[[nodiscard]] Result<FitSizes> estimate_fit(const CliOptions&,uint32_t parallel);
}
