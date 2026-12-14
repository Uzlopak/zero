// ze-options:
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
// Cache-only MTP join: grid (four streams, tokens), 128 work-items per group.
// Each group uses mtp_join's exact norm/FMA/reduction order once for a full stream.
// Rows are [token][stream][norm(e)*enorm, norm(h)*hnorm], each 2*width FP32 values.
// Within each 32-channel block, stores transpose [lane][component] to [component][lane].
// dense_q5k_m16_packed consumes this lossless layout directly. Width is a multiple
// of 256 for the MTP cache; every buffer fits A32 addressing.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void mtp_join_m_packed(global const float* e, global const float* h, global const float* enorm, global const float* hnorm,
                     global float* joined, uint width, float epsilon) {
  const uint parts = 1, s = get_group_id(0) / parts, part = get_group_id(0) % parts, lane = get_local_id(0);
  const uint token=get_group_id(1);
  e+=token*width;
  h+=token*4*width;
  joined+=token*8*width;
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
  // Sixteen native SIMD8 subgroups: lane zero writes word sg in each contiguous
  // 16-word array. The subsequent uniform reads broadcast the same reduction order.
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
    // SIMD8 lane l writes words l+8*c: the original channel 4*l+c.
    // Each 32-channel block is transposed losslessly for the EH block loads.
    intel_sub_group_block_write4((global uint*)(out+(i&~31u)),
        as_uint4(vload4(0,e+i)*re*vload4(0,enorm+i)));
    intel_sub_group_block_write4((global uint*)(out+width+(i&~31u)),
        as_uint4(vload4(0,hs+i)*rh*vload4(0,ws+i)));
  }
}
