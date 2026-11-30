#ifndef ZERO_SPECIALIZATION_IDS_HPP
#define ZERO_SPECIALIZATION_IDS_HPP
#define SPEC_ID_BATCH_M 0
#define SPEC_ID_HIDDEN_DIM 1
#define SPEC_ID_MOE_INTERMEDIATE_DIM 2
#define SPEC_ID_NUM_EXPERTS 3
#define SPEC_ID_WEIGHT_FORMAT 4
#define SPEC_ID_PHASE 5
#define MOE_PHASE_ROUTE 0
#define MOE_PHASE_GATE_UP 1
#define MOE_PHASE_DOWN 2
#define MOE_PHASE_ROUTE_LOCAL_SIZE 128
#define MOE_PHASE_ROUTE_EXPERT_GROUPS 16
#define MOE_PHASE_ROWS_PER_WORKGROUP 32
#define MOE_PHASE_DOWN_K_SPLITS 2
#define INKLING_DENSE_Q8_QKV 100
#define INKLING_GQA_CHUNK 64
#define INKLING_GQA_GROUP_HEADS 3
#define INKLING_GQA_HEAD_WIDTH 128
#define INKLING_GQA_PARTIAL_STRIDE (INKLING_GQA_HEAD_WIDTH + 2)
#define INKLING_PREFILL_BATCH 8
#define INKLING_EXPERT_PREFILL_BATCH 64
#define INKLING_SMALL_VERIFY_BATCH 4
#define INKLING_GREEDY_CHUNK 1024
#define INKLING_DENSE_PREFILL_TILE 2
#define INKLING_Q8_STAGED_OP 4
#define INKLING_Q8_STAGED_ROWS 4
#define INKLING_Q8_HEAD_EPILOGUE 0x100
#define INKLING_Q8_HEAD_ROWS 8
#define INKLING_GREEDY_HEAD_MERGE 2
#define INKLING_ATTENTION_PROJECTION_ROWS 8
#define INKLING_LOOP_QKV_BRANCHES 3
#define INKLING_DOWN_EPILOGUE_SHIFT 16
#define INKLING_DOWN_EPILOGUE_MASK 65535
#define INKLING_MOE_PACKED 0x40000000
#define INKLING_MOE_FALLBACK 0x20000000
// Gate/Up only: single-token expert jobs run on the direct kernel, not XMX.
#define INKLING_MOE_DIRECT_SINGLES 1
// DSpark split activations: x = high + low / this, both FP16. The scale keeps
// low halves normal, because XMX flushes subnormal FP16 inputs to zero.
#define INKLING_MTP_LOW_SCALE 4096
// DSpark FP16 weights are stored times this, for the same reason: 0.1% to 0.9%
// of each released matrix is subnormal in unscaled FP16, about 0.002% after.
#define INKLING_MTP_WEIGHT_SCALE 256
// Token sampler: vocabulary tokens per workgroup and histogram bins per pass.
#define INKLING_SAMPLE_CHUNK 4096
#define INKLING_SAMPLE_BINS 64
#endif

