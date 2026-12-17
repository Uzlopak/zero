// The OpenCL baseline below uses 128 work-items. The handwritten SIMD8 kernel
// uses 64, keeping both halves of each 16-channel reduction in one subgroup.
// hc_combine with the next connection's hc_norm_f16 in the same pass: the residual row is updated, written,
// and normed into the matrix engine's FP16 operands without being read back from memory.
// residual[t][s][c] += block[t][c] * 2 * sigmoid(inject[t * stride + s]), as hc_combine computes it; then,
// as hc_norm_f16 computes them from the updated row: norms[row] = r = rsqrt(sum(x^2) / width + epsilon),
// words = the normed values (x * r) * w as FP16 pairs, and their FP16 rounding errors in low (hc_norm_f16
// with flags bit 1: the prompt path always takes both).
// One group of 128 per (token, stream) row, row = token * streams + stream, as hc_norm_f16; width = 2048.
// Work-item `lane` holds values lane + 128j (j < 16) and sums them in hc_norm_f16's order. Pair (2q, 2q + 1)
// sits in an even lane and the next one at the same j: for j and j + 1 the even lane packs the pair at j
// and the odd lane the pair at j + 1, each taking the other value from its neighbour (shuffle xor 1).
#pragma OPENCL EXTENSION cl_khr_fp16 : enable
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void hc_combine_norm_tile32(global float* residual, global const float* block, global const float* inject,
                            global const float* w, global uint* words, global uint* low, global float* norms,
                            uint width, uint streams, uint stride, float epsilon) {
  local float partial[8];
  const uint row = get_group_id(0), token = row / streams, stream = row - token * streams, lane = get_local_id(0);
  const uint base = row * width;
  const float gate = 2.0f / (1.0f + exp(-inject[token * stride + stream]));
  global float* xr = residual + base;
  global const float* br = block + token * width;
  global const float* wr = w + stream * width;
  float v[16];
  #pragma unroll
  for (uint j = 0; j < 16; ++j) v[j] = xr[lane + j * 128] + br[lane + j * 128] * gate;
  #pragma unroll
  for (uint j = 0; j < 16; ++j) xr[lane + j * 128] = v[j];
  float square = 0.0f;
  #pragma unroll
  for (uint j = 0; j < 16; ++j) square += v[j] * v[j];
  const float sum = sub_group_reduce_add(square);
  if (get_sub_group_local_id() == 0) partial[get_sub_group_id()] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  float total = 0.0f;
  // 128 work-items are 8 subgroups of 16: a constant count, unrolled, reads the partials in one SLM block and adds
  // them in the same order.
  #pragma unroll
  for (uint s = 0; s < 8; ++s) total += partial[s];
  const float scale = native_rsqrt(total / (float)width + epsilon);
  if (lane == 0) norms[row] = scale;
  const uint wide = streams * width;
  // Pair index, its first value / 2: (lane - odd + (j + odd) * 128) / 2 = first + 64 j, first = lane / 2 + 64 odd,
  // so the per-lane part is computed once.
  const uint odd = lane & 1, first = (lane >> 1) + odd * 64;
  #pragma unroll
  for (uint j = 0; j < 16; j += 2) {
    const float other = intel_sub_group_shuffle_xor(odd ? v[j] : v[j + 1], 1u);
    const uint at = first + j * 64;
    const float2 x = odd ? (float2)(other, v[j + 1]) : (float2)(v[j], other);
    const float2 value = x * scale * vload2(at, wr);
    half rounded[2];
    vstore_half2(value, 0, rounded);
    // Channel / 2 selects the FP16 pair word, channel & 1 its half. The word is
    // placed in the same eight-token tile as hc_norm_f16_tiled, without changing its bits.
    const uint pair = stream * (width / 2) + at;
    const uint dest = (token / 8) * (wide * 4) + (pair / 16) * 128 + (token % 8) * 16 + pair % 16;
    words[dest] = as_uint(vload2(0, rounded));
    half error[2];
    vstore_half2(value - vload_half2(0, rounded), 0, error);
    low[dest] = as_uint(vload2(0, error));
  }
}
