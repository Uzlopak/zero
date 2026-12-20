// ze-options:
// attn_prep.cl for Qwen4 with an NVFP4 KV cache (src/reference/kv_nvfp4.hpp). Queries, normed and rotated keys are
// computed exactly as attn_prep.cl does; keys and values are then rounded to BF16 and stored as vLLM's
// `_store_qat_row` rows: keys and values [position][kv head][144 bytes], 128 bytes of E2M1 codes (byte b holds
// value 2b low, 2b + 1 high) then 16 E4M3 scales, one per 16 values. Grid (heads + kv, tokens), 128 work-items,
// logical subgroup 16: a work-item holds values lane and lane + 128, so each subgroup holds one whole group of 16
// at a time. width must be 256; `rope` = rotary dims. step = {position, tokens, epsilon, rope_base}.
// Arithmetic (fixed, so results stay bit-identical): lane sum in sum16 order, total/width + epsilon = mad with 1/width, pow(b, e) = exp2(e * log2 b).
#pragma OPENCL EXTENSION cl_intel_subgroups : enable
// Sum of a value over the 16 lanes in the fixed sum16 order (an inclusive scan,
// read at lane 15): ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)), plus ((a8+a9)+(a10+a11)) + ((a12+a13)+(a14+a15)).
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
// x rounded to the nearest BF16, ties to even; NaN stays NaN.
float bf16(float x) {
  const uint bits = as_uint(x);
  return isnan(x) ? x : as_float((bits + 0x7fffu + ((bits >> 16) & 1u)) & 0xffff0000u);
}
// The E4M3 byte nearest f in [2^-9, 448], ties to even. Below 2^-6 it is the subnormal mantissa f * 2^9 (rint
// rounds to even; 8 is the first normal's byte); above, the FP32 bits rounded at bit 20, the carry stepping the
// exponent, rebiased from 127 to 7 (120 << 3 = 960).
uint e4m3_byte(float f) {
  if (f < 0x1p-6f) return (uint)rint(f * 512.0f);
  const uint bits = as_uint(f);
  return ((bits + 0x7ffffu + ((bits >> 20) & 1u)) >> 20) - 960u;
}
float e4m3_value(uint byte) { return byte < 8u ? (float)byte * 0x1p-9f : as_float((byte << 20) + 0x3c000000u); }
// Value i of a row, one per work-item, the 16 of its group in one subgroup.
void store(float x, global uchar* cache, uint row, uint i) {
  x = bf16(x);
  const float a = fabs(x);
  // A NaN or infinity makes the group's scale byte NaN (0x7F) and its codes are taken against 448.
  const float amax = sub_group_reduce_max(isnan(x) ? INFINITY : a);
  const uint scale = e4m3_byte(clamp(amax * (1.0f / 6.0f), 0x1p-9f, 448.0f));
  const float s = e4m3_value(scale);
  // The midpoints of 0, 0.5, 1, 1.5, 2, 3, 4, 6 times s are exact in FP32; > and >= alternate so a tie takes the
  // even code. NaN compares false: code 0. Bit 3 is the sign.
  const uint code = ((uint)(a > 0.25f * s) + (uint)(a >= 0.75f * s) + (uint)(a > 1.25f * s) +
                     (uint)(a >= 1.75f * s) + (uint)(a > 2.5f * s) + (uint)(a >= 3.5f * s) + (uint)(a > 5.0f * s)) |
                    (as_uint(x) >> 31) << 3;
  // Value 2b is byte b's low nibble: even lanes take their odd neighbour's code as the high one.
  const uint high = intel_sub_group_shuffle_xor(code, 1u);
  if ((i & 1) == 0) cache[row + i / 2] = (uchar)(code | high << 4);
  if (get_sub_group_local_id() == 0) cache[row + 128 + i / 16] = (uchar)(amax < INFINITY ? scale : 0x7fu);
}
// The 16 values a subgroup holds, first one at `base` (the same for the whole subgroup): one block read.
float rd(global const float* p, uint base) { return as_float(intel_sub_group_block_read((global const uint*)(p + base))); }
// A value select between two buffers by a uniform flag, as a branch: each load keeps its own buffer (stateful addressing).
float pick(bool first, global const float* a, global const float* b, uint index) {
  if (first) return a[index];
  return b[index];
}
float pick_block(bool first, global const float* a, global const float* b, uint base) {
  if (first) return rd(a, base);
  return rd(b, base);
}
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void attn_prep_nvfp4(global const float* qg, global const float* q_w, global const float* k_w,
                            global float* q, global const float* k, global const float* v, global uchar* keys,
                            global uchar* values, global const uint* step, uint heads, uint kv, uint width,
                            uint rope
#ifdef SPLIT
                            , uint boundary, uint capacity
#elif defined(VISION)
                            , global const uint4* positions
#endif
                            ) {
  const uint head = get_group_id(0), token = get_group_id(1);
  const uint tokens = step[1];
  if (token >= tokens) return;
  const uint position = step[0];
#ifdef SPLIT
  // Reject the whole append if any row would land outside the private span.
  if (position < boundary || tokens > capacity || position - boundary > capacity - tokens) return;
#endif
  const float epsilon = as_float(step[2]), rope_base = as_float(step[3]);
  const bool query = head < heads;
  const uint slot = query ? head : head - heads;
  const uint source = query ? (token * heads + slot) * 2 * width : (token * kv + slot) * width;
  const uint lane = get_local_id(0), half_dims = rope / 2;
  const uint sublane = get_sub_group_local_id(), first = lane - sublane;
  // A rotation pair is in the same lane of another 16-value block when half_dims is a multiple of 16.
  const bool aligned = (half_dims & 15u) == 0;
  local float partial[8];
  // width is 256: the two loop trips are unrolled and accumulate fma(first, first, second * second).
  const float own0 = pick_block(query, qg, k, source + first), own1 = pick_block(query, qg, k, source + first + 128);
  const float square = fma(own0, own0, own1 * own1);
  const float sum = sum16(square);
  if (get_sub_group_local_id() == 0) partial[get_sub_group_id()] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  float total = 0.0f;
  // 128 work-items are 8 subgroups of 16: a constant count, unrolled, reads the partials in one SLM block and adds
  // them in the same order.
  #pragma unroll
  for (uint s = 0; s < 8; ++s) total += partial[s];
  const float scale = native_rsqrt(total * native_recip((float)width) + epsilon);
  const uint at = position + token;
  const float inverse_dims = native_recip((float)rope);
  #pragma nounroll
  for (uint i = lane; i < width; i += 128) {
    // The work-item's own values, already loaded for the norm (first trip i = lane < 128, second i = lane + 128).
    float result = (i < 128 ? own0 : own1) * scale * pick_block(query, q_w, k_w, i - sublane);
    if (i < rope) {
      const uint pair = i < half_dims ? i : i - half_dims, other = i < half_dims ? i + half_dims : i - half_dims;
#ifdef VISION
      // Interleaved M-RoPE [11,11,10] changes only the angle, never the physical KV row.
      const uint coordinate = positions[at][pair % 3];
#else
      const uint coordinate = at;
#endif
      const float angle = (float)coordinate * native_exp2((-2.0f * (float)pair * inverse_dims) * native_log2(rope_base));
      float raw_other, weight_other;
      if (aligned) {
        raw_other = pick_block(query, qg, k, source + other - sublane);
        weight_other = pick_block(query, q_w, k_w, other - sublane);
      } else {
        raw_other = pick(query, qg, k, source + other);
        weight_other = pick(query, q_w, k_w, other);
      }
      const float partner = raw_other * scale * weight_other;
      result = result * native_cos(angle) + (i < half_dims ? -partner : partner) * native_sin(angle);
    }
    if (query) {
      intel_sub_group_block_write((global uint*)(q + (token * heads + slot) * width + i - sublane), as_uint(result));
    } else {
#ifdef SPLIT
      const uint row = ((at - boundary) * kv + slot) * 144;
#else
      const uint row = (at * kv + slot) * 144;
#endif
      store(result, keys, row, i);
      store(rd(v, source + i - sublane), values, row, i);
    }
  }
}
