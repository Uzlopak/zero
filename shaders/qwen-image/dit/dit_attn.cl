// ze-options: -cl-intel-256-GRF-per-thread
// Attention of heads of 128 on the matrix engine, a subgroup of 8 per (head, 8 queries), lane = query, over two
// key sources in dit_qkv's layouts: the text prefix (prefix_count keys), then the image (image_count keys; 0 in
// the prefix pass). causal: a query sees prefix keys up to its own index. Query head h reads key head h / group. The softmax runs along the keys 16 at
// a time: a new maximum rescales what has been summed. out[token][heads * 128] is FP32.
// Grid (query tiles, heads). Stateful addressing.
#pragma OPENCL EXTENSION cl_intel_subgroup_matrix_multiply_accumulate : enable
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void dit_attn(global const uint* restrict q, global const uint* restrict prefix_k, global const uint* restrict prefix_v,
                     global const uint* restrict image_k, global const uint* restrict image_v, global float* restrict out,
                     uint width, uint queries, uint query_tiles, uint prefix_count, uint prefix_tiles, uint image_count,
                     uint image_tiles, uint causal, uint group_size) {
  const uint key_head = get_group_id(1) / group_size;
  const uint tile = get_group_id(0), head = get_group_id(1), lane = get_sub_group_local_id();
  const int query = (int)(tile * 8 + lane);
  int8 query_block[8];
  #pragma unroll
  for (uint g = 0; g < 8; ++g)
    query_block[g] = as_int8(intel_sub_group_block_read8(q + (((size_t)head * query_tiles + tile) * 8 + g) * 64));
  float8 acc[16];
  #pragma unroll
  for (uint c = 0; c < 16; ++c) acc[c] = (float8)(0.0f);
  float peak = -1e30f, total = 0.0f;
  const float scale = 0.08838834764831845f;  // 1 / sqrt(128)
  #pragma unroll 1
  for (uint source = 0; source < 2; ++source) {
    global const uint* keys = source ? image_k : prefix_k;
    global const uint* values = source ? image_v : prefix_v;
    const uint count = source ? image_count : prefix_count, tiles = source ? image_tiles : prefix_tiles;
    for (uint group = 0; group * 16 < count; ++group) {
      float8 score[2];
      #pragma unroll
      for (uint half_ = 0; half_ < 2; ++half_) {
        global const uint* key = keys + ((size_t)key_head * tiles + group * 2 + half_) * 512;
        float8 sum = (float8)(0.0f);
        #pragma unroll
        for (uint g = 0; g < 8; ++g)
          sum = intel_sub_group_f16_f16_matrix_mad_k16(as_int8(intel_sub_group_block_read8(key + g * 64)), query_block[g], sum);
        // Element = key, lane = query. Keys past the end, and past a causal query, get no weight.
        const int first = (int)(group * 16 + half_ * 8);
        const int8 index = (int8)(first) + (int8)(0, 1, 2, 3, 4, 5, 6, 7);
        int8 seen = index < (int8)((int)count);
        if (causal) seen &= index <= (int8)(query);
        score[half_] = select((float8)(-1e30f), sum * scale, seen);
      }
      const float8 highest = fmax(score[0], score[1]);
      const float4 h4 = fmax(highest.lo, highest.hi);
      const float2 h2 = fmax(h4.lo, h4.hi);
      const float next = max(peak, max(h2.x, h2.y));
      const float shrink = exp(peak - next);
      peak = next;
      const float8 p0 = native_exp(score[0] - next), p1 = native_exp(score[1] - next);
      const float8 both = p0 + p1;
      const float4 b4 = both.lo + both.hi;
      total = total * shrink + b4.x + b4.y + b4.z + b4.w;
      const int8 weights = as_int8(convert_half16_rte((float16)(p0, p1)));
      global const uint* tiles_v = values + ((size_t)key_head * (tiles / 2) + group) * 1024;
      #pragma unroll
      for (uint c = 0; c < 16; ++c)
        acc[c] = intel_sub_group_f16_f16_matrix_mad_k16(as_int8(intel_sub_group_block_read8(tiles_v + c * 64)), weights,
                                                        acc[c] * shrink);
    }
  }
  if ((uint)query >= queries) return;
  const float inverse = 1.0f / total;
  global float* to = out + (size_t)query * width + head * 128;
  // Lane = query, element = channel.
  #pragma unroll
  for (uint c = 0; c < 16; ++c) vstore8(acc[c] * inverse, c, to);
}
