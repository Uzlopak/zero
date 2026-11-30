// Q4_K is a 144-byte little-endian block: d/dmin, twelve packed scale/min
// bytes, then 128 packed bytes. The helpers use byte offsets so callers can use
// either a byte-addressed fixture or a uint SSBO without unaligned accesses.
uint q4k_byte(const uint words[36], uint byte_offset) {
    uint word = words[byte_offset >> 2u];
    return (word >> ((byte_offset & 3u) * 8u)) & 0xffu;
}

uint q4k_scale(const uint words[36], uint group) {
    uint s = q4k_byte(words, 4u + group);
    if (group < 4u) return s & 63u;
    return (s & 15u) | ((q4k_byte(words, 4u + group - 4u) >> 6u) << 4u);
}

uint q4k_minimum(const uint words[36], uint group) {
    uint s = q4k_byte(words, 4u + group);
    if (group < 4u) return q4k_byte(words, 8u + group) & 63u;
    return (s >> 4u) | ((q4k_byte(words, 4u + group - 4u) >> 6u) << 4u);
}

uint q4k_nibble(const uint words[36], uint index) {
    uint group = index >> 5u;
    uint in_group = index & 31u;
    uint packed = q4k_byte(words, 16u + (group >> 1u) * 32u + in_group);
    return ((group & 1u) == 0u) ? (packed & 15u) : (packed >> 4u);
}

uint q4k_meta_byte(uint w1, uint w2, uint w3, uint index) {
    return index < 4u ? (w1 >> (index * 8u)) & 255u :
           index < 8u ? (w2 >> ((index - 4u) * 8u)) & 255u :
                        (w3 >> ((index - 8u) * 8u)) & 255u;
}

uint q4k_scale_packed(uint w1, uint w2, uint w3, uint group) {
    uint s = q4k_meta_byte(w1, w2, w3, group < 4u ? group : group + 4u);
    return group < 4u ? s & 63u : (s & 15u) | ((q4k_meta_byte(w1, w2, w3, group - 4u) >> 6u) << 4u);
}

uint q4k_minimum_packed(uint w1, uint w2, uint w3, uint group) {
    uint s = q4k_meta_byte(w1, w2, w3, group < 4u ? 4u + group : group + 4u);
    return group < 4u ? s & 63u :
                        (s >> 4u) | ((q4k_meta_byte(w1, w2, w3, group) >> 6u) << 4u);
}

// Zero-copy pair decode within a 32-value Q4_K group. The caller supplies four metadata
// words and the two packed qs words addressed from its SSBO; no 36-word block
// is copied into registers. The logical index selects i0=lane and i1=lane+16;
// it is independent of the executing subgroup width.
void q4k_group_pair(uint w0, uint w1, uint w2, uint w3,
                     uint qs_lo, uint qs_hi, uint group, uint lane,
                     out float value0, out float value1) {
    vec2 dm = unpackHalf2x16(w0);
    float eff_scale = dm.x * float(q4k_scale_packed(w1, w2, w3, group));
    float eff_min = -dm.y * float(q4k_minimum_packed(w1, w2, w3, group));
    uint shift = (lane & 3u) * 8u;
    uint b0 = (qs_lo >> shift) & 255u;
    uint b1 = (qs_hi >> shift) & 255u;
    uint q0 = (group & 1u) == 0u ? b0 & 15u : b0 >> 4u;
    uint q1 = (group & 1u) == 0u ? b1 & 15u : b1 >> 4u;
    value0 = fma(float(q0), eff_scale, eff_min);
    value1 = fma(float(q1), eff_scale, eff_min);
}

void q4k_group_pair_uvec4(uint w0, uint w1, uint w2, uint w3,
                           uvec4 qs_lo, uvec4 qs_hi, uint group, uint lane,
                           out float value0, out float value1) {
    q4k_group_pair(w0, w1, w2, w3, qs_lo[lane >> 2u], qs_hi[lane >> 2u],
                    group, lane, value0, value1);
}

float q4k_dequant(const uint words[36], uint index) {
    // Group offsets are 32 values, while qs selects a nibble within a
    // 32-byte pair.  Hoist d*scale and -dmin*min before the inner K loop.
    uint group = index >> 5u;
    float d = unpackHalf2x16(words[0]).x;
    float dmin = unpackHalf2x16(words[0]).y;
    float eff_scale = d * float(q4k_scale(words, group));
    float eff_min = -dmin * float(q4k_minimum(words, group));
    return fma(float(q4k_nibble(words, index)), eff_scale, eff_min);
}
