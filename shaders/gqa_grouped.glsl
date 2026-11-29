// A workgroup covers one KV head, one query token and one chunk of distances.
// SIMD16 lanes read 64 consecutive channels at a time. Each loaded K and V
// participates in the three query heads' products before the next load.
const uint GQA_CHUNK = INKLING_GQA_CHUNK;
const uint GROUP_HEADS = INKLING_GQA_GROUP_HEADS;
const uint GROUP_WIDTH = INKLING_GQA_HEAD_WIDTH;
const uint HEAD_VECTORS = GROUP_WIDTH / 4u;
const uint PARTIAL_STRIDE = INKLING_GQA_PARTIAL_STRIDE;
layout(std430, binding = 9) buffer GqaPartials { float gqa_partial[]; };

shared vec4 gqa_query[OP == 3u ? GROUP_HEADS : 1u][OP == 3u ? HEAD_VECTORS : 1u];
shared vec4 gqa_coeff[OP == 3u ? GQA_CHUNK : 1u];

uint gqa_partial_base(uint query, uint chunk) {
    return (query * gl_NumWorkGroups.z + chunk) * PARTIAL_STRIDE;
}

void gqa_grouped(uint token) {
    uint kv = gl_WorkGroupID.x;
    uint chunk = gl_WorkGroupID.z;
    uint query = token * TAPS_OR_Q_HEADS + kv * GROUP_HEADS;
    uint tid = gl_LocalInvocationID.x;
    uint lane = gl_SubgroupInvocationID;
    uint prior = attention_past();
    uint count = gqa_count(token, prior);
    uint from = chunk * GQA_CHUNK;
    // The fixed grid can include empty chunks. All lanes exit before barriers.
    if (MODEL_STEP && from >= count) return;
    uint count_here = min(GQA_CHUNK, count - min(count, from));
    uint next_slot = prior % max(capacity, 1u);

    if (tid < GROUP_HEADS * HEAD_VECTORS)
        gqa_query[tid / HEAD_VECTORS][tid % HEAD_VECTORS] = q4[query * HEAD_VECTORS + tid];
    barrier();
    const float negative_inf = uintBitsToFloat(0xff800000u);
    [[dont_unroll]] for (uint i = gl_SubgroupID; i < count_here; i += SUBGROUPS) {
        uint distance = from + i;
        bool cached = distance > token;
        uint base = (gqa_row(token, distance, next_slot) * KV_HEADS + kv) * HEAD_VECTORS + lane;
        vec3 score = vec3(0.0);
        [[dont_unroll]] for (uint d = 0u; d < HEAD_VECTORS; d += SIMD) {
            vec4 key = cached ? ck4[base + d] : k4[base + d];
            vec3 products;
            [[dont_unroll]] for (uint h = 0u; h < GROUP_HEADS; ++h)
                products[h] = dot(key, gqa_query[h][lane + d]);
            score += products;
        }
        score *= inversesqrt(float(GROUP_WIDTH));
        if (distance < relative_extent) {
            uint pos = distance * relative_width;
            for (uint k = lane; k < relative_width; k += SIMD) {
                uint r = query * relative_width + k;
                float b = relative_bias[pos + k];
                score = fma(vec3(relative[r], relative[r + relative_width],
                                 relative[r + 2u * relative_width]), vec3(b), score);
            }
        }
        score = subgroupAdd(score);
        if (lane == 0u) gqa_coeff[i] = vec4(score, 0.0);
    }
    barrier();

    // Each of the first three subgroups normalizes one head's chunk. The final
    // merge adds the zero-value sink exactly once across all chunks.
    uint head = gl_SubgroupID;
    if (head < GROUP_HEADS) {
        float local_peak = negative_inf;
        for (uint i = lane; i < count_here; i += SIMD)
            local_peak = max(local_peak, gqa_coeff[i][head]);
        local_peak = subgroupMax(local_peak);
        float local_sum = 0.0;
        for (uint i = lane; i < count_here; i += SIMD) {
            float w = exp(gqa_coeff[i][head] - local_peak);
            gqa_coeff[i][head] = w;
            local_sum += w;
        }
        local_sum = subgroupAdd(local_sum);
        if (lane == 0u) {
            uint base = gqa_partial_base(query + head, chunk);
            gqa_partial[base + GROUP_WIDTH] = local_peak;
            gqa_partial[base + GROUP_WIDTH + 1u] = local_sum;
        }
    }
    barrier();

    vec3 accum = vec3(0.0);
    [[dont_unroll]] for (uint i = 0u; i < count_here; ++i) {
        uint distance = from + i;
        uint index = (gqa_row(token, distance, next_slot) * KV_HEADS + kv) * WIDTH + tid;
        float value = distance > token ? dynamic_or_v[index] : state_or_v[index];
        accum = fma(gqa_coeff[i].xyz, vec3(value), accum);
    }
    for (uint h = 0u; h < GROUP_HEADS; ++h)
        gqa_partial[gqa_partial_base(query + h, chunk) + tid] = accum[h];
}

void gqa_merge(uint token) {
    uint query = token * TAPS_OR_Q_HEADS + gl_WorkGroupID.x;
    uint channel = gl_LocalInvocationID.x;
    // p[5] matches the producer's fixed Z grid and remains the query stride.
    uint base = query * mode_parameter * PARTIAL_STRIDE;
    uint chunks = mode_parameter;
    if (MODEL_STEP)
        chunks = (gqa_count(token, attention_past()) + GQA_CHUNK - 1u) / GQA_CHUNK;
    float sink = sinks[query];
    float peak = sink;
    for (uint i = 0u; i < chunks; ++i)
        peak = max(peak, gqa_partial[base + i * PARTIAL_STRIDE + GROUP_WIDTH]);
    float num = 0.0;
    float den = exp(sink - peak);
    for (uint i = 0u; i < chunks; ++i) {
        uint p = base + i * PARTIAL_STRIDE;
        float w = exp(gqa_partial[p + GROUP_WIDTH] - peak);
        num = fma(w, gqa_partial[p + channel], num);
        den = fma(w, gqa_partial[p + GROUP_WIDTH + 1u], den);
    }
    result[query * WIDTH + channel] = num / den;
}
