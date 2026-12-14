// The sampler's exact mass/tie pass with only its own SLM allocation. The sixteen
// subgroup partials and their fixed FP32 reduction order match sample mode 3.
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
kernel void sample_mass(global const float* logits, global uint* state, global float* partial,
                        global const uint* params, global int* result, uint vocab, uint mode) {
  local float group_inside[16];
  local uint group_ties[16];
  const uint lane = get_local_id(0), group = get_group_id(0);
  const float inverse_fraction = as_float(params[0]), top_p = as_float(params[1]);
  const int inverse_exponent = (int)params[3];
  const float peak = as_float(state[1]);
    const uint first = group * CHUNK, end = min(first + CHUNK, vocab), boundary = top_p >= 1.0f ? INF_BITS : state[2];
    float inside = 0.0f;
    uint ties = 0;
    #pragma nounroll
    for (uint id = first + lane; id < end; id += 128) {
      const uint bits = distance_bits(logits, peak, inverse_fraction, inverse_exponent, id);
      if (bits < boundary) inside += mass(bits);
      else if (bits == boundary && bits < INF_BITS) ++ties;
    }
    inside = sum8(inside);
    ties = sub_group_reduce_add(ties);
    if (get_sub_group_local_id() == 0) { group_inside[get_sub_group_id()] = inside; group_ties[get_sub_group_id()] = ties; }
    barrier(CLK_LOCAL_MEM_FENCE);
    if (lane != 0) return;
    inside = 0.0f;
    ties = 0;
    for (uint s = 0; s < 16; s += 2) { inside += group_inside[s] + group_inside[s + 1]; ties += group_ties[s] + group_ties[s + 1]; }
    partial[2 * group] = inside;
    partial[2 * group + 1] = as_float(ties);
}
