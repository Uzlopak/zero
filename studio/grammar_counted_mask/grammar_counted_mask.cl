// ze-options: -cl-intel-greater-than-4GB-buffer-required -Ishaders/common
#include "../_opencl/grammar_counted.h"
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(128, 1, 1)))
__kernel void grammar_counted_mask(__global const ulong* control, __global const uint* rows,
                          __global float* logits, uint vocab, uint count) {
    uint id = get_global_id(0), row = get_global_id(1);
    if (id >= vocab || row >= count) return;
    if (!advance(control, rows[row], id, vocab)) logits[row * vocab + id] = as_float(0xff800000u);
}
