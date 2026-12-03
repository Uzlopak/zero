vec2 decode_e2m1_pair(uint packed) {
    // Bits 0..3 and 16..19 hold matching coefficients from the two K8 chains.
    // Move each sign, exponent and mantissa into binary16. Widening then
    // multiplying by 2^15 gives twice E2M1, including subnormals and -0.
    uint magnitude = (packed << 9u) & 0x0e000e00u;
    uint sign = (packed << 12u) & 0x80008000u;
    return unpackHalf2x16(magnitude | sign) * 32768.0;
}

float decode_ue4m3_half_scale(uint encoded) {
    // The seven magnitude bits occupy the same FP16 fields after a 7-bit
    // shift. The bias adjustment of 2^7 supplies half the UE4M3 scale.
    return encoded == 0x7fu ? 0.0 : 128.0 * unpackHalf2x16((encoded & 127u) << 7u).x;
}

vec2 dot_k16_pair(vec4 front_lo, vec4 front_hi, vec4 back_lo, vec4 back_hi, uvec2 bits) {
    // Each physical SIMD8 lane owns both K8 dots for one column. Decode each
    // coefficient pair together and retain the original FP32 FMA order in both.
    vec2 v = vec2(back_lo.w, back_hi.w) * decode_e2m1_pair(bits.y >> 12u);
    v = fma(vec2(back_lo.z, back_hi.z), decode_e2m1_pair(bits.y >> 8u), v);
    v = fma(vec2(back_lo.y, back_hi.y), decode_e2m1_pair(bits.y >> 4u), v);
    v = fma(vec2(back_lo.x, back_hi.x), decode_e2m1_pair(bits.y), v);
    v = fma(vec2(front_lo.w, front_hi.w), decode_e2m1_pair(bits.x >> 12u), v);
    v = fma(vec2(front_lo.z, front_hi.z), decode_e2m1_pair(bits.x >> 8u), v);
    v = fma(vec2(front_lo.y, front_hi.y), decode_e2m1_pair(bits.x >> 4u), v);
    return fma(vec2(front_lo.x, front_hi.x), decode_e2m1_pair(bits.x), v);
}
