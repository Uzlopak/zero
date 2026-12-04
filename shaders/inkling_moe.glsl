#ifndef ZERO_INKLING_MOE_GLSL
#define ZERO_INKLING_MOE_GLSL

#ifdef INKLING_MOE_NATIVE8
const uint MOE_LANES = 8u;
#else
const uint MOE_LANES = 16u;
#endif

struct MoeRoute {
    uint expert;
    float weight;
};

float moe_sigmoid(float x) {
    float exponential = exp(-abs(x));
    return (x < 0.0 ? exponential : 1.0) / (1.0 + exponential);
}

float moe_route_denominator(float selected_probability_sum) {
    // Inkling Gate.forward adds an FP32 epsilon to the selected sigmoid sum.
    // Selection bias does not enter this sum; a binary16 floor changes weights.
    return selected_probability_sum + 1e-20;
}

#ifdef INKLING_MOE_PROJECTION
#include "q8_dequant.glsl"

// The host places the Q8_0 flag above the descriptor's experts-per-shard count.
layout(constant_id = SPEC_ID_WEIGHT_FORMAT) const uint PROJECTION_FORMAT = 0u;
const bool Q8 = (PROJECTION_FORMAT & INKLING_MOE_Q8_FORMAT) != 0u;
const bool PACKED = (PROJECTION_FORMAT & INKLING_MOE_PACKED) != 0u;
const bool FALLBACK = (PROJECTION_FORMAT & INKLING_MOE_FALLBACK) != 0u;
const uint EXPERTS_PER_SHARD = PROJECTION_FORMAT & 0x1fffffffu;
const uint K64_WORDS = Q8 ? 17u : 9u;
const uint INPUT_QUAD_DISTANCE = Q8 ? 1u : 2u;

layout(std430, binding = 1) readonly buffer Weight0 { uint words0[]; };
layout(std430, binding = 2) readonly buffer Weight1 { uint words1[]; };
layout(std430, binding = 3) readonly buffer Weight2 { uint words2[]; };
layout(std430, binding = 4) readonly buffer Weight3 { uint words3[]; };

uint moe_word(uint shard, uint index) {
    if (shard == 0u) return words0[index];
    if (shard == 1u) return words1[index];
    if (shard == 2u) return words2[index];
    return words3[index];
}

float nvfp4_scale(uint encoded) {
    // This is half the UE4M3 value because the FP4 table gives twice E2M1.
    if (encoded == 0x7fu) return 0.0;
    uint exponent = (encoded >> 3u) & 15u;
    uint mantissa = encoded & 7u;
    return exponent == 0u ? float(mantissa) * (1.0 / 1024.0)
                          : uintBitsToFloat(((exponent + 119u) << 23u) | (mantissa << 20u));
}

vec4 nvfp4_values(uvec4 nibbles) {
    const uint magnitudes = 0xc8643210u;
    vec4 magnitude = vec4((uvec4(magnitudes) >> ((nibbles & 7u) * 4u)) & 15u);
    return mix(magnitude, -magnitude, greaterThanEqual(nibbles, uvec4(8u)));
}

vec2 nvfp4_dot_panel(uint shard, uint row, uint panel, vec4 front, vec4 back) {
    // NVFP4 K64 blocks have four UE4M3 bytes followed by 32 FP4 bytes.
    // row and block use 32-bit word indices. Each lane handles four bytes
    // within a K16 group. Their low and high nibbles are columns j and j+8.
    uint block = row + 9u * (panel / 8u);
    uint word_in_block = panel & 7u;
    uint header = moe_word(shard, block);
    uint packed = moe_word(shard, block + 1u + word_in_block);
    const uvec4 byte_shifts = uvec4(0, 8, 16, 24);
    vec4 lo = nvfp4_values((uvec4(packed) >> byte_shifts) & 15u);
    vec4 hi = nvfp4_values((uvec4(packed) >> (byte_shifts + 4u)) & 15u);
    uint encoded = (header >> ((word_in_block / 2u) * 8u)) & 255u;
    return vec2(dot(front, lo) + dot(back, hi), nvfp4_scale(encoded));
}

