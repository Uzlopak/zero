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

// A row uses 128 partial 256-bin histograms plus one 256-word header.
// Histogram rounding affects only the first probe. Every cutoff decision
// uses the original strided 256-lane FP32 sum and reduction tree.
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(256,1,1)))
__kernel void typical_probe(__global float *scores, __global const uint *settings,
                            __global float *work, uint vocab, uint phase) {
    uint lane=get_local_id(0), row=get_group_id(1), block=get_group_id(0);
    scores+=(size_t)row*vocab;
    work+=row*129*256;
    __local float scratch[256], hist[256*8];
    if (!phase) {
        float best=-INFINITY;
        for (uint i=get_global_id(0);i<vocab;i+=get_global_size(0)) best=fmax(best,scores[i]);
        best=reduce(scratch,lane,best,1);
        if (!lane) work[block]=best;
        return;
    }
    if (phase==1) {
        float maximum=reduce(scratch,lane,work[lane],1);
        float mass=0.f, expected=0.f;
        for (uint i=lane;i<vocab;i+=256) {
            float x=scores[i]-maximum, weight=exp(x);
            mass+=weight;
            if (isfinite(x)) expected+=x*weight;
        }
        mass=reduce(scratch,lane,mass,0);
        expected=reduce(scratch,lane,expected,0)/mass;
        if (!lane) {
            work[0]=maximum; work[1]=expected; work[2]=mass*as_float(settings[2]);
            work[3]=0.f;work[4]=16.f/256.f;
        }
        return;
    }
    float maximum=work[0], expected=work[1], target=work[2], lower=work[3], span=work[4];
    if (!isfinite(maximum)) return;
    if (phase<8) {
        if (!(phase&1)) {
            for (uint i=lane;i<256*8;i+=256) hist[i]=0.f;
            barrier(CLK_LOCAL_MEM_FENCE);
            float below=0.f;
            for (uint i=get_global_id(0);i<vocab;i+=get_global_size(0)) {
                float x=scores[i]-maximum;
                float loc=(fabs(x-expected)-lower)/span;
                if (loc<1.f) below+=exp(x);
                else if (loc<256.f) {
                    uint bin=(uint)loc;
                    // Each native SIMD8 subgroup addresses the eight adjacent
                    // words of a bin by lane. Subgroups share these columns.
                    __local uint *ptr=(__local uint*)hist+bin*8+(lane&7);
                    float w=exp(x);
                    uint was=atomic_add(ptr,0u),old;
                    do {
                        old=was;
                        was=atomic_cmpxchg(ptr,old,as_uint(as_float(old)+w));
                    } while (old!=was);
                }
            }
            below=reduce(scratch,lane,below,0);
            float sum=0.f;
            for (uint j=0;j<8;++j) sum+=hist[lane*8+((lane+j)&7)];
            work[256+block*256+lane]=lane?sum:below;
        } else {
            float sum=0.f;
            for (uint j=0;j<128;++j) sum+=work[256+j*256+lane];
            scratch[lane]=sum;
            barrier(CLK_LOCAL_MEM_FENCE);
            if (!lane) {
                uint b=0;
                float residual=target;
                while (b<255 && residual>=scratch[b]) residual-=scratch[b++];
                float fraction=scratch[b]>0.f ? clamp(residual/scratch[b],0.f,1.f) : .5f;
                work[3]=lower+span*b;
                work[4]=span/256.f;
                work[5]=lower+span*(b+fraction);
            }
        }
        return;
    }
    float lo=0.f,hi=FLT_MAX,trial=fmax(work[5],FLT_MIN),closer=0.f;
    for (uint pass=0;lo<hi;++pass) {
        float inside=0.f,outside=INFINITY,sum=0.f;
        #pragma unroll 4
        for (uint i=lane;i<vocab;i+=256) {
            float x=scores[i]-maximum,d=fabs(x-expected);
            sum+=d<trial ? exp(x) : 0.f;
            inside=fmax(inside,d<trial ? d : 0.f);
            outside=fmin(outside,d<trial ? INFINITY : d);
        }
        sum=reduce(scratch,lane,sum,0);
        if (sum<=target) {
            closer=sum;
            lo=-reduce(scratch,lane,-outside,1);
        } else hi=reduce(scratch,lane,inside,1);
        // Probe the nearest observed boundary before switching to bisection.
        if (pass<3) trial=sum<=target ? as_float(as_uint(lo)+1) : hi;
        else trial=hi>128.f ? as_float(as_uint(lo)+(as_uint(hi)-as_uint(lo)+1)/2) : lo+(hi-lo)*.5f;
        if (trial<=lo) trial=hi;
    }
    uint width=(vocab+255)/256, begin=lane*width,end=min(begin+width,vocab);
    float distance=lo;
    // A single crossing token always survives. Use coalesced stores, then
    // resolve actual ties in the original contiguous blocks and token order.
    float ties=0.f;
    for (uint i=lane;i<vocab;i+=256) {
        float d=fabs((scores[i]-maximum)-expected);
        if (d>distance) scores[i]=-INFINITY;
        ties+=d==distance;
    }
    barrier(CLK_GLOBAL_MEM_FENCE);
    if (reduce(scratch,lane,ties,0)<=1.f) return;
    float equal=0.f;
    for (uint i=begin;i<end;++i) {
        float x=scores[i]-maximum;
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
        float x=scores[i]-maximum, d=fabs(x-expected);
        if (d>distance || (d==distance && before>target)) scores[i]=-INFINITY;
        if (d==distance) before+=exp(x);
    }
}
