// DFlash 2's block attention: query head h of block row r, at position p = position[0] + r, attends the context
// positions [max(0, p - window + 1), position[0]) from a ring (position c at row c % ring, kv_heads * 128 floats) and the
// block's own keys 0..r (all of them when not causal), softmax over scale 1/sqrt(128). GQA: head h reads KV head
// h / (heads / kv_heads). window + rows <= 2056 keys; ring >= 128. Grid (heads, rows), 128 items in 16 subgroups of 8:
// item i scores keys i, i + 128, ... with the query held in local memory, the softmax reduces inside each subgroup and then
// across the 16 partial results, and item d sums the values of dimension d in two independent chains. The ring row of a key
// advances by a wrapped add, not a division.
#define MAX_KEYS 2056
inline uint wrap(uint index, uint ring) { return index >= ring ? index - ring : index; }
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void dflash2_attn_ze(global const float* q, global const float* block_k, global const float* block_v,
                            global const float* ring_k, global const float* ring_v, global float* out,
                            global const uint* position, uint heads, uint kv_heads, uint window, uint ring, uint causal,
                            uint rows) {
  const uint lane = get_local_id(0), h = get_group_id(0), r = get_group_id(1);
  const uint sub = get_sub_group_id(), in_sub = get_sub_group_local_id();
  const uint kvd = kv_heads * 128, g = h / (heads / kv_heads), pos = position[0], p = pos + r;
  const uint first = p + 1 > window ? p + 1 - window : 0;
  const uint context = pos > first ? pos - first : 0, own = causal ? r + 1 : rows, total = context + own;
  local float score[MAX_KEYS];
  local float query[128];
  local float partial[16];
  query[lane] = q[((ulong)r * heads + h) * 128 + lane];
  barrier(CLK_LOCAL_MEM_FENCE);
  float top = -INFINITY;
  uint at = (first + lane) % ring;   // the one division: this item's first key's ring row; the next is 128 on
  const uint step = 128 % ring;
  for (uint j = lane; j < total; j += 128, at = wrap(at + step, ring)) {
    global const float* key = j < context ? ring_k + (ulong)at * kvd + g * 128
                                          : block_k + (ulong)(j - context) * kvd + g * 128;
    float4 a = 0.0f, b = 0.0f;
    #pragma unroll
    for (uint d = 0; d < 128; d += 8) {
      a = fma(vload4(0, query + d), vload4(0, key + d), a);
      b = fma(vload4(0, query + d + 4), vload4(0, key + d + 4), b);
    }
    const float dot = (a.x + a.y + a.z + a.w) + (b.x + b.y + b.z + b.w);
    score[j] = dot * 0.088388347648318447f;   // 1 / sqrt(128)
    top = fmax(top, score[j]);
  }
  top = sub_group_reduce_max(top);
  if (in_sub == 0) partial[sub] = top;
  barrier(CLK_LOCAL_MEM_FENCE);
  float maximum = partial[0];
  #pragma unroll
  for (uint i = 1; i < 16; ++i) maximum = fmax(maximum, partial[i]);
  barrier(CLK_LOCAL_MEM_FENCE);
  float sum = 0.0f;
  for (uint j = lane; j < total; j += 128) {
    score[j] = exp(score[j] - maximum);
    sum += score[j];
  }
  sum = sub_group_reduce_add(sum);
  if (in_sub == 0) partial[sub] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  float denominator = 0.0f;
  #pragma unroll
  for (uint i = 0; i < 16; ++i) denominator += partial[i];
  const float inverse = 1.0f / denominator;
  float acc0 = 0.0f, acc1 = 0.0f;
  uint row = first % ring;
  uint j = 0;
  for (; j + 2 <= context; j += 2) {
    const uint next = wrap(row + 1, ring);
    acc0 = fma(score[j], ring_v[(ulong)row * kvd + g * 128 + lane], acc0);
    acc1 = fma(score[j + 1], ring_v[(ulong)next * kvd + g * 128 + lane], acc1);
    row = wrap(next + 1, ring);
  }
  if (j < context) acc0 = fma(score[j++], ring_v[(ulong)row * kvd + g * 128 + lane], acc0);
  global const float* values = block_v + g * 128 + lane;
  for (uint i = 0; i + 2 <= own; i += 2, j += 2) {
    acc0 = fma(score[j], values[(ulong)i * kvd], acc0);
    acc1 = fma(score[j + 1], values[(ulong)(i + 1) * kvd], acc1);
  }
  if (own & 1) acc0 = fma(score[total - 1], values[(ulong)(own - 1) * kvd], acc0);
  out[((ulong)r * heads + h) * 128 + lane] = (acc0 + acc1) * inverse;
}
