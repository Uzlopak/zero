static uint advance(__global const ulong* c, uint state, uint id, uint vocab) {
    if (!state || id >= vocab) return 0;
    __global const uint* p = (__global const uint*)c[0];
    __global const uint* meta = (__global const uint*)c[1];
    __global const uchar* text = (__global const uchar*)c[2];
    uint kind = meta[id * 3 + 2];
    if (state == 0xffffffffu) return kind == 1 ? state : 0;
    if (state >= p[0]) return 0;
    if (kind == 1) return p[4 + state] ? 0xffffffffu : 0;
    uint size = meta[id * 3 + 1], offset = meta[id * 3];
    if (kind != 0 || !size) return 0;
    for (uint i = 0; i < size && state; ++i) state = p[4 + p[0] + state * 256 + text[offset + i]];
    return state;
}
__attribute__((intel_reqd_sub_group_size(8)))
__attribute__((reqd_work_group_size(8, 1, 1)))
__kernel void grammar_prefix(__global const ulong* control, __global const uint* ids,
                             __global uint* rows, uint vocab, uint count) {
    if (get_global_id(0) != 0) return;
    uint state = *((__global const uint*)control[3]);
    rows[0] = state;
    for (uint row = 1; row < count; ++row) { state = advance(control, state, ids[row], vocab); rows[row] = state; }
}
