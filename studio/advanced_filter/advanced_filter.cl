// One SIMD8 workgroup of 256 work-items handles a complete row. Each dispatch
// reads a slot of the configurable chain so cached command lists stay valid.
static float reduce(__local float *scratch, uint lane, float value, int maximum) {
    scratch[lane]=value;
    barrier(CLK_LOCAL_MEM_FENCE);
    for (uint step=128;step;step>>=1) {
        if (lane<step) scratch[lane]=maximum?fmax(scratch[lane],scratch[lane+step]):scratch[lane]+scratch[lane+step];
        barrier(CLK_LOCAL_MEM_FENCE);
    }
    value=scratch[0];
    barrier(CLK_LOCAL_MEM_FENCE);
    return value;
}
static uint ordered(float x) {
    uint bits=x==0 ? 0u : as_uint(x);
    return bits ^ ((bits>>31) ? 0xffffffffu : 0x80000000u);
}
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(256,1,1)))
__kernel void advanced_filter(__global float *scores, __global const uint *settings,
                              __global const ulong *control, __global const uint *lengths,
                              uint vocab, uint rows, uint slot) {
    uint lane=get_local_id(0), row=get_group_id(0), kind=(settings[11]>>(slot*4))&15;
    scores+=(size_t)row*vocab;
    __local float scratch[256];
    __local uint bins[256], prefix, mask, rank;
    if (kind==0) {
        if (!settings[5]) return;
        lengths+=(size_t)row*vocab;
        for (uint i=lane;i<vocab;i+=256) {
            uint length=lengths[i];
            if (length<settings[7] || !isfinite(scores[i])) continue;
            float penalty=as_float(settings[5])*pow(as_float(settings[6]),(float)(length-settings[7]));
            scores[i]=fmax(-FLT_MAX,scores[i]-fmin(FLT_MAX,penalty));
        }
        return;
    }
    uint width=(vocab+255)/256, begin=lane*width, end=min(begin+width,vocab);
    if (kind==1) {
        uint k=settings[0];
        if (!k || k>=vocab) return;
        // Exact descending radix selection with lower ID breaking equal scores.
        if (!lane) {prefix=mask=0;rank=k;}
        barrier(CLK_LOCAL_MEM_FENCE);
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
            if (key<prefix || (key==prefix && earlier++>=rank)) scores[i]=-INFINITY;
        }
        return;
    }
    if (kind==2 && !isfinite(as_float(settings[1]))) return;
    if (kind==3 && as_float(settings[2])>=1.f) return;
    if (kind==4) {
        // Counter-based XTC randomness is independent of the target sampler
        // draw and invariant under rejection, replay, and joint verification.
        uint x=(uint)control[4]-(rows-row-1)+settings[9];
        x^=x>>16; x*=0x7feb352du; x^=x>>15; x*=0x846ca68bu; x^=x>>16;
        if (((x^settings[10])>>8)>=settings[4]) return;
    }
    float maxval=-INFINITY;
    for (uint i=lane;i<vocab;i+=256) maxval=fmax(maxval,scores[i]);
    maxval=reduce(scratch,lane,maxval,1);
    if (!isfinite(maxval)) return;
    if (kind==2) {
        float minimum=maxval+as_float(settings[1]);
        for (uint i=lane;i<vocab;i+=256) if (scores[i]<minimum) scores[i]=-INFINITY;
        return;
    }
    float mass=0.f;
    for (uint i=lane;i<vocab;i+=256) mass+=exp(scores[i]-maxval);
    mass=reduce(scratch,lane,mass,0);
    if (kind==4) {
        // Keep the last qualifying token (lowest score and then largest ID)
        // and all candidates below the threshold.
        float threshold=as_float(settings[3])*mass, low=INFINITY;
        uint last=0;
        for (uint i=lane;i<vocab;i+=256) {
            float s=scores[i];
            if (isfinite(s) && exp(s-maxval)>=threshold && s<=low) {low=s;last=i;}
        }
        scratch[lane]=low; bins[lane]=last;
        barrier(CLK_LOCAL_MEM_FENCE);
        for (uint step=128;step;step>>=1) {
            if (lane<step && (scratch[lane+step]<scratch[lane] ||
                    (scratch[lane+step]==scratch[lane] && bins[lane+step]>bins[lane]))) {
                scratch[lane]=scratch[lane+step];bins[lane]=bins[lane+step];
            }
            barrier(CLK_LOCAL_MEM_FENCE);
        }
        for (uint i=lane;i<vocab;i+=256)
            if (scores[i]>scratch[0] || (scores[i]==scratch[0] && i<bins[0])) scores[i]=-INFINITY;
        return;
    }

    // |surprisal - entropy| equals the absolute distance to the expected
    // shifted logit. Find the crossing distance by a weighted binary radix
    // search. No vocabulary sort or distribution readback is needed.
    float expected=0.f;
    for (uint i=lane;i<vocab;i+=256) {
        float x=scores[i]-maxval;
        if (isfinite(x)) expected+=x*exp(x);
    }
    expected=reduce(scratch,lane,expected,0)/mass;
    float target=mass*as_float(settings[2]);
    uint key=0;
    #pragma unroll 1
    for (uint bit=0x40000000u;bit;bit>>=1) {
        float trial=as_float(key|bit), sum=0.f;
        for (uint i=lane;i<vocab;i+=256) {
            float x=scores[i]-maxval;
            if (fabs(x-expected)<trial) sum+=exp(x);
        }
        if (reduce(scratch,lane,sum,0)<=target) key|=bit;
    }
    // Reduce the strictly closer mass in the same lane order as the search.
    float distance=as_float(key), closer=0.f;
    for (uint i=lane;i<vocab;i+=256) {
        float x=scores[i]-maxval;
        if (fabs(x-expected)<distance) closer+=exp(x);
    }
    closer=reduce(scratch,lane,closer,0);
    float equal=0.f;
    for (uint i=begin;i<end;++i) {
        float x=scores[i]-maxval;
        if (fabs(x-expected)==distance) equal+=exp(x);
    }
    scratch[lane]=equal;
    barrier(CLK_LOCAL_MEM_FENCE);
    if (!lane) {
        float before=closer;
        for (uint i=0;i<256;++i) {float x=scratch[i];scratch[i]=before;before+=x;}
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    float before=scratch[lane];
    for (uint i=begin;i<end;++i) {
        float x=scores[i]-maxval, d=fabs(x-expected);
        if (d>distance || (d==distance && before>target)) scores[i]=-INFINITY;
        if (d==distance) before+=exp(x);
    }
}
