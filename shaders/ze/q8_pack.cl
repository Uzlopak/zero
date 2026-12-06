// ze-options:
// Stateful addressing: every buffer this kernel reads or writes is under 4 GB, and 32-bit surface offsets make its loads much cheaper.
// Int8 activation pack (port of shaders/qwen35_q8_pack.comp): one work-item packs one block of 32
// floats of one token. Output words: m * (k / 32) block scales stored [block][token], then
// m * k / 4 words of four int8. flags bit 1: the input is SiLU(x) * up; bit 2: write the int8 words in the matmul's tiled order (below). Rows past step.tokens are
// zero-filled. Arithmetic is lowered as the Vulkan compiler lowers it: x / c = x * (1 / c) with the
// reciprocal of a constant folded, c / x = c * rcp(x) on the native unit, exp(x) = exp2(x * log2 e).
__attribute__((intel_reqd_sub_group_size(8)))
kernel void q8_pack(global const float4* x, global const float4* up, global uint* words,
                    global const uint* step, uint m, uint k, uint flags) {
  const uint blocks = k / 32;
  const uint unit = get_global_id(0);
  if (unit >= m * blocks) return;
  const bool live = unit / blocks < min(m, step[1]);
  float peak = 0.0f;
  _Pragma("nounroll")
  for (uint i = 0; i < 8; ++i) {
    float4 v = live ? x[unit * 8 + i] : (float4)(0.0f);
    if (live && (flags & 2)) {
      const float4 e = (float4)(native_exp2(v.x * -1.44269504f), native_exp2(v.y * -1.44269504f),
                                native_exp2(v.z * -1.44269504f), native_exp2(v.w * -1.44269504f));
      v = (v * (float4)(native_recip(1.0f + e.x), native_recip(1.0f + e.y), native_recip(1.0f + e.z),
                        native_recip(1.0f + e.w))) * up[unit * 8 + i];
    }
    const float4 a = fabs(v);
    peak = fmax(peak, fmax(fmax(a.x, a.y), fmax(a.z, a.w)));
  }
  const float scale = peak * 0.00787401572f;  // peak / 127
  const float inverse = peak > 0.0f ? 127.0f * native_recip(peak) : 0.0f;
  words[(unit % blocks) * m + unit / blocks] = as_uint(scale);
  _Pragma("nounroll")
  for (uint i = 0; i < 8; ++i) {
    float4 v = live ? x[unit * 8 + i] : (float4)(0.0f);
    if (live && (flags & 2)) {
      const float4 e = (float4)(native_exp2(v.x * -1.44269504f), native_exp2(v.y * -1.44269504f),
                                native_exp2(v.z * -1.44269504f), native_exp2(v.w * -1.44269504f));
      v = (v * (float4)(native_recip(1.0f + e.x), native_recip(1.0f + e.y), native_recip(1.0f + e.z),
                        native_recip(1.0f + e.w))) * up[unit * 8 + i];
    }
    const int4 q = convert_int4(clamp(rint(v * inverse), -127.0f, 127.0f));
    // Linear: block unit's word i. Tiled (flags bit 2): tiles of 8 tokens, [token tile][block][word i][token % 8], so that one lane of q8_xmx
    // loads the eight rows' word i of a block with a single 32-byte read.
    const uint token = unit / blocks, block = unit % blocks;
    const uint at = (flags & 4) ? ((token / 8 * blocks + block) * 8 + i) * 8 + token % 8 : unit * 8 + i;
    words[m * blocks + at] = ((uint)q.x & 255u) | (((uint)q.y & 255u) << 8) | (((uint)q.z & 255u) << 16) | ((uint)q.w << 24);
  }
}
