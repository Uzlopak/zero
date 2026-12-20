#pragma once
#include "core/status.hpp"
#include <array>
namespace zero::asr {
struct ResamplePolyPlan { std::array<float,1920> coefficients; uint32_t taps, phases, preload; };
// Initial exact 44.1 kHz PFFFT-polyphase setup probe.
[[nodiscard]] Result<ResamplePolyPlan> resample_poly_plan_44100();
}
