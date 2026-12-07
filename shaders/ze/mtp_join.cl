// The MTP block's input: per residual stream s, joined[s] = [norm(e) * enorm, norm(h[s]) * hnorm[s]], 2 * width
// values, norm(v) = v * rsqrt(sum(v^2) / width + epsilon) as hc_norm computes it. e is the next token's
// embedding (width values), h the trunk's [streams][width] residual. Four groups of 128 per stream (grid
// streams * 4): each norms e and h[s] over the whole width itself and writes a quarter of both halves.
// width is a multiple of 16. Float4 loads in unrolled loops keep several loads in flight per thread; with one
// load per iteration the kernel waited on each in turn (25 us against 8).
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void mtp_join(global const float* e, global const float* h, global const float* enorm, global const float* hnorm,
                     global float* joined, uint width, float epsilon) {
  const uint parts = 4, s = get_group_id(0) / parts, part = get_group_id(0) % parts, lane = get_local_id(0);
  global const float* hs = h + s * width;
  global const float* ws = hnorm + s * width;
  global float* out = joined + 2 * s * width;
  float4 se = 0.0f, sh = 0.0f;
  #pragma unroll 4
  for (uint i = 4 * lane; i < width; i += 512) {
    const float4 a = vload4(0, e + i), b = vload4(0, hs + i);
    se = fma(a, a, se);
    sh = fma(b, b, sh);
  }
  // Sixteen subgroups of 8 per group.
  local float partial[2][16];
  const float te = sub_group_reduce_add(se.x + se.y + se.z + se.w), th = sub_group_reduce_add(sh.x + sh.y + sh.z + sh.w);
  if (get_sub_group_local_id() == 0) {
    partial[0][get_sub_group_id()] = te;
    partial[1][get_sub_group_id()] = th;
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  float total_e = 0.0f, total_h = 0.0f;
  for (uint g = 0; g < 16; ++g) {
    total_e += partial[0][g];
    total_h += partial[1][g];
  }
  const float re = native_rsqrt(total_e / (float)width + epsilon), rh = native_rsqrt(total_h / (float)width + epsilon);
  const uint span = width / parts, first = part * span;
  #pragma unroll 4
  for (uint i = first + 4 * lane; i < first + span; i += 512) {
    vstore4(vload4(0, e + i) * re * vload4(0, enorm + i), 0, out + i);
    vstore4(vload4(0, hs + i) * rh * vload4(0, ws + i), 0, out + width + i);
  }
}
