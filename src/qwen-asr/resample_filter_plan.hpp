#pragma once
#include "core/status.hpp"
#include <array>

namespace zero::asr {
struct ResampleFilterPlan { std::array<float,2048> time; uint32_t taps, preload; };
// Initial fixed-rate filter planner probe; it does not yet cover the full rate range.
[[nodiscard]] Result<ResampleFilterPlan> resample_filter_plan(uint32_t rate);
}
