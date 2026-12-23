// Qwen4 per-stream RMS norm: one group of 32 per stream.
// y[s][i] = x[s][i] * rsqrt(sum(x[s]^2) / width + epsilon) * w[s][i]. width is a multiple of 128, below 65,536.
// The sum keeps 128 chains, value i in chain i % 128. Each of the four threads has 32 neighbouring chains, one block load for every
// 128 values. The hand-kept assembly holds a thread's 512 values of a 2,048-wide row in registers instead of loading x twice.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(32, 1, 1)))
kernel void hc_norm(global const float* x, global const float* w, global float* y, uint width, float epsilon, uint streams) {
  // Groups past `streams` are later tokens: the same weights again.
  const uint base = get_group_id(0) * width, first = get_sub_group_id() * 32;
  global const uint* in = (global const uint*)(x + base + first);
  global const uint* weights = (global const uint*)(w + (get_group_id(0) % streams) * width + first);
  global uint* out = (global uint*)(y + base + first);
  float4 square = 0.0f;  // chains lane, lane + 8, lane + 16 and lane + 24 of the thread
  for (uint i = 0; i < width; i += 128) {
    const float4 v = as_float4(intel_sub_group_block_read4(in + i));
    square = fma(v, v, square);
  }
  local float partial[8];
  partial[2 * get_sub_group_id()] = sub_group_reduce_add(square.s0 + square.s1);
  partial[2 * get_sub_group_id() + 1] = sub_group_reduce_add(square.s2 + square.s3);
  barrier(CLK_LOCAL_MEM_FENCE);
  float total = 0.0f;
  #pragma unroll
  for (uint s = 0; s < 8; ++s) total += partial[s];
  const float scale = native_rsqrt(total / (float)width + epsilon);
  for (uint i = 0; i < width; i += 128)
    intel_sub_group_block_write4(out + i, as_uint4(as_float4(intel_sub_group_block_read4(in + i)) * scale *
                                                   as_float4(intel_sub_group_block_read4(weights + i))));
}