vec2 q8_dot_pair(uint shard, uint row, uint panel, vec4 front, vec4 back) {
    // Each repacked K64 pair starts with two binary16 scales, followed by
    // 16 aligned INT8 words. A lane consumes two words from one K32 block.
    uint block = row + 17u * (panel / 8u);
    uint word = block + 1u + (panel & 7u) * 2u;
    float dot_product = q8_dot_word(moe_word(shard, word), front) +
                        q8_dot_word(moe_word(shard, word + 1u), back);
    return vec2(dot_product, q8_block_scale(moe_word(shard, block), panel / 4u));
}

vec2 packed_dot(uint shard, uint row_tile, uint col, uint panel, vec4 front, vec4 back) {
    if (Q8) {
        // The shared Q8 tile ABI stores eight scale pairs before four K16
        // panels. Indices are uint words; a SIMD16 lane consumes two INT8
        // words from its original K8 panel, retaining the direct FMA order.
        uint block=(row_tile+panel/8u)*INKLING_MOE_Q8_TILE_WORDS;
        uint word=block+8u+((panel&7u)/2u)*32u+col*4u+(panel&1u)*2u;
        float value=q8_dot_word(moe_word(shard,word),front)+q8_dot_word(moe_word(shard,word+1u),back);
        return vec2(value,q8_block_scale(moe_word(shard,block+col),panel/4u));
    }
    const uint block = (row_tile + panel / 8u) * 72u;
    const uint sub = panel & 7u;
    const uint offset = block + 8u + (sub >> 1u) * 16u + col * 2u;
    const uint shift = (sub & 1u) * 16u;
    const uvec4 nibble = uvec4(0,4,8,12);
    vec4 lo = nvfp4_values((uvec4(moe_word(shard,offset) >> shift) >> nibble) & 15u);
    vec4 hi = nvfp4_values((uvec4(moe_word(shard,offset+1u) >> shift) >> nibble) & 15u);
    uint scale = (moe_word(shard,block+col) >> (sub / 2u * 8u)) & 255u;
    return vec2(dot(front,lo) + dot(back,hi),nvfp4_scale(scale));
}

vec4 packed_gemv_fp4(uint packed) {
    // Expand four E2M1 nibbles into bytes. Bias exact binary16 encodings
    // of the doubled magnitudes, then widen the two packed pairs to FP32.
    packed &= 0xffffu;
    uint nibbles = (packed | (packed << 8u)) & 0x00ff00ffu;
    nibbles = (nibbles | (nibbles << 4u)) & 0x0f0f0f0fu;
    uint magnitude = nibbles & 0x07070707u;
    uint nonzero = (magnitude + 0x07070707u) & 0x08080808u;
    uint normal = (magnitude + 0x06060606u) & 0x08080808u;
    uint biased = magnitude + ((nonzero * 29u + normal) >> 3u);
    uint half_bits = (biased << 1u) | ((nibbles & 0x08080808u) << 4u);
    uint lo = ((half_bits << 8u) & 0x0000ff00u) | ((half_bits << 16u) & 0xff000000u);
    uint hi = ((half_bits >> 8u) & 0x0000ff00u) | (half_bits & 0xff000000u);
    return vec4(unpackHalf2x16(lo), unpackHalf2x16(hi));
}

vec2 moe_dot_panel(uint shard, uint row, uint panel, vec4 front, vec4 back) {
    if (Q8) return q8_dot_pair(shard, row, panel, front, back);
    return nvfp4_dot_panel(shard, row, panel, front, back);
}

uint moe_input_quad(uint panel) {
    return Q8 ? 2u * panel : 4u * (panel / 2u) + (panel & 1u);
}
#endif

#endif
