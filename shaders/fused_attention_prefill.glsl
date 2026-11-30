// Each SIMD8 subgroup owns one output row. A loaded Q8 panel and its scale
// serve all 8/16 token accumulators in registers, without SLM or barriers.
void ATTENTION_PREFILL_FUNCTION(uint role, uint group, uint token) {
    uint row = group*8u+gl_SubgroupID;
    uint active_rows = min(M,step.y);
    if (row >= matrix_rows(role) || token >= active_rows) return;
    uint lane = gl_SubgroupInvocationID, count = min(ATTENTION_PREFILL_TOKENS,active_rows-token);
    uint weight_row = weight_row_base(role)+row;
    float sum[ATTENTION_PREFILL_TOKENS];
    [[unroll]] for (uint t = 0u; t < ATTENTION_PREFILL_TOKENS; ++t) sum[t] = 0.0;
    // Lane l covers panels l+8*j. Every K panel is visited exactly once;
    // the eight-lane reduction is checked against the existing CPU bound.
    [[dont_unroll]] for (uint p = lane; p < PANELS; p += LANES) {
        uint index = weight_row*PANELS+p, block = index/2u;
        float partial[ATTENTION_PREFILL_TOKENS];
        [[unroll]] for (uint t = 0u; t < ATTENTION_PREFILL_TOKENS; ++t) partial[t] = 0.0;
        [[dont_unroll]] for (uint w = 0u; w < 4u; ++w) {
            // Decode once per packed word and reuse the FP32 coefficients
            // across all token rows; indices and offsets are uint32 words.
            vec4 q = q8_values(panel_word(role,index,w));
            [[unroll]] for (uint t = 0u; t < ATTENTION_PREFILL_TOKENS; ++t)
                if (t < count) partial[t] += dot(q,activation(role,
                    (token+t)*(K/4u)+p*4u+w));
        }
        float scale = q8_block_scale(scale_word(role,block/2u),block);
        [[unroll]] for (uint t = 0u; t < ATTENTION_PREFILL_TOKENS; ++t) sum[t] = fma(partial[t],scale,sum[t]);

    }
    [[unroll]] for (uint t = 0u; t < ATTENTION_PREFILL_TOKENS; ++t) {
        float value = subgroupAdd(sum[t]);
        if (lane == 0u && t < count) store_value(role,token+t,row,value);
    }
}
