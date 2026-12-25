// One GPU workgroup per verified row. Result is [selected, top 1, ..., top 20].
static int better(float x,uint id,float best,uint winner) {
    return x > best || (x == best && id < winner);
}
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(256,1,1)))
__kernel void sampling_report(__global const float *scores, __global const uint *settings,
        __global int *greedy, __global const int *sampled, __global const uint *sampling,
        __global const uint *ids, __global uint2 *output, uint vocab, uint count, uint commit) {
    uint lane = get_local_id(0), row = get_group_id(0);
    __global const int *picks = *sampling ? sampled : greedy;
    uint stride = *sampling ? 4 : 16;
    if (commit && !lane && !row) {
        uint accepted = 0;
        while (accepted+1 < count && (uint)picks[accepted*stride] == ids[accepted+1]) ++accepted;
        greedy[9] = accepted;
    }
    if (!settings[3]) return;
    uint selected = (uint)picks[row*stride];
    scores += row*vocab;
    output += row*21;
    __local float values[256];
    __local uint tokens[256];
    float prior = INFINITY, maximum = 0, normalizer = 0;
    uint previous = 0;
    for (uint rank=0; rank<max(1u,settings[4]); ++rank) {
        float best = -INFINITY;
        uint winner = 0xffffffffu;
        for (uint i=lane; i<vocab; i+=256) {
            float x = scores[i];
            if (isfinite(x) && (x < prior || (x == prior && i > previous)) && better(x,i,best,winner)) {
                best = x; winner = i;
            }
        }
        values[lane] = best; tokens[lane] = winner;
        barrier(CLK_LOCAL_MEM_FENCE);
        for (uint step=128; step; step>>=1) {
            if (lane < step && better(values[lane+step],tokens[lane+step],values[lane],tokens[lane])) {
                values[lane] = values[lane+step]; tokens[lane] = tokens[lane+step];
            }
            barrier(CLK_LOCAL_MEM_FENCE);
        }
        prior = values[0]; previous = tokens[0];
        barrier(CLK_LOCAL_MEM_FENCE);
        if (!rank) {
            maximum = prior;
            float mass = 0;
            for (uint i=lane; i<vocab; i+=256) mass += exp(scores[i]-maximum);
            values[lane] = mass;
            barrier(CLK_LOCAL_MEM_FENCE);
            for (uint step=128; step; step>>=1) {
                if (lane < step) values[lane] += values[lane+step];
                barrier(CLK_LOCAL_MEM_FENCE);
            }
            normalizer = log(values[0]);
            if (!lane && selected < vocab)
                output[0] = (uint2)(selected,as_uint(scores[selected]-maximum-normalizer));
        }
        if (!lane) output[rank+1] = (uint2)(previous,as_uint(prior-maximum-normalizer));
        barrier(CLK_LOCAL_MEM_FENCE);
        if (previous == 0xffffffffu) break;
    }
}
