#pragma once
#include <cstddef>

namespace zero {
// Incremental committed pages above the slot's starting footprint. The
// prompt and speculative lookahead are included in both exclusive ends.
struct GrowthTrace {
  struct Window { size_t end=0,bytes=0,peak=0; };
  size_t committed=0,shared_rows=0,peak=0,failures=0;
  Window step,window;
  size_t admitted=0,renewals=0,consumed=0,unused=0;
};
}
