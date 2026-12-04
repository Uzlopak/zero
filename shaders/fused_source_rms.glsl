#ifndef ZERO_FUSED_SOURCE_RMS_GLSL
#define ZERO_FUSED_SOURCE_RMS_GLSL
// An includer whose workgroups differ in depth names the live source count.
#ifndef SOURCE_COUNT
#define SOURCE_COUNT SOURCES
#endif
#ifdef SOURCE_RMS_SIMD8
const uint RMS_GROUPS = 16u;
#else
const uint RMS_GROUPS = 8u;
#endif
shared float source_partials[SOURCES][RMS_GROUPS];

// The first RMS_GROUPS subgroups own the strided RMS chains. Distinct per-source
// slots remove the per-source barriers: publish once after every partial is
// written, then let one subgroup finish each source and its query projection.
void source_rms_prepare() {
    // Only the first RMS_GROUPS subgroups own reduction lanes. Wider
    // workgroups keep that tree; their other subgroups just join the barrier.
    if (gl_SubgroupID < RMS_GROUPS) [[dont_unroll]] for (uint s = 0u; s < SOURCE_COUNT; ++s) {
        float squares = 0.0;
        [[dont_unroll]] for (uint i = gl_LocalInvocationIndex; i < WIDTH; i += RMS_GROUPS*gl_SubgroupSize) {
            float v = source(s,i);
            squares = fma(v,v,squares);
        }
        float sum = subgroupAdd(squares);
        if (subgroupElect()) source_partials[s][gl_SubgroupID] = sum;
    }
    barrier();
}
float source_rms_finish(uint s, float epsilon) {
    float total = 0.0;
    for (uint group = 0u; group < 8u; ++group) {
#ifdef SOURCE_RMS_SIMD8
        // Adjacent physical SIMD8 partials form the original 16-channel sum.
        total += source_partials[s][2u*group]+source_partials[s][2u*group+1u];
#else
        total += source_partials[s][group];
#endif
    }
    return inversesqrt(total/float(WIDTH)+epsilon);
}

#endif
