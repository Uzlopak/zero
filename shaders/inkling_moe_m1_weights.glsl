MatB weight_tile(uint tile, uint panel, uint column, out float weight_scale) {
    weight_scale=1.0;
    uint block = (tile * (K / 64u) + panel / 4u) * 36u;
    uint subpanel = panel & 3u;
    // Both SSBO views alias binding 1. Header indices are uint32 words;
    // payload indices below remain uvec2 pairs. Lane l loads header word l.
    uint header = weight_words[2u*block + column];
    uint encoded = (header >> (8u * subpanel)) & 255u;
    // Embedding E2M1 in binary16 biases each coefficient by 2^-14.
    // The UE4M3 bit fields have a 2^-8 bias in binary16. Undo both in
    // FP32 before narrowing the exact scaled coefficient to the DPAS type.
    float scale = encoded == 0x7fu ? 0.0 :
        unpackHalf2x16((encoded & 127u) << 7u).x * 4194304.0;
#ifdef INKLING_MOE_M1_POST_SCALE
    // DPAS on the measured target flushes binary16 subnormal operands.
    // E2M1 * 2^-10 keeps even +/-0.5 normal; undo that bias after K16.
    weight_scale=scale*(1.0/16.0);
#endif
    uvec2 packed = weight_pairs[block + 4u + subpanel * 8u + column];
    MatB b;
    // Physical SIMD8 lane l owns column l. Each nibble pair supplies K
    // positions four apart within one of the two eight-coefficient words.
    [[unroll]] for (uint word = 0u; word < 2u; ++word) {
        [[unroll]] for (uint n = 0u; n < 4u; ++n) {
            uint pair = packed[word] >> (4u * n);
            uint bits = ((pair << 9u) & 0x0e000e00u) | ((pair << 12u) & 0x80008000u);
#ifdef INKLING_MOE_M1_POST_SCALE
            const uint magnitudes=0xfedcba80u;
            uint first=(magnitudes>>(4u*(pair&7u)))&15u;
            uint second=(magnitudes>>(4u*((pair>>16u)&7u)))&15u;
            bits=(first<<9u)|(second<<25u)|((pair<<12u)&0x80008000u);
            f16vec2 w = unpackFloat2x16(bits);
#else
            f16vec2 w = f16vec2(unpackHalf2x16(bits) * scale);
#endif
            b[8u * word + n] = w.x;
            b[8u * word + n + 4u] = w.y;
        }
    }
    return b;
}
