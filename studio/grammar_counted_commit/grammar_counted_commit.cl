// ze-options: -cl-intel-greater-than-4GB-buffer-required -Ishaders/common
#include "../_opencl/grammar_counted.h"
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(8, 1, 1)))
__kernel void grammar_counted_commit(__global const ulong* control, __global const uint* rows,
                            __global int* greedy, __global const int* sampled,
                            __global const uint* sampling, __global const uint* ids,
                            uint vocab, uint count) {
    if (get_global_id(0) != 0) return;
    __global const int* picks = *sampling ? sampled : greedy;
    uint stride = *sampling ? 4 : 16, row = 0;
    while (row + 1 < count && picks[row * stride] >= 0 && (uint)picks[row * stride] == ids[row + 1]) ++row;
    greedy[9] = (int)row;
    int token = picks[row * stride];
    *((__global uint*)control[3]) = token < 0 ? 0 : advance(control, rows[row], (uint)token, vocab);
}
