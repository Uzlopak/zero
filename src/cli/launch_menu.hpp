#pragma once
// The menu of bare `zero`: what keys do and what the screen shows. No terminal or model access here.
#include "cli/launch_settings.hpp"
#include "runner/fit.hpp"

namespace zero {
enum class LaunchInput { up, down, next, previous, enter, quit };
enum class LaunchAction { stay, start, leave };
// The keys in one read from the terminal. Other escape sequences are skipped whole.
[[nodiscard]] std::vector<LaunchInput> launch_inputs(std::string_view bytes);

struct LaunchMenu {
  LaunchSettings settings;
  size_t row=0;  // in settings.shown()
  [[nodiscard]] LaunchKey selected() const { return settings.shown()[row]; }
  LaunchAction press(LaunchInput);
};

// Bytes. `total` is what the plan takes; `margin` is what is left over, or what is missing.
struct LaunchMemory {
  uint64_t weights=0, experts=0, state=0, work=0, cache=0, staging=0, total=0, margin=0, reserve=0;
  bool fits=false, streamed=false;
  int64_t drafting=0, image=0;  // what each adds; shown apart from the rows above
};
[[nodiscard]] LaunchMemory launch_memory(const FitSizes&,const FitPlan&,uint64_t available,uint64_t reserve);
// `chosen` with its rows taken from `base` (neither drafting nor image input), and what image input (`image_only`
// has it, but no drafting) and then drafting add to them.
[[nodiscard]] LaunchMemory launch_split(const LaunchMemory& chosen,const LaunchMemory& image_only,const LaunchMemory& base);
// The whole screen. A non-empty `error` replaces the estimate.
[[nodiscard]] std::string launch_frame(const LaunchMenu&,const LaunchMemory&,std::string_view error,uint64_t available);
}
