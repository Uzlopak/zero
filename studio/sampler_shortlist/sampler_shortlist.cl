// Each lane owns a disjoint strided group of logits. Its maximum certifies
// one distinct candidate. The kth group maximum is a lower bound on the kth
// logit, even if a single group contains all of the actual winners.
static uint ordered(float x) {
    uint bits=x==0 ? 0u : as_uint(x);
    return bits ^ ((bits>>31) ? 0xffffffffu : 0x80000000u);
}
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(256,1,1)))
__kernel void sampler_shortlist(__global float *scores, __global const uint *settings,
                                __global const float *bias, uint vocab, uint offset) {
    uint lane=get_local_id(0), k=settings[offset];
    float cutoff=as_float(settings[offset+1]);
    bool biased=!offset && settings[2];
    if (!k && !isfinite(cutoff) && !biased) return;
    scores+=(size_t)get_group_id(0)*vocab;
    __local float maxima[256], threshold, values[256];
    __local uint ids[256], count, bins[256], prefix, mask, rank;
    float best=-INFINITY;
    for (uint i=lane;i<vocab;i+=256) {
        float x=scores[i];
        if (biased) scores[i]=x+=bias[i];
        best=fmax(best,x);
    }
    maxima[lane]=best;
    if (!lane) {threshold=-INFINITY;count=0;}
    barrier(CLK_LOCAL_MEM_FENCE | CLK_GLOBAL_MEM_FENCE);
    float maximum=best;
    uint greater=0;
    for (uint j=0;j<256;++j) {
        float x=maxima[j];
        greater+=x>best || (x==best && j<lane);
        maximum=fmax(maximum,x);
    }
    if (greater+1==k) threshold=best;
    barrier(CLK_LOCAL_MEM_FENCE);
    float minimum=maximum+cutoff;
    if (!k || k>=vocab) {
        for (uint i=lane;i<vocab;i+=256) if (scores[i]<minimum) scores[i]=-INFINITY;
        return;
    }
    if (k<=256) {
        float bound=fmax(minimum,threshold);
        for (uint i=lane;i<vocab;i+=256) {
            float x=scores[i];
            if (isfinite(x) && x>=bound) {
                uint index=atomic_inc(&count);
                if (index<256) {values[index]=x;ids[index]=i;}
            }
        }
        barrier(CLK_LOCAL_MEM_FENCE);
        // Rank by the original score and ID, independent of the order in
        // which lanes appended candidates. No probability sums are involved.
        if (count<=256) {
            bool keep=false;
            uint id=0;
            if (lane<count) {
                float x=values[lane];
                id=ids[lane];
                uint prior=0;
                for (uint j=0;j<count;++j)
                    prior+=values[j]>x || (values[j]==x && ids[j]<id);
                keep=prior<k;
            }
            for (uint i=lane;i<vocab;i+=256) scores[i]=-INFINITY;
            barrier(CLK_GLOBAL_MEM_FENCE);
            if (keep) scores[id]=values[lane];
            return;
        }
    }

    // Large k or crowded bins require a full exact radix selection.
    uint width=(vocab+255)/256, begin=lane*width, end=min(begin+width,vocab);
    if (!lane) {prefix=mask=0;rank=k;}
    barrier(CLK_LOCAL_MEM_FENCE);
    bool keep_bin=false;
    for (int shift=24;shift>=0;shift-=8) {
        bins[lane]=0;
        barrier(CLK_LOCAL_MEM_FENCE);
        for (uint i=lane;i<vocab;i+=256) {
            uint key=ordered(scores[i]);
            if ((key&mask)==prefix) atomic_inc(bins+((key>>shift)&255));
        }
        barrier(CLK_LOCAL_MEM_FENCE);
        if (!lane) {
            uint bin=255;
            while (bin && rank>bins[bin]) {rank-=bins[bin];--bin;}
            prefix|=bin<<shift;
            mask|=255u<<shift;
        }
        barrier(CLK_LOCAL_MEM_FENCE);
        // Once the whole crossing bin survives, its lower edge is an
        // exact cutoff. No lower digits or per-ID tie prefix are needed.
        keep_bin=rank==bins[(prefix>>shift)&255];
        barrier(CLK_LOCAL_MEM_FENCE);
        if (keep_bin) break;
    }
    if (keep_bin) {
        for (uint i=lane;i<vocab;i+=256) {
            float x=scores[i];
            if (ordered(x)<prefix || x<minimum) scores[i]=-INFINITY;
        }
        return;
    }
    uint tied=0;
    for (uint i=begin;i<end;++i) tied+=ordered(scores[i])==prefix;
    bins[lane]=tied;
    barrier(CLK_LOCAL_MEM_FENCE);
    if (!lane) {
        uint total=0;
        for (uint i=0;i<256;++i) {uint n=bins[i];bins[i]=total;total+=n;}
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    uint earlier=bins[lane];
    for (uint i=begin;i<end;++i) {
        uint key=ordered(scores[i]);
        if (scores[i]<minimum || key<prefix || (key==prefix && earlier++>=rank)) scores[i]=-INFINITY;
    }
    return;
}
