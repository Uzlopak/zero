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
__kernel void grammar_commit(__global const ulong* control, __global const uint* rows,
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
