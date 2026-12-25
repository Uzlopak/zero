__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(128, 1, 1)))
__kernel void grammar_mask(__global const ulong* control, __global const uint* rows,
                          __global float* logits, uint vocab, uint count) {
    uint id = get_global_id(0), row = get_global_id(1);
    if (id >= vocab || row >= count) return;
    uint state = rows[row];
    __global const uint* p = (__global const uint*)control[0];
    __global const uint* meta = (__global const uint*)control[1];
    __global const uchar* text = (__global const uchar*)control[2];
    uint kind = meta[id * 3 + 2];
    if (state == 0xffffffffu) state = kind == 1 ? state : 0;
    else if (!state || state >= p[0]) state = 0;
    else if (kind == 1) state = p[4 + state] ? 0xffffffffu : 0;
    else {
        uint size = meta[id * 3 + 1], offset = meta[id * 3];
        if (kind != 0 || !size) state = 0;
        for (uint i = 0; i < size && state; ++i) state = p[4 + p[0] + state * 256 + text[offset + i]];
    }
    if (!state) logits[row * vocab + id] = as_float(0xff800000u);
}
