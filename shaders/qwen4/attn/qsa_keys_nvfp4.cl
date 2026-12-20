// ze-options:
// qsa_keys for the NVFP4 cache mode: the indexer's keys and queries are stored as unscaled E4M3, as vLLM's fp8
// indexer cache keeps them (its Q and compressed K are RMS-normed first, so they sit far inside E4M3's range).
// Identical to qsa_keys (read its comment) except that the query rows leave rounded to E4M3, still as floats, and
// the pooled key leaves as one E4M3 byte per dimension: pooled[block][128] bytes, 128 B a block instead of 512. A
// value goes to the nearest E4M3, ties to even, saturating at 448 (qwen4_e4m3_encode is the CPU form).
#define WIDTH 128
#define HEADS 4
#define POOL 4
// The E4M3 byte nearest x. Magnitudes under 2^-6 are subnormal: units of 2^-9, rint rounds to even. Normals round
// the float's 23-bit mantissa to 3 bits (add half and the lowest kept bit - 1, drop 20 bits), the carry moving
// into the exponent; rebiasing 127 -> 7 subtracts 120 << 23. 0x7E (448) is the top code. NaN is 0x7F.
uchar e4m3_encode(float x) {
  const uint bits = as_uint(x), sign = (bits >> 24) & 0x80u, magnitude = bits & 0x7FFFFFFFu;
  if (magnitude > 0x7F800000u) return 0x7F;
  uint code;
  if (magnitude < 0x3C800000u) {
    code = (uint)rint(as_float(magnitude) * 512.0f);
  } else {
    code = min((magnitude + 0x7FFFFu + ((magnitude >> 20) & 1u) - (120u << 23)) >> 20, 0x7Eu);
  }
  return (uchar)(sign | code);
}
// The value of an E4M3 byte: the exponent and mantissa bits placed as a float's (a denormal when the exponent is 0)
// scaled by 2^120 give 2^(e - 7) * (1 + m / 8), or m * 2^-9 for the subnormals. 0x7F and 0xFF are NaN.
float e4m3_value(uint byte) {
  const float value = as_float((byte & 0x7Fu) << 20) * 0x1p120f;
  return (byte & 0x7Fu) == 0x7Fu ? NAN : (byte & 0x80u ? -value : value);
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void qsa_keys_nvfp4(global float* q, global const float* k, global float* keys, global uchar* pooled,
                     global const float* q_norm, global const float* k_norm, global const uint* step, uint rope,
                     uint blocks
#ifdef VISION
                     , global const uint4* positions
#endif
                     ) {
  const uint i = get_local_id(0), t = get_group_id(0);
  const uint first = step[0];
  if (t >= step[1]) return;
  const float epsilon = as_float(step[2]), base = as_float(step[3]);
  const uint position = first + t, start = position + 1 - POOL;
  const uint half_dims = rope / 2, partner = i < half_dims ? i + half_dims : i - half_dims;
  // Two buffers, alternating by row: a row writes the buffer the row two before it read, and every work-item
  // finished reading it before passing the previous row's barriers, so the loop needs no barrier at its end.
  local float partial[2][16];
  local float normed[2][WIDTH];
  keys[position * WIDTH + i] = k[t * WIDTH + i];
  // Rows: the query heads, only when the token selects, then the block it completes. Uniform per workgroup.
  const uint from = (position + 1) / POOL > blocks ? 0 : HEADS;
  const uint rows = (position + 1) % POOL == 0 ? HEADS + 1 : HEADS;
  // No rows (the token neither selects nor completes a block): return before the frequency's pow.
  if (from >= rows) return;
  // This dimension's rotation frequency (its pair's), as ref_rope: base^(-2 pair / rope). Only i < rope uses
  // it, so the pair is i or i - half_dims, without a division.
  const float frequency =
      i < rope ? pow(base, -2.0f * (float)(i < half_dims ? i : i - half_dims) / (float)rope) : 0.0f;
  // The rotation of the heads (angle = position * frequency) and of the pooled key (angle = start * frequency) does
  // not depend on the row's data, and the four heads share an angle: cos and sin are computed once per angle, the
  // math library's inlined code once (a two-trip loop), not once per row.
  // Scalars, not an array: a loop-indexed array lives in private memory.
  float head_cos = 0.0f, head_sin = 0.0f, pooled_cos = 0.0f, pooled_sin = 0.0f;
  #pragma nounroll
  for (uint a = 0; a < 2; ++a) {
    if ((a == 0 ? from < HEADS : rows > HEADS) && i < rope) {
      float c;
      // The pooled key rotates at the block's first slot, even across chunks.
      const uint at = a == 0 ? position : start;
#ifdef VISION
      const uint coordinate = positions[at][(i < half_dims ? i : i - half_dims) % 3];
#else
      const uint coordinate = at;
#endif
      const float s = sincos((float)coordinate * frequency, &c);
      if (a == 0) { head_cos = c; head_sin = s; } else { pooled_cos = c; pooled_sin = s; }
    }
  }
  #pragma nounroll
  for (uint r = from; r < rows; ++r) {
    const uint buffer = r & 1;
    const bool head = r < HEADS;
    float v = 0.0f;
    if (head) {
      v = q[(t * HEADS + r) * WIDTH + i];
    } else {
      #pragma unroll
      for (uint m = 0; m < POOL; ++m) {
        const uint at = start + m;
        // Both loads, then a value select: a select between two pointers would be one stateless load. The unused
        // one is in range (index 0 of k; keys up to this position), only discarded.
        const float current = k[(at >= first ? at - first : 0) * WIDTH + i], earlier = keys[at * WIDTH + i];
        v += at >= first ? current : earlier;
      }
      v = v / (float)POOL;
    }
    // RMS norm over the 128 work-items: subgroup sums, then the 16 subgroups in order.
    const float square = sub_group_reduce_add(v * v);
    if (get_sub_group_local_id() == 0) partial[buffer][get_sub_group_id()] = square;
    barrier(CLK_LOCAL_MEM_FENCE);
    float total = 0.0f;
    for (uint s = 0; s < 16; ++s) total += partial[buffer][s];
    const float query_weight = q_norm[i], key_weight = k_norm[i];   // a value select again, not a pointer select
    const float x = v * (1.0f / sqrt(total / (float)WIDTH + epsilon)) * (head ? query_weight : key_weight);
    normed[buffer][i] = x;
    barrier(CLK_LOCAL_MEM_FENCE);
    float result = x;
    if (i < rope)
      result = x * (head ? head_cos : pooled_cos) +
               (i < half_dims ? -normed[buffer][partner] : normed[buffer][partner]) * (head ? head_sin : pooled_sin);
    // One encode for both rows: a head keeps the value of its code, the pooled key the code byte.
    const uchar code = e4m3_encode(result);
    if (head) q[(t * HEADS + r) * WIDTH + i] = e4m3_value(code);
    else pooled[start / POOL * WIDTH + i] = code;
  }
}
