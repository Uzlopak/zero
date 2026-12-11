// ze-options:
// Stateful addressing: every buffer this kernel reads or writes is under 4 GB, and 32-bit surface offsets make its loads much cheaper.
// Int8 activation pack (port of shaders/qwen35_q8_pack.comp): one work-item packs one block of 32
// floats of one token; consecutive work-items are consecutive tokens of one block, so the scale stores (and the tiled word stores) are contiguous. Output words: m * (k / 32) block scales stored [block][token], then
// m * k / 4 words of four int8. flags bit 1: the input is SiLU(x) * up; bit 2: write the int8 words in the matmul's tiled order (below). Rows past step.tokens are
// zero-filled. Arithmetic is lowered as the Vulkan compiler lowers it: x / c = x * (1 / c) with the
// reciprocal of a constant folded, c / x = c * rcp(x) on the native unit, exp(x) = exp2(x * log2 e).
__attribute__((intel_reqd_sub_group_size(8)))
kernel void q8_pack(global const float4* x, global const float4* up, global uint* words,
                    global const uint* step, uint m, uint k, uint flags) {
  const uint blocks = k / 32;
  const uint unit = get_global_id(0);
  if (unit >= m * blocks) return;
  const uint block = unit / m, token = unit % m;
  const uint last = min(m, step[1]);  // rows past it are zero
  const bool live = token < last;
  // Dead rows load a live row's block (their values are discarded below), so the loads and the SiLU need no per-word branches.
  const uint source = (token * blocks + block) * 8;  // float4 index of the block in x and up
  const uint read = (min(token, last - 1) * blocks + block) * 8;
  // The block's 32 inputs (after SiLU * up) stay in registers for both passes: the peak, then the quantization.
  float4 values[8];
  float peak = 0.0f;
  if (flags & 2) {
    _Pragma("unroll")
    for (uint i = 0; i < 8; ++i) {
      float4 v = x[read + i];
      const float4 e = (float4)(native_exp2(v.x * -1.44269504f), native_exp2(v.y * -1.44269504f),
                                native_exp2(v.z * -1.44269504f), native_exp2(v.w * -1.44269504f));
      v = (v * (float4)(native_recip(1.0f + e.x), native_recip(1.0f + e.y), native_recip(1.0f + e.z),
                        native_recip(1.0f + e.w))) * up[read + i];
      values[i] = live ? v : (float4)(0.0f);
    }
  } else {
    _Pragma("unroll")
    for (uint i = 0; i < 8; ++i) values[i] = live ? x[read + i] : (float4)(0.0f);
  }
  _Pragma("unroll")
  for (uint i = 0; i < 8; ++i) {
    const float4 a = fabs(values[i]);
    peak = fmax(peak, fmax(fmax(a.x, a.y), fmax(a.z, a.w)));
  }
  const float scale = peak * 0.00787401572f;  // peak / 127
  const float inverse = peak > 0.0f ? 127.0f * native_recip(peak) : 0.0f;
  words[block * m + token] = as_uint(scale);
  _Pragma("unroll")
  for (uint i = 0; i < 8; ++i) {
    const int4 q = convert_int4(clamp(rint(values[i] * inverse), -127.0f, 127.0f));
    // Linear: token's block word i. Tiled (flags bit 4): tiles of 8 tokens, [token tile][block][word i][token % 8], so that one lane of q8_xmx
    // loads the eight rows' word i of a block with a single 32-byte read.
    const uint at = (flags & 4) ? ((token / 8 * blocks + block) * 8 + i) * 8 + token % 8 : source + i;
    words[m * blocks + at] = ((uint)q.x & 255u) | (((uint)q.y & 255u) << 8) | (((uint)q.z & 255u) << 16) | ((uint)q.w << 24);
  }
}
