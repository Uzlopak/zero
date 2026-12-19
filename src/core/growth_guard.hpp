#pragma once
#include "core/status.hpp"

namespace zero {
// One exclusive sequence owner. Joint dispatches use the destination's
// guard even when a different request owns the scheduler turn.
struct GrowthGuard {
  virtual ~GrowthGuard()=default;
  [[nodiscard]] virtual Status resize(size_t bytes)=0;
  [[nodiscard]] virtual Status consume(size_t bytes)=0;
  virtual size_t remaining() const=0;
  virtual size_t protected_bytes() const=0;
  size_t end=0,boundary=0,window=1,drafts=0;
};
}
