// Invocation i accumulates channels i + 128*j. Sixteen physical SIMD8
// subgroup sums are then added in order, without a wider logical subgroup.
#ifndef rms_partial
shared float rms_partial[16];
#endif
float rms_sum128(float squares) {
    float sum = subgroupAdd(squares);
    if (subgroupElect() && gl_SubgroupID < 16u) rms_partial[gl_SubgroupID] = sum;
    barrier();
    float total = 0.0;
    for (uint s=0u; s<16u; ++s) total += rms_partial[s];
    return total;
}
