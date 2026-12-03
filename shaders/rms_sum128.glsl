// Logical lane i accumulates channels i + 128*j. Adjacent SIMD8 subgroups
// finish each original 16-channel sum before the eight sums are added in order.
#ifndef rms_partial
shared float rms_partial[16];
#endif
float rms_sum128(float squares) {
    float sum = subgroupAdd(squares);
    if (subgroupElect() && gl_SubgroupID < 16u) rms_partial[gl_SubgroupID] = sum;
    barrier();
    float total = 0.0;
    for (uint s=0u; s<8u; ++s) total += rms_partial[2u*s]+rms_partial[2u*s+1u];
    return total;
}
