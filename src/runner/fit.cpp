#include "runner/fit.hpp"
#include <algorithm>
#include <initializer_list>

namespace zero {
namespace {
constexpr uint64_t mib=1u<<20;

[[nodiscard]] Result<uint64_t> sum(std::initializer_list<uint64_t> terms) {
  uint64_t result=0;
  for (auto value:terms) {
    if (value>UINT64_MAX-result) return failure("fit memory size overflow");
    result+=value;
  }
  return result;
}

[[nodiscard]] Result<FitPlan> estimate(const FitSizes& s,const FitRequest& r,uint32_t slots) {
  uint64_t start=s.experts,full=s.experts;
  if (slots) {
    // All three planes in each layer have independent binding pages.
    const auto plane=[&](uint64_t size)->Result<uint64_t> {
      if (!size || !s.page || size>(UINT64_MAX-(s.page-1))/slots) return failure("invalid expert plane size");
      return (slots*size+s.page-1)/s.page*s.page;
    };
    ZERO_ASSIGN(gate,plane(s.gate_bytes));
    ZERO_ASSIGN(down,plane(s.down_bytes));
    ZERO_ASSIGN(layer,sum({gate,gate,down}));
    if (layer>UINT64_MAX/s.layers) return failure("expert cache size overflow");
    full=layer*s.layers;
    start=s.layers*3ull*s.page;
  }
  ZERO_ASSIGN(fixed,sum({s.weights,s.workspace,s.prefill,s.draft,slots?s.stream_fixed:0,slots?s.reader:0}));
  ZERO_ASSIGN(startup,sum({fixed,start,s.state_start,s.loading,slots?s.stream_loading:0}));
  // Capture can coexist with a full RAM store and one background heap copy. The disk writer is shared by slots.
  const uint64_t incoming=s.disk_limit?s.state_full/r.parallel:0;
  ZERO_ASSIGN(staging,sum({incoming,std::min(incoming,s.disk_limit)}));
  ZERO_ASSIGN(grown,sum({fixed,full,s.state_full,s.checkpoints,s.joint,staging}));
  const auto peak=std::max(startup,grown);
  ZERO_ASSIGN(needed,sum({peak,r.reserve}));
  ZERO_ASSIGN(initial,sum({s.weights,start,slots?s.stream_fixed:0,slots?s.reader:0,s.startup_guard}));
  ZERO_ASSIGN(growth,sum({grown,slots || r.parallel>1?s.growth_guard:0}));
  return FitPlan{slots,startup,peak,full,std::max({needed,initial,growth}),staging};
}
}

Result<FitPlan> fit_memory(const FitSizes& s,const FitRequest& r) {
  if (!s.layers || !s.min_slots || s.max_slots<s.min_slots || s.max_slots>256 || !r.parallel || r.parallel>8)
    return failure("invalid fit geometry");
  if (r.slots && *r.slots && (*r.slots<s.min_slots || *r.slots>s.max_slots))
    return failure("fit: expert cache must hold between "+std::to_string(s.min_slots)+" and "+
                   std::to_string(s.max_slots)+" experts per layer");
  if (r.require_stream && r.slots==0) return failure("fit: an expert directory requires disk-backed experts");
  const bool stream=r.require_stream || r.slots.value_or(0)>0;
  if (stream && r.parallel>1) return failure("fit: disk-backed experts require --parallel 1",ErrorCode::unsupported);
  const auto fits=[&](const FitPlan& p) { return p.required<=r.available; };
  FitPlan smallest;
  if (!stream) {
    ZERO_ASSIGN(resident,estimate(s,r,0));
    if (fits(resident)) return resident;
    smallest=resident;
  }
  if (r.parallel==1 && (!r.slots || *r.slots)) {
    const auto minimum=r.slots.value_or(s.min_slots);
    for (uint32_t n=r.slots.value_or(s.max_slots);n>=minimum;--n) {
      ZERO_ASSIGN(disk,estimate(s,r,n));
      if (fits(disk)) return disk;
      if (!smallest.required || disk.required<smallest.required) smallest=disk;
    }
  }
  const auto shortfall=smallest.required-r.available;
  std::string message="fit: short by "+std::to_string(shortfall/mib+(shortfall%mib!=0))+
                      " MiB at the requested context and reserve";
  if (r.parallel>1) message+="; disk-backed experts require --parallel 1";
  else if (r.slots) message+="; explicit --expert-cache-max-slots retained";
  return failure(std::move(message),ErrorCode::unsupported);
}
}
