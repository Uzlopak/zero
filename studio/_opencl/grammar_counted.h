// Low 14 bits address the DFA. The high half carries a Unicode scalar budget
// between tokens and speculative rows. Only the first byte consumes a scalar.
static uint advance(__global const ulong* c, uint state, uint id, uint vocab) {
    if (!state || id >= vocab) return 0;
    __global const uint* p = (__global const uint*)c[0];
    __global const uint* meta = (__global const uint*)c[1];
    __global const uchar* text = (__global const uchar*)c[2];
    uint kind = meta[id * 3 + 2];
    if (state == 0xffffffffu) return kind == 1 ? state : 0;
    uint node = state & 0x3fffu, left = state >> 16;
    if (node >= p[0]) return 0;
    if (kind == 1) return p[4 + node] ? 0xffffffffu : 0;
    uint size = meta[id * 3 + 1], offset = meta[id * 3];
    if (kind != 0 || !size) return 0;
    for (uint i = 0; i < size; ++i) {
        uint edge = p[4 + p[0] + node * 256 + text[offset + i]];
        if (!edge) return 0;
        node = edge & 0x3fffu;
        uint op = (edge >> 14) & 3u;
        if (!op) left = edge >> 16;
        if (op == 2) {
            if (!left) return 0;
            --left;
        }
        if (op == 3) {
            if (left > (edge >> 16)) return 0;
            left = 0;
        }
    }
    return node | (left << 16);
}
