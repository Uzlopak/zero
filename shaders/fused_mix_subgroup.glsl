#ifndef ZERO_FUSED_MIX_SUBGROUP_GLSL
#define ZERO_FUSED_MIX_SUBGROUP_GLSL
// One logical subgroup per workgroup owns a rank row and recomputes its producer
// locally, retaining the original rank-row grid without a cross-WG spin wait.
// Subgroup-width stripes retain strided-128 FMA chains, followed by sequential
// subgroup partial additions; the host request must match the workgroup width.
// Callers supply WIDTH/SOURCES, mix_source_scalar/quad, mix_query_quad, epsilon.
shared float mix_inverse[SOURCES], mix_scores[SOURCES], mix_probability[SOURCES];
vec4 mix_sg_normalized(uint s, uint q, float inv) {
    // Match fused_depth's normalized_source_quad boundary. Keeping precise in
    // this separate function protects only source*inv: a precise local inside
    // prepare also marks the RMS reduction/divide/epsilon add NoContraction.
    precise vec4 normalized=mix_source_quad(s,q)*inv;
    return normalized;
}
void mix_sg_prepare() {
    const uint lane=gl_SubgroupInvocationID;
    [[dont_unroll]] for (uint s=0u;s<SOURCES;++s) {
        float total=0.0;
        [[dont_unroll]] for (uint group=0u;group<128u/gl_SubgroupSize;++group) {
            float squares=0.0;
            [[dont_unroll]] for (uint c=group*gl_SubgroupSize+lane;c<WIDTH;c+=128u) {
                float value=mix_source_scalar(s,c);
                squares=fma(value,value,squares);
            }
            total+=subgroupAdd(squares);
        }
        float inv=inversesqrt(total/float(WIDTH)+mix_epsilon());
        float score=0.0;
        [[dont_unroll]] for (uint q=lane;q<WIDTH/4u;q+=gl_SubgroupSize) {
            vec4 normalized=mix_sg_normalized(s,q,inv);
            score+=dot(normalized,mix_query_quad(q));
        }
        score=subgroupAdd(score);
        if (lane==0u) { mix_inverse[s]=inv; mix_scores[s]=score; }
    }
    if (lane==0u) {
        float peak=mix_scores[0];
        for (uint s=1u;s<SOURCES;++s) peak=max(peak,mix_scores[s]);
        float sum=0.0, scale=inversesqrt(float(WIDTH));
        [[dont_unroll]] for (uint s=0u;s<SOURCES;++s) {
            mix_probability[s]=exp((mix_scores[s]-peak)*scale);
            sum+=mix_probability[s];
        }
        for (uint s=0u;s<SOURCES;++s) mix_probability[s]/=sum;
    }
    // Exactly one subgroup participates; publish coefficients to its lanes.
    memoryBarrierShared();
    barrier();
}
vec4 mix_sg_quad(uint q) {
    vec4 value=vec4(0.0);
    [[dont_unroll]] for (uint s=0u;s<SOURCES;++s) {
        vec4 normalized=mix_sg_normalized(s,q,mix_inverse[s]);
        value=fma(normalized,vec4(mix_probability[s]),value);
    }
    return value;
}
#endif
