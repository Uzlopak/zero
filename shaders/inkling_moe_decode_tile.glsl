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
#ifdef INKLING_MOE_DIRECT_INPUT
// Physical SIMD8 lane l reads column l. Each subgroup owns one pair of
// adjacent logical K chains, retaining both FMAs until their final add.
float project_k_pair(uint tile, uint pair, uint k, uint input_base) {
    uint panel = pair * 2u;
    uint lane = gl_SubgroupInvocationID;
    uint header = (tile + panel / 8u) * TILE_WORDS;
    uint k16 = panel % 8u / 2u;
    uint payload = (header + 8u) / COLUMN_WORDS + k16 * 8u + lane;
    uint quad = input_base + 2u * panel;
    vec2 sum = vec2(0.0);
    [[dont_unroll]] for (uint p = panel; p < k / 8u; p += 16u) {
        vec2 product = tile_dot(payload, INKLING_MOE_DIRECT_INPUT[quad],
            INKLING_MOE_DIRECT_INPUT[quad+1u], INKLING_MOE_DIRECT_INPUT[quad+2u],
            INKLING_MOE_DIRECT_INPUT[quad+3u]);
        sum = fma(product, vec2(tile_scale(words0[header + lane], k16)), sum);
        header += 2u * TILE_WORDS;
        payload += 2u * TILE_WORDS / COLUMN_WORDS;
        quad += 32u;
    }
    precise float pair_sum = sum.x + sum.y;
    return pair_sum;
}
#endif
#endif
