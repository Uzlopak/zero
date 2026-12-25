// One SIMD8 lane computes the survival count for one absolute target position.
// The eight bytes are the legal prefixes for offers of zero to seven drafts.
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(8,1,1)))
__kernel void synthetic_accept(__global const uint* thresholds, __global uchar8* output,
                               uint count, uint seed_low, uint seed_high) {
    uint i = get_global_id(0);
    if (i >= count) return;
    uint x = i + seed_low;
    x ^= x >> 16;
    x *= 0x7feb352du;
    x ^= x >> 15;
    x *= 0x846ca68bu;
    x ^= x >> 16;
    uint draw = (x ^ seed_high) >> 8;
    uchar length = 0;
    #pragma unroll
    for (uint j = 0; j < 7; ++j) length += draw < thresholds[j];
    output[i] = min((uchar8)(0,1,2,3,4,5,6,7), (uchar8)(length));
}
