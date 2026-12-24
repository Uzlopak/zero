// ze-options:
// Single-token GDN projection plus HC combine. A SIMD8 subgroup computes two
// rows and keeps the lower and upper halves of each sum16 in separate vectors.
// Weights and scales as pack_q8_tiles gives them: rows in tiles of eight, 128-byte weight pieces and 16-byte scale pieces by turns.
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
float sum8(float x) {
  float v[8];
  for (uint l = 0; l < 8; ++l) v[l] = sub_group_broadcast(x, l);
  return ((v[0] + v[1]) + (v[2] + v[3])) + ((v[4] + v[5]) + (v[6] + v[7]));
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void gdn_proj(global const float* restrict x, global const uint* restrict words,
                     global const uint* restrict scales, global float* restrict residual,
                     global const float* restrict inject) {
  const uint lane = get_sub_group_local_id(), first = get_group_id(0) * 32 + get_sub_group_id() * 2;
  float sums[2][2] = {{0.f, 0.f}, {0.f, 0.f}};
  const uint order[16] = {7,6,5,4,3,2,1,0,11,10,9,8,15,14,13,12};
  for (uint tile = 0; tile < 16; ++tile) {
    for (uint h = 0; h < 2; ++h) {
      const uint panel = tile * 16 + h * 8 + lane;
      const float16 a = vload16(panel, x);
      for (uint r = 0; r < 2; ++r) {
        const uint row = first + r, rows = row / 8 * 8 * 256;
        const char16 b = as_char16(vload4(rows + panel / 8 * 64 + row % 8 * 8 + lane, words));
        const float scale = vload_half(rows / 2 + tile * 64 + row % 8 * 8 + h * 4 + lane / 2, (global const half*)scales);
        float dot = (float)b[7] * a[7];
        for (uint j = 1; j < 16; ++j) dot = fma((float)b[order[j]], a[order[j]], dot);
        sums[r][h] = fma(dot, scale, sums[r][h]);
      }
    }
  }
  const float y0 = sum8(sums[0][0]) + sum8(sums[0][1]);
  const float y1 = sum8(sums[1][0]) + sum8(sums[1][1]);
  const uint stream = lane / 2, at = stream * 2048 + first + (lane & 1);
  residual[at] = fma((lane & 1) ? y1 : y0, 2.f / (1.f + exp(-inject[stream])), residual[at]);
}
