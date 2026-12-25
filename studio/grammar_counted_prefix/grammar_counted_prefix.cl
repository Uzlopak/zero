// ze-options: -cl-intel-greater-than-4GB-buffer-required -Ishaders/common
#include "../_opencl/grammar_counted.h"
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(8, 1, 1)))
__kernel void grammar_counted_prefix(__global const ulong* control, __global const uint* ids,
                             __global uint* rows, uint vocab, uint count) {
    if (get_global_id(0) != 0) return;
    uint state = *((__global const uint*)control[3]);
    rows[0] = state;
    for (uint row = 1; row < count; ++row) { state = advance(control, state, ids[row], vocab); rows[row] = state; }
}
