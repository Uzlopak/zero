#ifndef ZERO_FUSED_SOURCE_RMS_GLSL
#define ZERO_FUSED_SOURCE_RMS_GLSL
// An includer whose workgroups differ in depth names the live source count.
#ifndef SOURCE_COUNT
#define SOURCE_COUNT SOURCES
#endif
shared float source_partials[SOURCES][8];

// All eight subgroups retain the old strided-128 RMS work. Distinct per-source
// slots remove the per-source barriers: publish once after every partial is
// written, then let one subgroup finish each source and its query projection.
void source_rms_prepare() {
    // Only the first eight subgroups own the 128 logical reduction lanes. Wider
    // workgroups keep that tree; their other subgroups just join the barrier.
    if (gl_SubgroupID < 8u) [[dont_unroll]] for (uint s = 0u; s < SOURCE_COUNT; ++s) {
        float squares = 0.0;
        [[dont_unroll]] for (uint i = gl_LocalInvocationIndex; i < WIDTH; i += 128u) {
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
    for (uint group = 0u; group < 8u; ++group) total += source_partials[s][group];
    return inversesqrt(total/float(WIDTH)+epsilon);
}

#endif
