// One workgroup per target row. Scores in descending radix order, ties by ascending ID.
static uint ordered(float x) {
    uint bits = x == 0 ? 0u : as_uint(x);
    return bits ^ ((bits >> 31) ? 0xffffffffu : 0x80000000u);
}
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(256,1,1)))
__kernel void sampling_filter(__global float *scores, __global const uint *settings,
                              __global const float *bias, uint vocab) {
    uint lane = get_local_id(0), k = settings[0];
    scores += get_group_id(0) * vocab;
    __local uint bins[256], prefix, mask, rank;
    __local float maxima[256];
    float best = -INFINITY;
    for (uint i = lane; i < vocab; i += 256) {
        float score = scores[i];
        if (settings[2]) scores[i] = score += bias[i];
        best = fmax(best,score);
    }
    maxima[lane] = best;
    if (!lane) { prefix = mask = 0; rank = k; }
    barrier(CLK_LOCAL_MEM_FENCE | CLK_GLOBAL_MEM_FENCE);
    for (uint stride = 128; stride; stride >>= 1) {
        if (lane < stride) maxima[lane] = fmax(maxima[lane],maxima[lane+stride]);
        barrier(CLK_LOCAL_MEM_FENCE);
    }
    if (k && k < vocab) {
        for (int shift = 24; shift >= 0; shift -= 8) {
            bins[lane] = 0;
            barrier(CLK_LOCAL_MEM_FENCE);
            for (uint i = lane; i < vocab; i += 256) {
                uint key = ordered(scores[i]);
                if ((key & mask) == prefix) atomic_inc(bins + ((key >> shift) & 255));
            }
            barrier(CLK_LOCAL_MEM_FENCE);
            if (!lane) {
                uint bin = 255;
                while (bin && rank > bins[bin]) { rank -= bins[bin]; --bin; }
                prefix |= bin << shift;
                mask |= 255u << shift;
            }
            barrier(CLK_LOCAL_MEM_FENCE);
        }
    }
    const float minimum = maxima[0] + as_float(settings[1]);
    // Contiguous intervals keep ties stable, even if a tie spans multiple lanes.
    uint width = (vocab+255)/256, begin = lane*width, end = min(begin+width,vocab);
    uint tied = 0;
    for (uint i=begin; i<end; ++i) tied += ordered(scores[i]) == prefix;
    bins[lane] = tied;
    barrier(CLK_LOCAL_MEM_FENCE);
    if (!lane) {
        uint total = 0;
        for (uint i=0; i<256; ++i) { uint n=bins[i]; bins[i]=total; total+=n; }
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    uint before = bins[lane];
    for (uint i=begin; i<end; ++i) {
        float x = scores[i];
        uint key = ordered(x);
        bool excess = key == prefix && before++ >= rank;
        if (isfinite(x) && (key < prefix || excess || x < minimum)) scores[i] = -INFINITY;
    }
}
