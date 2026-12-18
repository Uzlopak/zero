// Fixed order: DRY, top-k, min-p, typical, XTC. Each row has 256 partial
// maxima, a candidate count and up to 256 IDs. The last dispatch publishes
// settings for the ordinary kernels so a crowded row never truncates the set.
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
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(256,1,1)))
__kernel void sampler_compact(__global float *scores, __global const uint *settings,
                              __global const ulong *control, __global const uint *lengths,
                              __global uint *work, __global uint *fallback,
                              uint vocab, uint rows, uint phase) {
    uint lane=get_local_id(0), row=get_group_id(1), block=get_group_id(0);
    uint start=get_global_id(0), stride=get_global_size(0);
    scores+=(size_t)row*vocab;
    lengths+=(size_t)row*vocab;
    __global uint *part=work+row*513;
    __local float scratch[256];
    if (!phase) {
        float best=-INFINITY;
        for (uint i=start;i<vocab;i+=stride) {
            float s=scores[i];
            if (settings[5] && lengths[i]>=settings[7] && isfinite(s)) {
                float penalty=as_float(settings[5])*pow(as_float(settings[6]),(float)(lengths[i]-settings[7]));
                scores[i]=s=fmax(-FLT_MAX,s-fmin(FLT_MAX,penalty));
            }
            best=fmax(best,s);
        }
        best=reduce(scratch,lane,best,1);
        if (!lane) part[block]=as_uint(best);
        if (!start) part[256]=0;
        return;
    }
    if (phase==1) {
        // Both filters retain the maximum, so pre-masking below min-p
        // preserves the top-k intersection even on the fallback path.
        float best=reduce(scratch,lane,as_float(part[lane]),1);
        float minimum=best+as_float(settings[14]);
        for (uint i=start;i<vocab;i+=stride) {
            float s=scores[i];
            if (s<minimum) scores[i]=-INFINITY;
            else if (isfinite(s)) {
                uint index=atomic_inc(part+256);
                if (index<256) part[257+index]=i;
            }
        }
        return;
    }
    bool overflow=false;
    for (uint r=0;r<rows;++r) overflow|=work[513*r+256]>256;
    if (!row && lane<17) {
        uint word=settings[lane];
        if (!overflow) {
            if (lane==13 || lane==4) word=0;
            if (lane==14) word=as_uint(-INFINITY);
            if (lane==2) word=as_uint(1.f);
        }
        fallback[lane]=word;
    }
    uint count=part[256];
    if (overflow || !count) return;

    // Atomic gather order is arbitrary. Rank ties by token ID, and make
    // two permutations: ID order for ties and (ID % 256, ID) for FP32 sums.
    __local uint ids[256], by_id[256], by_lane[256];
    __local float values[256], distances[256], weights[256];
    uint id=lane<count ? part[257+lane] : 0;
    float score=lane<count ? scores[id] : -INFINITY;
    ids[lane]=id;values[lane]=score;
    barrier(CLK_LOCAL_MEM_FENCE);
    uint rank=0,pos=0,serial=0,begin=0,end=0;
    for (uint j=0;j<count;++j) {
        uint other=ids[j], owner=other&255;
        rank+=values[j]>score || (values[j]==score && other<id);
        serial+=other<id;
        pos+=owner<(id&255) || (owner==(id&255) && other<id);
        begin+=owner<lane;
        end+=owner<=lane;
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    if (lane<count) {by_id[serial]=lane;by_lane[pos]=lane;}
    if (rank>=settings[13]) score=-INFINITY;
    values[lane]=score;
    float maximum=reduce(scratch,lane,score,1);
    if (as_float(settings[2])<1.f) {
        float mass=0.f, expected=0.f;
        for (uint j=begin;j<end;++j) {
            uint index=by_lane[j];
            float x=values[index]-maximum, w=exp(x);
            weights[index]=w;
            mass+=w;
            if (isfinite(x)) expected+=x*w;
        }
        mass=reduce(scratch,lane,mass,0);
        expected=reduce(scratch,lane,expected,0)/mass;
        float target=mass*as_float(settings[2]);
        float d=fabs((score-maximum)-expected);
        distances[lane]=d;
        float lo=0.f, hi=reduce(scratch,lane,isfinite(d)?d:0.f,1), closer=0.f;
        while (lo<hi) {
            float trial=hi>128.f ? as_float(as_uint(lo)+(as_uint(hi)-as_uint(lo)+1)/2) : lo+(hi-lo)*.5f;
            if (trial<=lo) trial=hi;
            float sum=0.f, inside=0.f, outside=INFINITY;
            for (uint j=begin;j<end;++j) {
                uint index=by_lane[j];
                float dist=distances[index];
                if (dist<trial) {sum+=weights[index];inside=fmax(inside,dist);}
                else outside=fmin(outside,dist);
            }
            sum=reduce(scratch,lane,sum,0);
            if (sum<=target) {
                closer=sum;
                lo=-reduce(scratch,lane,-outside,1);
            } else hi=reduce(scratch,lane,inside,1);
        }
        if (d>lo) score=-INFINITY;
        // Recreate the original contiguous tie blocks, including the
        // rounding of the serial prefix between blocks.
        if (reduce(scratch,lane,d==lo?1.f:0.f,0)>1.f) {
            uint width=(vocab+255)/256;
            float equal=0.f;
            for (uint j=0;j<count;++j) {
                uint index=by_id[j];
                if (distances[index]==lo && ids[index]/width==lane) equal+=weights[index];
            }
            scratch[lane]=equal;
            barrier(CLK_LOCAL_MEM_FENCE);
            if (!lane) {
                float before=closer;
                for (uint i=0;i<256;++i) {float x=scratch[i];scratch[i]=before;before+=x;}
            }
            barrier(CLK_LOCAL_MEM_FENCE);
            if (d==lo) {
                float before=scratch[id/width];
                for (uint j=0;j<serial;++j) {
                    uint index=by_id[j];
                    if (distances[index]==lo && ids[index]/width==id/width) before+=weights[index];
                }
                if (before>target) score=-INFINITY;
            }
            barrier(CLK_LOCAL_MEM_FENCE);
        }
    }

    uint draw=(uint)control[4]-(rows-row-1)+settings[9];
    draw^=draw>>16; draw*=0x7feb352du; draw^=draw>>15; draw*=0x846ca68bu; draw^=draw>>16;
    if (((draw^settings[10])>>8)<settings[4]) {
        values[lane]=score;
        maximum=reduce(scratch,lane,score,1);
        float mass=0.f;
        for (uint j=begin;j<end;++j) mass+=exp(values[by_lane[j]]-maximum);
        float threshold=as_float(settings[3])*reduce(scratch,lane,mass,0);
        float low=-reduce(scratch,lane,isfinite(score) && exp(score-maximum)>=threshold ? -score : -INFINITY,1);
        uint last=0;
        for (uint j=0;j<count;++j) if (values[j]==low) last=max(last,ids[j]);
        if (score>low || (score==low && id<last)) score=-INFINITY;
    }
    if (lane<count) scores[id]=score;
}
