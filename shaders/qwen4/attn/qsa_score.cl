// QSA block scores for each token of a run (src/qwen4/reference/qwen4_qsa.hpp): score[b] = sum over the 4 heads of
// max(q_h . pooled_b, 0) for the token's visible blocks b < (position + 1) / 4, written only when the token
// selects (it sees more than `blocks` blocks). Grid z = token: steps holds the run's per-token entries
// {position, ...}, 16 bytes each; q[token] its four normed, rotated query heads (qsa_keys); scores[token] a row of
// `stride` floats. Each subgroup of 8 scores one block at a time: lane l holds the float4 columns l, l + 8, l + 16,
// l + 24 of every head and reads the same columns of the block's key, 128 contiguous bytes a read across the
// lanes. The 16 subgroups of every group stride over the blocks.
#define HEADS 4
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void qsa_score(global const float4* q, global const float4* pooled, global float* scores,
                      global const uint* steps, uint blocks, uint stride) {
  const uint token = get_group_id(2), lane = get_sub_group_local_id();
  const uint visible = (steps[token * 4] + 1) / 4;
  if (visible <= blocks) return;
  q += token * HEADS * 32;
  scores += token * stride;
  float4 query[HEADS * 4];
  #pragma unroll
  for (uint h = 0; h < HEADS; ++h)
    #pragma unroll
    for (uint c = 0; c < 4; ++c) query[h * 4 + c] = q[h * 32 + c * 8 + lane];
  #pragma nounroll
  for (uint b = get_group_id(0) * 16 + get_sub_group_id(); b < visible; b += get_num_groups(0) * 16) {
    float part[HEADS] = {0.0f, 0.0f, 0.0f, 0.0f};
    #pragma unroll
    for (uint c = 0; c < 4; ++c) {
      const float4 key = pooled[b * 32 + c * 8 + lane];
      #pragma unroll
      for (uint h = 0; h < HEADS; ++h) part[h] += dot(key, query[h * 4 + c]);
    }
    float score = 0.0f;
    #pragma unroll
    for (uint h = 0; h < HEADS; ++h) score += fmax(sub_group_reduce_add(part[h]), 0.0f);
    if (lane == 0) scores[b] = score;
  }
}
