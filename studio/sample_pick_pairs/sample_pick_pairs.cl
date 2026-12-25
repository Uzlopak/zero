// Cache exact FP32 masses in parallel, then keep sample mode 5's sequential
// tie handling and residual subtraction unchanged. No probability approximation.
#pragma OPENCL FP_CONTRACT OFF
#define CHUNK 4096
#define BINS 64
#define ROW (BINS + 1)
#define INF_BITS 0x7f800000u
#define FIRST_SHIFT 25u

float sum8(float v) {
  float a[8];
  for (uint l = 0; l < 8; ++l) a[l] = intel_sub_group_shuffle(v, l);
  return ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
}

// exp(-d) is lowered as exp2(x * log2 e).
float mass(uint bits) { return native_exp2((-as_float(bits)) * 1.44269504f); }

uint distance_bits(global const float* logits, float peak, float inverse_fraction, int inverse_exponent, uint id) {
  const float score = logits[id];
  if (isinf(score)) return INF_BITS;
  if (score == peak) return 0u;  // both signs of zero share the peak's key
  float diff;
  int shift = inverse_exponent;
  if (score < 0.0f && peak > 0.0f && max(peak, -score) >= 1.7e38f) {
    diff = peak * 0.5f - score * 0.5f;
    ++shift;
  } else {
    diff = peak - score;
  }
  int exponent;
  const float fraction = frexp(diff, &exponent) * inverse_fraction;
  exponent += shift;
  // At exponent > 10 the mass rounds to zero; at the other extreme the scaled distance rounds to zero in FP32.
  if (exponent > 10) return INF_BITS;
  if (exponent < -149) return 0u;
  return as_uint(ldexp(fraction, exponent));
}

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void sample_pick_pairs(global const float* logits, global uint* state, global float* partial,
                        global const uint* params, global int* result, uint vocab, uint mode) {
  local ulong cached[CHUNK];
  const uint lane = get_local_id(0);
  const float inverse_fraction = as_float(params[0]), top_p = as_float(params[1]);
  const int inverse_exponent = (int)params[3];
  const float peak = as_float(state[1]);
  // Native SIMD8 lane l writes the two words 2*(base+l) and 2*(base+l)+1;
  // a subgroup covers sixteen contiguous bank words. Lane 0 reads each pair
  // in one volatile 64-bit SLM access, in the original token order.
    if ((int)state[0] < 0) { if (lane == 0) result[0] = -1; return; }
    const uint first = state[6] * CHUNK;
    #pragma nounroll
    for (uint i = lane; i < CHUNK; i += 128) {
      const uint bits = first + i < vocab ? distance_bits(logits, peak, inverse_fraction, inverse_exponent, first + i) : INF_BITS;
      cached[i] = as_ulong((uint2)(bits, as_uint(mass(bits))));
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    if (lane != 0) return;
    const uint boundary = top_p >= 1.0f ? INF_BITS : state[2];
    uint quota = state[7];
    float residual = as_float(state[8]);
    int token = (int)state[0];
    for (uint i = 0; i < CHUNK; ++i) {
      const uint2 entry = as_uint2(((volatile local ulong*)cached)[i]);
      const uint bits = entry.x;
      const bool tie = bits == boundary && bits < INF_BITS && quota != 0;
      if (tie) --quota;
      else if (bits >= boundary) continue;
      const float amount = as_float(entry.y);
      if (!(amount > 0.0f)) continue;
      token = (int)(first + i);  // a draw rounded past the total ends on the last kept token
      if (residual < amount) break;
      residual -= amount;
    }
    result[0] = token;
}
