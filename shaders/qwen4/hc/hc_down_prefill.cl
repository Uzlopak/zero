// ze-options:
// Up to 32 tokens, in panels of four. Reuse Q8 weights across the token tile.
// Apply the stream RMS only after summing all 16 parts in decode order.
#define R 8
#define PARTS 16
#define STREAMS 4
#define TOKENS 32
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void hc_down_prefill(global const float* restrict packed, global const float* restrict norms,
                           global const uint* restrict words, global const half* restrict scales,
                           global float* restrict y, uint m,
                           global float* restrict tiles, uint tiled) {
  // In assembly, native SIMD8 lane l stores token l%4 of row l/4 in a row pair.
  // Four words per token put adjacent parts in consecutive banks for d32x4.
  local float partial[2][PARTS / 4][R][TOKENS][4];
  const uint lane = get_sub_group_local_id(), part = get_sub_group_id(), first = get_group_id(0) * R;
  const uint row = lane;
  const uint start = get_group_id(1) * TOKENS;
  if (start >= m) return;
  const uint live = min(m - start, (uint)TOKENS);
  float total[2] = {0.0f, 0.0f};
  for (uint base = 0; base < STREAMS; base += 2) {
    if (base) barrier(CLK_LOCAL_MEM_FENCE);
    for (uint s = 0; s < 2; ++s) {
      const uint at = (base + s) * 2048 + part * 128;
      uint4 q[R];
      float d[R];
      for (uint r = 0; r < R; ++r) {
        // The last group has four gate rows. Duplicate their reads for the unused lanes.
        const uint col = (first + (first == 256 ? r % 4 : r)) * 8192 + at + lane * 16;
        q[r] = vload4(0, words + col / 4);
        d[r] = vload_half(col / 32, scales);
      }
      for (uint t = 0; t < live; ++t) {
        float16 a;
        for (uint j = 0; j < 16; ++j) a[j] = packed[(start + t) * 8192 + at + j * 8 + lane];
        for (uint r = 0; r < R; ++r) {
          float p = dot(convert_float4(as_char4(q[r].x)), a.s0123);
          p += dot(convert_float4(as_char4(q[r].y)), a.s4567);
          p += dot(convert_float4(as_char4(q[r].z)), a.s89ab);
          p += dot(convert_float4(as_char4(q[r].w)), a.scdef);
          const float sum = sub_group_reduce_add(p * d[r]);
          if (!lane) partial[s][part / 4][r][t][part % 4] = sum;
        }
      }
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    for (uint i = 0; i < 2; ++i) {
      const uint token = part + i * PARTS;
      if (token >= live) continue;
      for (uint s = 0; s < 2; ++s) {
        float sum = 0.0f;
        for (uint p = 0; p < PARTS; ++p) sum += partial[s][p / 4][row][token][p % 4];
        total[i] = fma(sum, norms[(start + token) * STREAMS + base + s], total[i]);
      }
    }
  }
  if (first + row >= 260) return;
  for (uint i = 0; i < 2; ++i) {
    const uint token = part + i * PARTS;
    if (token >= live) break;
    const float v = total[i] * 0.25f;
    const uint t = start + token, r = first + row;
    const float out = r < 256 ? v / (1.0f + exp(-v)) : v;
    // Tiles: value r of eight tokens side by side, for hc_up_mix_pack16. The gates always stay in y.
    if (tiled && r < 256) tiles[t / 8 * 2048 + r * 8 + t % 8] = out;
    else y[t * 260 + r] = out;
  }
}
