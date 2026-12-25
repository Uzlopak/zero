// Temperature and top-p token sampling over one row of logits, in passes selected by `mode`.
// d = (peak - logit) / temperature >= 0, so its FP32 bit pattern orders like its value; the mass of a token is exp(-d).
// Six histogram+narrow passes find the bit pattern of the largest kept d, 6 bits at a time; the nucleus is every d below it plus
// enough of the lowest ids at it. The draw then walks that set in id order. All sums use a fixed order.
// mode 0 init, 1 histogram (group x scans the 4096 ids of chunk x), 2 narrow, 3 mass (inside mass and ties per chunk), 4 choose
// (the chunk holding the draw), 5 pick (the token in that chunk). 128 work-items = 16 native subgroups of 8.
// state words: argmax (int, written by the greedy merge), peak, lo, shift, below, cutoff, chosen, quota, residual.
// params: inverse_fraction, top_p, draw (floats) and inverse_exponent (int), see sample_params().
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
kernel void sample(global const float* logits, global uint* state, global float* partial, global const uint* params,
                   global int* result, uint vocab, uint mode) {
  // Match the verifier's row slots without changing the scalar reduction or draw order.
  const size_t row = get_group_id(1);
  logits += row * vocab;
  state += row * 16;
  partial += row * ((vocab - 1) / CHUNK + 1) * BINS;
  params += row * 4;
  result += row * 4;
  // Lane rows 65 floats apart: a SIMD8 access to eight lanes' rows then spreads over the banks (64 would put them on one).
  local float bins[128 * ROW];
  local float bin_total[BINS], group_inside[16];
  local uint group_ties[16], distances[CHUNK];
  const uint lane = get_local_id(0), group = get_group_id(0), groups = (vocab + CHUNK - 1) / CHUNK;
  const float inverse_fraction = as_float(params[0]), top_p = as_float(params[1]), draw = as_float(params[2]);
  const int inverse_exponent = (int)params[3];
  const float peak = as_float(state[1]);
  if (mode == 0) {
    if (lane != 0) return;
    const int argmax = (int)state[0];
    state[1] = as_uint(argmax < 0 ? 0.0f : logits[argmax]);
    state[2] = 0; state[3] = FIRST_SHIFT; state[4] = as_uint(0.0f); state[5] = as_uint(0.0f);
  } else if (mode == 1) {
    #pragma nounroll
    for (uint b = 0; b < BINS; ++b) bins[lane * ROW + b] = 0.0f;
    const uint first = group * CHUNK, end = min(first + CHUNK, vocab), lo = state[2], shift = state[3];
    // Each lane owns one private histogram row, so no addition races.
    #pragma nounroll
    for (uint id = first + lane; id < end; id += 128) {
      const uint bits = distance_bits(logits, peak, inverse_fraction, inverse_exponent, id);
      if (bits >= INF_BITS || bits < lo) continue;
      const uint bin = (bits - lo) >> shift;
      if (bin < BINS) bins[lane * ROW + bin] += mass(bits);
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    if (lane >= BINS) return;
    float sum = 0.0f;
    #pragma nounroll
    for (uint row = 0; row < 128; ++row) sum += bins[row * ROW + lane];
    partial[group * BINS + lane] = sum;
  } else if (mode == 2) {
    if (lane < BINS) {
      float sum = 0.0f;
      #pragma nounroll
      for (uint g = 0; g < groups; ++g) sum += partial[g * BINS + lane];
      bin_total[lane] = sum;
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    if (lane != 0) return;
    const uint shift = state[3];
    if (shift == FIRST_SHIFT) {
      float total = 0.0f;
      for (uint b = 0; b < BINS; ++b) total += bin_total[b];
      state[5] = as_uint(top_p * total);
    }
    // First bin whose cumulative mass reaches the cutoff; rounding between passes may leave it just short: then the last occupied bin.
    float cumulative = as_float(state[4]), before_last = as_float(state[4]);
    uint chosen = 0, last = 0;
    bool found = false;
    for (uint b = 0; b < BINS && !found; ++b) {
      if (!(bin_total[b] > 0.0f)) continue;
      last = b;
      before_last = cumulative;
      if (cumulative + bin_total[b] >= as_float(state[5])) { chosen = b; found = true; }
      cumulative += bin_total[b];
    }
    state[4] = as_uint(before_last);
    state[2] += (found ? chosen : last) << shift;
    state[3] = shift >= 6 ? shift - 6 : 0;
  } else if (mode == 3) {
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
  } else if (mode == 4) {
    if (lane != 0) return;
    uint ties = 0;
    for (uint g = 0; g < groups; ++g) ties += as_uint(partial[2 * g + 1]);
    // Like the CPU nucleus, keep boundary ties only until the cutoff is reached.
    const float tie_mass = ties == 0 ? 0.0f : mass(state[2]);
    uint quota = 0;
    if (tie_mass > 0.0f) quota = (uint)clamp(ceil((as_float(state[5]) - as_float(state[4])) * native_recip(tie_mass)), 1.0f, (float)ties);
    float total = 0.0f;
    uint remaining = quota;
    for (uint g = 0; g < groups; ++g) {
      const uint take = min(as_uint(partial[2 * g + 1]), remaining);
      total += fma((float)take, tie_mass, partial[2 * g]);
      remaining -= take;
    }
    const float target = draw * total;
    float cumulative = 0.0f, before = 0.0f;
    remaining = quota;
    uint chosen = 0, chosen_quota = quota;
    for (uint g = 0; g < groups; ++g) {
      const uint take = min(as_uint(partial[2 * g + 1]), remaining);
      const float amount = fma((float)take, tie_mass, partial[2 * g]);
      if (amount > 0.0f) {
        chosen = g;
        chosen_quota = remaining;
        before = cumulative;
        if (target < cumulative + amount) break;
        cumulative += amount;
      }
      remaining -= take;
    }
    state[6] = chosen;
    state[7] = chosen_quota;
    state[8] = as_uint(target - before);
  } else if (mode == 5) {
    if ((int)state[0] < 0) { if (lane == 0) result[0] = -1; return; }
    const uint first = state[6] * CHUNK;
    #pragma nounroll
    for (uint i = lane; i < CHUNK; i += 128)
      distances[i] = first + i < vocab ? distance_bits(logits, peak, inverse_fraction, inverse_exponent, first + i) : INF_BITS;
    barrier(CLK_LOCAL_MEM_FENCE);
    if (lane != 0) return;
    const uint boundary = top_p >= 1.0f ? INF_BITS : state[2];
    uint quota = state[7];
    float residual = as_float(state[8]);
    int token = (int)state[0];
    for (uint i = 0; i < CHUNK; ++i) {
      const uint bits = distances[i];
      const bool tie = bits == boundary && bits < INF_BITS && quota != 0;
      if (tie) --quota;
      else if (bits >= boundary) continue;
      const float amount = mass(bits);
      if (!(amount > 0.0f)) continue;
      token = (int)(first + i);  // a draw rounded past the total ends on the last kept token
      if (residual < amount) break;
      residual -= amount;
    }
    result[0] = token;
  }
}
