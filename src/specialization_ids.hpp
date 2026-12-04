#ifndef ZERO_SPECIALIZATION_IDS_HPP
#define ZERO_SPECIALIZATION_IDS_HPP
#define SPEC_ID_BATCH_M 0
#define SPEC_ID_HIDDEN_DIM 1
#define SPEC_ID_MOE_INTERMEDIATE_DIM 2
#define SPEC_ID_NUM_EXPERTS 3
#define SPEC_ID_WEIGHT_FORMAT 4
#define SPEC_ID_PHASE 5
#define SPEC_ID_LOCAL_SIZE_X 6
#define Q8_INT8_HEAD_TILED 1
#define Q2_HEAD_SCORE_WG 128
#define Q2_HEAD_SCORE_SUBGROUP 16
#define Q2_HEAD_SCORE_ROWS 32
#define INKLING_SAMPLE_FULL_DISTRIBUTION 4u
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
#define INKLING_QKV_POST_RELATIVE 16
#define INKLING_QKV_POST_TAPS 4
#define INKLING_GQA_PARTIAL_STRIDE (INKLING_GQA_HEAD_WIDTH + 2)
#define INKLING_PREFILL_BATCH 8
#define INKLING_EXPERT_PREFILL_BATCH 64
#define INKLING_MAX_PREFILL_BATCH 1024
#define INKLING_DEFAULT_PREFILL_BATCH 256
// Shared host/GLSL step payload: four-word header, IDs, then FP32 tau.
#define INKLING_STEP_QUADS (INKLING_MAX_PREFILL_BATCH / 4)
#define INKLING_STEP_WORDS (4 + 2 * INKLING_MAX_PREFILL_BATCH)
#define INKLING_STEP_TAU_WORD (4 + INKLING_MAX_PREFILL_BATCH)
#define INKLING_SMALL_VERIFY_BATCH 4
#define INKLING_GREEDY_CHUNK 1024
#define INKLING_DENSE_PREFILL_TILE 2
#define INKLING_DENSE_XMX_ROWS 64
#define INKLING_DENSE_XMX_TOKENS 16
// fused_moe_output SPEC_ID_WEIGHT_FORMAT: retain generic original arithmetic.
#define INKLING_MOE_OUTPUT_LEGACY 1
#define INKLING_MOE_OUTPUT_TOKEN_TILE 32
#define INKLING_MOE_OUTPUT_TOKEN_SHIFT 8
#define INKLING_MOE_OUTPUT_TILE(rows) (((rows)==4u || (rows)==8u) ? (rows)/2u : INKLING_MOE_OUTPUT_TOKEN_TILE)
#define INKLING_Q8_STAGED_OP 4
#define INKLING_Q8_STAGED_ROWS 4
#define INKLING_Q8_HEAD_EPILOGUE 0x100
#define INKLING_Q8_HEAD_ROWS 8
#define INKLING_Q8_DECODE_HEAD_TILE 128
// Physical SIMD8 retains two independent halves of each old SIMD16 K chain.
#define INKLING_MOE_DOWN_DECODE_LOCAL_SIZE 256
#define INKLING_MOE_VIRTUAL16_LOCAL_SIZE 64
#define INKLING_MOE_VIRTUAL16_LANES 8
#define INKLING_MOE_VIRTUAL16_ROWS 8
// Prefill keeps the original virtual 128-lane RMS tree with smaller workgroups.
#define INKLING_PREFILL_DEPTH_LOCAL_SIZE 128
#define INKLING_PREFILL_BOUNDARY_LOCAL_SIZE 128
#define INKLING_GREEDY_HEAD_MERGE 2
#define INKLING_ATTENTION_PROJECTION_ROWS 8
#define INKLING_ATTENTION_PREFILL_TILE 16
#define INKLING_ATTENTION_SMALL_PREFILL_TILE 8
#define INKLING_ATTENTION_PREFILL_WORKGROUP 64
#define INKLING_ATTENTION_SIMD8 0x01000000
#define INKLING_ATTENTION_XMX_ROWS 64
#define INKLING_ATTENTION_XMX_TOKENS 16
#define INKLING_ROUTER_LOCAL_SIZE 128
#define INKLING_LOOP_QKV_BRANCHES 3
// loop_down_bf16 uses bits 0..2 for the per-branch BF16 mask. Bit 3 enables K and V.
#define INKLING_LOOP_DOWN_QKV 8u
// Each prefill SIMD8 subgroup projects two rank rows for two tokens.
#define INKLING_LOOP_PREFILL_LOCAL_SIZE 32
#define INKLING_LOOP_PREFILL_TOKEN_TILE 2
#define INKLING_LOOP_PREFILL_RANK_TILE 2
#define INKLING_LOOP_PREFILL_RANKS (INKLING_LOOP_PREFILL_LOCAL_SIZE / 8 * INKLING_LOOP_PREFILL_RANK_TILE)
// loop_gate_decode: bit 0 selects QKV, bit 1 normalizes the published blend.
#define INKLING_LOOP_GATE_RMS 2u
#define INKLING_LOOP_GATE_PREFILL_THREADS 512
// Four physical SIMD8 subgroups own four rows in loop_down_grouped.
#define INKLING_LOOP_DECODE_LOCAL_SIZE 32
#define INKLING_LOOP_DECODE_ROWS (INKLING_LOOP_DECODE_LOCAL_SIZE / 8)
#define INKLING_DOWN_EPILOGUE_SHIFT 16
#define INKLING_DOWN_EPILOGUE_MASK 65535
#define INKLING_MOE_PACKED 0x40000000
// M1 XMX mode: low byte K splits, next byte workgroup size (zero means 32).
#define INKLING_MOE_M1_WG_SHIFT 8
#define INKLING_MOE_M1_WG_MASK 255u
// Keep the eight-bit mode field: codes 1/2 denote WG256/WG512.
#define INKLING_MOE_M1_WG_CODE(n) ((n)==256u ? 1u : (n)==512u ? 2u : (n))
#define INKLING_MOE_M1_WG_SIZE(n) ((n)==1u ? 256u : (n)==2u ? 512u : (n)==0u ? 32u : (n))
#define INKLING_MOE_M1_TILES_SHIFT 16
#define INKLING_MOE_FALLBACK 0x20000000
#define INKLING_MOE_Q8_FORMAT 0x80000000
// Eight output columns: two FP16 scales per column, then four K16 panels.
#define INKLING_MOE_Q8_TILE_BYTES 544
#define INKLING_MOE_Q8_TILE_WORDS (INKLING_MOE_Q8_TILE_BYTES / 4)
#define INKLING_MOE_Q8_TILE_PAIRS (INKLING_MOE_Q8_TILE_BYTES / 8)
// Gathered prefill indirect ABI, in VkDispatchIndirectCommand units.
#define INKLING_MOE_LAUNCH_GATE8 0
#define INKLING_MOE_LAUNCH_DOWN8 1
#define INKLING_MOE_LAUNCH_GATHER 2
#define INKLING_MOE_LAUNCH_GATE4 3
#define INKLING_MOE_LAUNCH_DOWN4 4
#define INKLING_MOE_LAUNCH_GATE2 5
#define INKLING_MOE_LAUNCH_DOWN2 6
#define INKLING_MOE_PREFILL_LAUNCHES 7
// Packed prefill's SPEC_ID_WEIGHT_FORMAT ABI: Top and input-layout flag in low bits, graph rows in
// high bits; zero row bits retain the legacy 64-row fixture specialization.
#define INKLING_MOE_PREFILL_ROWS_SHIFT 16
#define INKLING_MOE_PREFILL_TOP_MASK 0x7fffu
#define INKLING_MOE_PREFILL_TOKEN_INPUT 0x8000u
// Gate/Up only: single-token expert jobs run on the direct kernel, not XMX.
#define INKLING_MOE_DIRECT_SINGLES 1
// Gather mode flags: input rows are tokens; short XMX operands initialize padding in registers.
#define INKLING_MOE_PACK_BY_TOKEN 1
#define INKLING_MOE_PACK_TIGHT_ROWS 2
// The packed 256-row Top-8 graph supplies an inverse canonical-row index per route.
#define INKLING_MOE_PACK_SCATTER 4
#define INKLING_MOE_PACK_TOKEN_INPUT 8
#define INKLING_MOE_SCATTER_TOP 8u
#define INKLING_MOE_SCATTER_SHAPE(rows, top) ((rows) == INKLING_DEFAULT_PREFILL_BATCH && (top) == INKLING_MOE_SCATTER_TOP)
// Token sampler: vocabulary tokens per workgroup and histogram bins per pass.
#define INKLING_SAMPLE_CHUNK 4096
#define INKLING_SAMPLE_BINS 64
#endif

