#ifndef ZERO_GREEDY_REDUCE_GLSL
#define ZERO_GREEDY_REDUCE_GLSL
const uint SIGN = 0x80000000u;
const uint POSITIVE_INF = 0x7f800000u;
const uint NEGATIVE_INF = SIGN | POSITIVE_INF;
const uint NO_TOKEN = 0xffffffffu;
const uvec2 EMPTY = uvec2(NO_TOKEN, NEGATIVE_INF);
const uvec2 BAD_LOGIT = uvec2(NO_TOKEN, POSITIVE_INF);
uint score_key(uint bits) {
    // Match finite FP32 order; both zero signs tie and retain the lower ID.
    return (bits & SIGN) != 0u ? 0u - bits : (bits | SIGN);
}
void consider(inout uvec2 best, inout uint best_key, uvec2 candidate) {
    uint key = score_key(candidate.y);
    if (key > best_key || (key == best_key && candidate.x < best.x)) {
        best = candidate;
        best_key = key;
    }
}
uvec2 logit_candidate(uint id, uint bits) {
    // -Inf masks a token; NaN/+Inf poison the entire visible row.
    if ((bits & ~SIGN) >= POSITIVE_INF) return bits == NEGATIVE_INF ? EMPTY : BAD_LOGIT;
    return uvec2(id,bits);
}
uvec2 reduce_subgroup(uvec2 best) {
    uint key = score_key(best.y);
    uint peak = subgroupMax(key);
    uint id = subgroupMin(key == peak ? best.x : NO_TOKEN);
    uint bits = subgroupOr(key == peak && best.x == id ? best.y : 0u);
    return uvec2(id,bits);
}
#endif
