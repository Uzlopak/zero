MatB weight_tile(uint tile, uint panel, uint column, out float weight_scale) {
    weight_scale=1.0;
    uint block = (tile * (K / 64u) + panel / 4u) * 36u;
    uint subpanel = panel & 3u;
    uint header = weight_pairs[block + column / 2u][column & 1u];
    uint encoded = (header >> (8u * subpanel)) & 255u;
    // Embedding E2M1 in binary16 biases each coefficient by 2^-14.
    // The UE4M3 bit fields have a 2^-8 bias in binary16. Undo both in
    // FP32 before narrowing the exact scaled coefficient to the DPAS type.
    float scale = encoded == 0x7fu ? 0.0 :
        unpackHalf2x16((encoded & 127u) << 7u).x * 4194304.0;
    uvec2 packed = weight_pairs[block + 4u + subpanel * 8u + column];
    MatB b;
    // Physical SIMD8 lane l owns column l. Each nibble pair supplies K
    // positions four apart within one of the two eight-coefficient words.
    [[unroll]] for (uint word = 0u; word < 2u; ++word) {
        [[unroll]] for (uint n = 0u; n < 4u; ++n) {
            uint pair = packed[word] >> (4u * n);
            uint bits = ((pair << 9u) & 0x0e000e00u) | ((pair << 12u) & 0x80008000u);
            f16vec2 w = f16vec2(unpackHalf2x16(bits) * scale);
            b[8u * word + n] = w.x;
            b[8u * word + n + 4u] = w.y;
        }
    }
    return b;
}
