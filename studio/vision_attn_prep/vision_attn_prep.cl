// RMSNorm + rotary over `width`-wide heads. Grid (heads + kv, tokens), 128 work-items per group,
// logical subgroup 16. Groups 0..heads-1 take query heads from the interleaved [query][gate] projection; the next kv groups normalize keys
// into the cache [position][kv head][width] (width must be 256) and append values. `rope` = rotary dims. step = {position, tokens, epsilon, rope_base}.
// Arithmetic (fixed, so results stay bit-identical): lane sum in sum16 order, total/width + epsilon = mad with 1/width, pow(b, e) = exp2(e * log2 b).
// Sum of a value over the 16 lanes in the fixed sum16 order (an inclusive scan,
// read at lane 15): ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)), plus ((a8+a9)+(a10+a11)) + ((a12+a13)+(a14+a15)).
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void vision_attn_prep(global const float* qg, global const float* q_w, global const float* k_w, global float* q,
                      global const float* k, global const float* v, global float* keys, global float* values,
                      global const uint* step, uint heads, uint kv, uint width, uint rope, global const uint4* positions) {
  const uint head = get_group_id(0), token = get_group_id(1);
  const uint tokens = step[1];
  if (token >= tokens) return;
  const uint position = step[0];
  const float epsilon = as_float(step[2]), rope_base = as_float(step[3]);
  const bool query = head < heads;
  const uint slot = query ? head : head - heads;
  const uint source = query ? (token * heads + slot) * 2 * width : (token * kv + slot) * width;
  const uint lane = get_local_id(0), half_dims = rope / 2;
  global const float* raw = query ? qg + source : k + source;
  global const float* weight = query ? q_w : k_w;
  local float partial[8];
  // width is 256: the two loop trips are unrolled and accumulate fma(first, first, second * second).
  const float first = raw[lane], second = raw[lane + 128];
  const float square = fma(first, first, second * second);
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
    // The two trips of width 256 reuse the values loaded for the norm; v is loaded before the rotary math.
    const float value = query ? 0.0f : v[source + i];
    float result = (i == lane ? first : second) * scale * weight[i];
    if (i < rope) {
      // i < rope = 2 * half_dims, so i % half_dims needs no division.
      const uint pair = i < half_dims ? i : i - half_dims, other = i < half_dims ? i + half_dims : i - half_dims;
      // Interleaved M-RoPE sections [11,11,10]. Pair 31 belongs to height.
      const uint axis = pair % 3;
      const float angle = (float)positions[at][axis] * native_exp2((-2.0f * (float)pair * inverse_dims) * native_log2(rope_base));
      const float partner = raw[other] * scale * weight[other];
      result = result * native_cos(angle) + (i < half_dims ? -partner : partner) * native_sin(angle);
    }
    if (query) {
      q[(token * heads + slot) * width + i] = result;
    } else {
      const uint dst = (at * kv + slot) * width + i;
      keys[dst] = result;
      values[dst] = value;
    }
  }
}
