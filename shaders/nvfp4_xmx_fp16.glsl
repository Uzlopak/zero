MatB nvfp4_k16_fragment(uvec2 words) {
    MatB fragment;
    // Physical SIMD8 lane l owns output column l. One raw GGUF K16 group
    // is two uint words: eight low nibbles give K0..7, high nibbles K8..15.
    // The UE4M3 group scale is retained in FP32 outside the matrix product.
    [[unroll]] for (uint k = 0u; k < 16u; ++k) {
        uint byte = (words[(k & 7u) / 4u] >> ((k & 3u) * 8u)) & 255u;
        fragment[k] = float16_t(NVFP4_E2M1_LUT[nvfp4_nibble(byte, k / 8u)]);
    }
    return fragment;
}
