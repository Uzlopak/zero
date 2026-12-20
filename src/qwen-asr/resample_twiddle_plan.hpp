#pragma once
#include <array>
namespace zero::asr {
struct ResampleTwiddlePlan { std::array<float,1536> finalization; std::array<float,512> butterfly; };
// Initial 2,048-point PFFFT setup probe; other transform sizes are not yet covered.
[[nodiscard]] ResampleTwiddlePlan resample_twiddle_plan_2048();
}
