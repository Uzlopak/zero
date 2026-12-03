#ifndef ZERO_INKLING_MOE_DECODE_TILE_GLSL
#define ZERO_INKLING_MOE_DECODE_TILE_GLSL
#include "inkling_packed_dot.glsl"

// Each K64 tile begins with eight scale words, one per output column.
// In each K16 panel physical SIMD8 lane l reads column l, so the lanes
// cover 64 contiguous payload bytes for NVFP4 or 128 for Q8_0.
layout(std430, binding=1) readonly buffer Fp4Panels { uvec2 fp4_panels[]; };
layout(std430, binding=1) readonly buffer Q8Panels { uvec4 q8_panels[]; };
const uint TILE_WORDS = Q8 ? INKLING_MOE_Q8_TILE_WORDS : 72u;
const uint COLUMN_WORDS = Q8 ? 4u : 2u;

float tile_scale(uint scales, uint panel) {
    if (Q8) return q8_block_scale(scales, panel / 2u);
    return decode_ue4m3_half_scale((scales >> (panel * 8u)) & 255u);
}

vec2 tile_dot(uint payload, vec4 a, vec4 b, vec4 c, vec4 d) {
    if (Q8) {
        uvec4 bits = q8_panels[payload];
        return vec2(q8_dot_word(bits.x, a) + q8_dot_word(bits.y, b),
                    q8_dot_word(bits.z, c) + q8_dot_word(bits.w, d));
    }
    return dot_k16_pair(a, b, c, d, fp4_panels[payload]);
}
#endif
