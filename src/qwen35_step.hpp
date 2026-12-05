#pragma once
#include <cstdint>

namespace zero {
// Matches the Step block in qwen35_common.glsl and dense_prefill's uvec4 step.
struct Qwen35Step { uint32_t position, tokens; float epsilon, rope_base; };
}
