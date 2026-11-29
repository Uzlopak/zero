float boundary_source(uint s,uint c) {
    if (s+1u==SOURCES) return current[c];
    if (s==0u) return x0[c];
    if (s==1u) return x1[c];
    if (s==2u) return x2[c];
    return x3[c];
}
float boundary_projection(uint s,float inv) {
    float sum=0.0;
    [[dont_unroll]] for (uint q=gl_SubgroupInvocationID;q<WIDTH/4u;q+=16u) {
        precise vec4 value=vec4(boundary_source(s,4u*q),boundary_source(s,4u*q+1u),
            boundary_source(s,4u*q+2u),boundary_source(s,4u*q+3u))*inv;
        sum+=dot(value,query[q]);
    }
    return subgroupAdd(sum);
}
float boundary_inv(float squares) {
    squares=subgroupAdd(squares);
    if (gl_SubgroupID<8u && gl_SubgroupInvocationID==0u) partial[gl_SubgroupID]=squares;
    barrier();
    float total=0.0;
    for (uint i=0u;i<8u;++i) total+=partial[i];
    return inversesqrt(total/float(WIDTH)+p[1]);
}
void boundary_stage() {
    uint tid=gl_LocalInvocationIndex;
    if (tid<128u) {
        [[dont_unroll]] for (uint c=tid;c<WIDTH;c+=128u) {
            float sum=0.0;
            [[dont_unroll]] for (uint tap=0u;tap<TAPS;++tap) {
                uint lag=TAPS-1u-tap;
                float v=lag==0u?projected[c]:lag>step.x?0.0:
                    history[((step.x-lag)%uint(p[3]))*WIDTH+c];
                sum=fma(v,p[8u+WIDTH+c*TAPS+tap],sum);
            }
            precise float conv=(projected[c]+sum)*inversesqrt(float(TAPS+1u));
            precise float value=conv;
            if (ADD_RESIDUAL) value=residual[c]+conv;
            current[c]=value;
        }
    }
    barrier();
    // Only the first128 lanes compute the original eight RMS chains; all
    // 1024 lanes participate in execution barriers before routing begins.
    [[dont_unroll]] for (uint s=0u;s<SOURCES;++s) {
        float squares=0.0;
        if (tid<128u) {
            [[dont_unroll]] for (uint c=tid;c<WIDTH;c+=128u) {
                float v=boundary_source(s,c);
                squares=fma(v,v,squares);
            }
        }
        float sum=subgroupAdd(squares);
        if (gl_SubgroupID<8u && gl_SubgroupInvocationID==0u)
            source_partial[s][gl_SubgroupID]=sum;
    }
    barrier();
    if (gl_SubgroupID<SOURCES) {
        uint s=gl_SubgroupID;
        float total=0.0;
        for (uint group=0u;group<8u;++group) total+=source_partial[s][group];
        float inv=inversesqrt(total/float(WIDTH)+p[0]);
        float value=boundary_projection(s,inv);
        if (gl_SubgroupInvocationID==0u) { inverse[s]=inv; score[s]=value; }
    }
    barrier();
    if (tid==0u) {
        float peak=score[0];
        for (uint s=1u;s<SOURCES;++s) peak=max(peak,score[s]);
        float sum=0.0, scale=inversesqrt(float(WIDTH));
        [[dont_unroll]] for (uint s=0u;s<SOURCES;++s) {
            probability[s]=exp((score[s]-peak)*scale);
            sum+=probability[s];
        }
        for (uint s=0u;s<SOURCES;++s) probability[s]/=sum;
    }
    barrier();
    float squares=0.0;
    if (tid<128u) {
        [[dont_unroll]] for (uint c=tid;c<WIDTH;c+=128u) {
            float value=0.0;
            [[dont_unroll]] for (uint s=0u;s<SOURCES;++s) {
                precise float v=boundary_source(s,c)*inverse[s];
                value=fma(v,probability[s],value);
            }
            scratch[c]=value;
            squares=fma(value,value,squares);
        }
    }
    float inv=boundary_inv(squares);
    if (tid<128u) {
        [[dont_unroll]] for (uint c=tid;c<WIDTH;c+=128u) {
            float value=scratch[c]; value*=p[8u+c];
            float normalized=value*inv;
            scratch[c]=normalized; mixed[c]=normalized;
            residual_out[c]=current[c];
            history[(step.x%uint(p[3]))*WIDTH+c]=projected[c];
        }
    }
    // The route consumers share this workgroup: publish normalized SLM values
    // locally, then normal KernelBatch dependencies publish final SSBO outputs.
    barrier();
}
