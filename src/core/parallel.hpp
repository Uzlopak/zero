#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <functional>

namespace zero {
// Runs fn(first,last) over [0,count), split into runs of at least `grain` across the CPU's threads; a
// range too short to split runs on the caller. Returns the failure of the lowest run that had one.
// A nonzero worker limit caps concurrency without changing the range boundaries.
[[nodiscard]] Status parallel_ranges(size_t count, size_t grain, const std::function<Status(size_t,size_t)>& fn,
                                     size_t max_workers=0);
}
