// QSA indexer keys and queries for a run of tokens (src/reference/qsa.hpp). One workgroup of 128 work-items per token
// (group x), work-item i owning dimension i of the 128-wide indexer heads. step = {position, tokens, epsilon,
// rope_base}: token t of the run sits at position + t; q[t] holds q_proj's four heads (512 values), k[t] k_proj's
// raw key (128). For token t:
//  - the raw key goes to keys[position][i];
//  - when the token selects (more than `blocks` complete blocks are visible), each query head is RMS-normed with
//    q_norm and rotated to the position, in place;
//  - when the token completes a block of 4, the block's pooled key: the mean of its four raw keys (summed in
//    order, then / 4), RMS-normed with k_norm and rotated to the block's first position, goes to pooled[block][i].
//    Keys of this run come from k, earlier ones from keys, so no workgroup reads what another writes.
// Rotation: the first `rope` dimensions, pair j with j + rope / 2 (as attn_prep), with the precise pow and sincos:
// positions run far past the indexer budget, where the native forms lose the angle. The rows of a token (its four
// query heads, then the block it completes) share one loop so the math library is inlined once.
#define WIDTH 128
#define HEADS 4
#define POOL 4
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void vision_qsa_keys(global float* q, global const float* k, global float* keys, global float* pooled,
                     global const float* q_norm, global const float* k_norm, global const uint* step, uint rope,
                     uint blocks, global const uint4* positions) {
  const uint i = get_local_id(0), t = get_group_id(0);
  const uint first = step[0];
  if (t >= step[1]) return;
  const float epsilon = as_float(step[2]), base = as_float(step[3]);
  const uint position = first + t, start = position + 1 - POOL;
  const uint half_dims = rope / 2, partner = i < half_dims ? i + half_dims : i - half_dims;
  // Two buffers, alternating by row: a row writes the buffer the row two before it read, and every work-item
  // finished reading it before passing the previous row's barriers, so the loop needs no barrier at its end.
  local float partial[2][16];
  local float normed[2][WIDTH];
  keys[position * WIDTH + i] = k[t * WIDTH + i];
  // Rows: the query heads, only when the token selects, then the block it completes. Uniform per workgroup.
  const uint from = (position + 1) / POOL > blocks ? 0 : HEADS;
  const uint rows = (position + 1) % POOL == 0 ? HEADS + 1 : HEADS;
  // No rows (the token neither selects nor completes a block): return before the frequency's pow.
  if (from >= rows) return;
  // This dimension's rotation frequency (its pair's), as ref_rope: base^(-2 pair / rope). Only i < rope uses
  // it, so the pair is i or i - half_dims, without a division.
  const float frequency =
      i < rope ? pow(base, -2.0f * (float)(i < half_dims ? i : i - half_dims) / (float)rope) : 0.0f;
  #pragma nounroll
  for (uint r = from; r < rows; ++r) {
    const uint buffer = r & 1;
    const bool head = r < HEADS;
    float v = 0.0f;
    if (head) {
      v = q[(t * HEADS + r) * WIDTH + i];
    } else {
      #pragma unroll
      for (uint m = 0; m < POOL; ++m) {
        const uint at = start + m;
        v += at >= first ? k[(at - first) * WIDTH + i] : keys[at * WIDTH + i];
      }
      v = v / (float)POOL;
    }
    // RMS norm over the 128 work-items: subgroup sums, then the 16 subgroups in order.
    const float square = sub_group_reduce_add(v * v);
    if (get_sub_group_local_id() == 0) partial[buffer][get_sub_group_id()] = square;
    barrier(CLK_LOCAL_MEM_FENCE);
    float total = 0.0f;
    for (uint s = 0; s < 16; ++s) total += partial[buffer][s];
    const float x = v * (1.0f / sqrt(total / (float)WIDTH + epsilon)) * (head ? q_norm[i] : k_norm[i]);
    normed[buffer][i] = x;
    barrier(CLK_LOCAL_MEM_FENCE);
    float result = x;
    if (i < rope) {
      float c;
      // A pooled key uses the first physical slot of its four-token block.
      const uint axis = (i < half_dims ? i : i - half_dims) % 3;
      const float s = sincos((float)positions[head ? position : start][axis] * frequency, &c);
      result = x * c + (i < half_dims ? -normed[buffer][partner] : normed[buffer][partner]) * s;
    }
    if (head) q[(t * HEADS + r) * WIDTH + i] = result;
    else pooled[start / POOL * WIDTH + i] = result;
  }
}
