#pragma once
#include <cstdint>

namespace zero {
// Matches the Step block in qwen35_common.glsl and dense_prefill's uvec4 step.
struct Qwen35Step { uint32_t position, tokens; float epsilon, rope_base; };
}
namespace zero {
// Matches the State block of qwen35_draft_gate.comp. The host sets the limits;
// the GPU keeps the drafts kept so far and each proposal's probability.
struct Qwen35DraftGate { uint32_t count, stopped; float p_min; uint32_t n_min; float probability[8]; };
}
