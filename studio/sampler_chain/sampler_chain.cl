// A row keeps the original 256-lane FP32 reduction tree. Only independent
// pointwise operations split a row across workgroups in the second dimension.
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
__kernel void sampler_chain(__global float *scores, __global const uint *settings,
                            __global const ulong *control, __global const uint *aux,
                            uint vocab, uint rows, uint slot) {
    uint lane=get_local_id(0), row=get_group_id(0), block=get_group_id(1);
    // Slots 0..4 use the advanced settings and DRY lengths. Slot 5 uses the
    // basic settings and bias buffer, including before a reordered chain.
    uint kind=slot==5 ? 5 : (settings[11]>>(slot*4))&15;
    uint start=lane+256*block, stride=256*get_num_groups(1);
    scores+=(size_t)row*vocab;
    __local float scratch[256];
    __local uint bins[256], prefix, mask, rank;
    __local float hist[256*32];
    if (kind==5 && (!settings[0] || settings[0]>=vocab) && !isfinite(as_float(settings[1]))) {
        if (settings[2])
            for (uint i=start;i<vocab;i+=stride) scores[i]+=as_float(aux[i]);
        return;
    }
    if (kind==0) {
        if (!settings[5]) return;
        __global const uint *lengths=aux+(size_t)row*vocab;
        for (uint i=start;i<vocab;i+=stride) {
            uint length=lengths[i];
            if (length<settings[7] || !isfinite(scores[i])) continue;
            float penalty=as_float(settings[5])*pow(as_float(settings[6]),(float)(length-settings[7]));
            scores[i]=fmax(-FLT_MAX,scores[i]-fmin(FLT_MAX,penalty));
        }
        return;
    }
    if (block) return;
    float minimum=-INFINITY;
    if (kind==5) {
        float best=-INFINITY;
        for (uint i=lane;i<vocab;i+=256) {
            float score=scores[i];
            if (settings[2]) scores[i]=score+=as_float(aux[i]);
            best=fmax(best,score);
        }
        barrier(CLK_GLOBAL_MEM_FENCE);
        minimum=reduce(scratch,lane,best,1)+as_float(settings[1]);
    }
    uint width=(vocab+255)/256, begin=lane*width, end=min(begin+width,vocab);
    if (kind==1 || kind==5) {
        uint k=settings[0];
        if (!k || k>=vocab) {
            if (kind==5)
                for (uint i=lane;i<vocab;i+=256) if (scores[i]<minimum) scores[i]=-INFINITY;
            return;
        }
        // Exact descending radix selection with lower ID breaking equal scores.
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
        minimum=maxval+as_float(settings[1]);
        for (uint i=lane;i<vocab;i+=256) if (scores[i]<minimum) scores[i]=-INFINITY;
        return;
    }
    float mass=0.f;
    float expected=0.f;
    // Masked rows can reuse histogram storage for all finite scores.
    // Append within each lane to preserve its FP32 addition order.
    uint count=0;
    for (uint i=lane;i<vocab;i+=256) {
        float x=scores[i]-maxval, weight=exp(x);
        mass+=weight;
        if (kind==3 && isfinite(x)) {
            expected+=x*weight;
            if (count<32) hist[lane+256*count]=x;
            ++count;
        }
    }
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

    expected=reduce(scratch,lane,expected,0)/mass;
    float target=mass*as_float(settings[2]);

    // The histogram proposes probes only. The interval always comes from
    // exact FP32 sums, with the original lane order and reduction tree.
    bool compact=reduce(scratch,lane,(float)count,1)<=32.f;
    float lo=0.f, hi=FLT_MAX, closer=0.f;
    // Four 32-bin refinements start over [0,16). The edge bins also
    // collect anything outside the guessed range. A miss only costs probes.
    float start_d=0.f, span=.5f, trial=5.f;
    for (uint pass=compact?6:0;lo<hi;++pass) {
        float sum=0.f, inside=0.f, outside=INFINITY;
        if (pass<4) {
            for (uint b=0;b<32;++b) hist[256*b+lane]=0.f;
            float scale=1.f/span;
            #pragma unroll 4
            for (uint i=lane;i<vocab;i+=256) {
                float x=scores[i]-maxval, d=fabs(x-expected), weight=exp(x);
                uint bin=min(31u,convert_uint_sat_rtz((d-start_d)*scale));
                hist[256*bin+lane]+=weight;
                sum+=d<trial ? weight : 0.f;
                inside=fmax(inside,d<trial ? d : 0.f);
                outside=fmin(outside,d<trial ? INFINITY : d);
            }
            barrier(CLK_LOCAL_MEM_FENCE);
            // Each logical SIMD8 subgroup reads eight consecutive lane
            // offsets in different bins. A rotation within each 32-word
            // stripe keeps the native eight lanes on distinct SLM banks.
            uint b=lane%32, group=lane/32;
            float partial=0.f;
            for (uint j=0;j<32;++j) partial+=hist[256*b+group*32+(j+b)%32];
            scratch[lane]=partial;
            barrier(CLK_LOCAL_MEM_FENCE);
            for (uint step=128;step>=32;step>>=1) {
                if (lane<step) scratch[lane]+=scratch[lane+step];
                barrier(CLK_LOCAL_MEM_FENCE);
            }
            if (!lane) {
                float remaining=target;
                uint bin=0;
                while (bin<31 && remaining>=scratch[bin]) remaining-=scratch[bin++];
                float fraction=scratch[bin]>0.f ? clamp(remaining/scratch[bin],0.f,1.f) : .5f;
                bins[0]=bin;
                bins[1]=as_uint(fraction);
            }
            barrier(CLK_LOCAL_MEM_FENCE);
            start_d+=span*bins[0];
            trial=start_d+span*as_float(bins[1]);
            span*=.03125f;
        } else {
            uint stop=compact ? lane+256*count : vocab;
            for (uint i=lane;i<stop;i+=256) {
                float x=compact ? hist[i] : scores[i]-maxval, d=fabs(x-expected);
                sum+=d<trial ? exp(x) : 0.f;
                inside=fmax(inside,d<trial ? d : 0.f);
                outside=fmin(outside,d<trial ? INFINITY : d);
            }
        }
        sum=reduce(scratch,lane,sum,0);
        // The next actual distance outside a probe has exactly this
        // strictly-closer mass. The crossing token itself always survives.
        if (sum<=target) {
            closer=sum;
            lo=-reduce(scratch,lane,-outside,1);
        } else hi=reduce(scratch,lane,inside,1);
        // Check the adjacent boundary before falling back to bisection.
        // The bit midpoint handles extreme positive FP32 distances.
        if (pass<6 && (pass>=4 || trial<=lo || trial>hi)) {
            trial=sum<=target ? as_float(as_uint(lo)+1) : hi;
        } else if (pass>=6) {
            trial=hi>128.f ? as_float(as_uint(lo)+(as_uint(hi)-as_uint(lo)+1)/2) : lo+(hi-lo)*.5f;
        }
        if (trial<=lo) trial=hi;
    }
    float distance=lo;
    // A single crossing token always survives. Use coalesced stores, then
    // resolve actual ties in the original contiguous blocks and token order.
    float ties=0.f;
    for (uint i=lane;i<vocab;i+=256) {
        float d=fabs((scores[i]-maxval)-expected);
        if (d>distance) scores[i]=-INFINITY;
        ties+=d==distance;
    }
    barrier(CLK_GLOBAL_MEM_FENCE);
    if (reduce(scratch,lane,ties,0)<=1.f) return;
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
