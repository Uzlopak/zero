// The engram's gate with the norms around it, per token and stream; norm(x, w) = x * rsqrt(sum(x^2) / width + epsilon) * w:
//   gated = value * sigmoid(r(norm(key, norm_key) . norm(residual, norm_query) / sqrt(width))), r(t) = sign(t) * sqrt(max(|t|, 1e-6)),
//   normed = norm(gated, norm_conv).
// Grid: (streams, tokens, 1), a group of 64 a row. width is a multiple of 128 below 65,536; the host bounds the token-major indices
// below 2^31. Every sum keeps 128 chains, value i in chain i % 128, sixteen of them a thread.
// normed may be the key's own memory: a thread writes only the places it alone read, after its last read of them.
#define LOAD(p) as_float2(intel_sub_group_block_read2((global const uint*)(p) + i))
#define STORE(p, v) intel_sub_group_block_write2((global uint*)(p) + i, as_uint2(v))
#define EACH for (uint i = 0; i < width; i += 128)
// Each exchange has its own eight places: a slower thread may still read those of the one before.
#define PUT(slot, v) partial[(slot) * 8 + get_sub_group_id()] = sub_group_reduce_add((v).s0 + (v).s1)
inline float total(local const float* p) {
  float sum = 0.0f;
  #pragma unroll
  for (uint s = 0; s < 8; ++s) sum += p[s];
  return sum;
}
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(64, 1, 1)))
kernel void ple_gate(global const float* key, global const float* residual, global const float* value, global float* gated,
                     global float* normed, global const float* norm_key, global const float* norm_query,
                     global const float* norm_conv, uint width, float epsilon, uint streams) {
  const uint stream = get_group_id(0), token = get_group_id(1), first = get_sub_group_id() * 16;
  const uint row = (token * streams + stream) * width + first;
  key += row; residual += row; gated += row; normed += row;
  value += token * width + first;
  norm_key += stream * width + first; norm_query += stream * width + first; norm_conv += stream * width + first;
  local float partial[32];
  float2 a = 0.0f, b = 0.0f;
  EACH { const float2 k = LOAD(key), q = LOAD(residual); a = fma(k, k, a); b = fma(q, q, b); }
  PUT(0, a); PUT(1, b);
  barrier(CLK_LOCAL_MEM_FENCE);
  const float key_scale = native_rsqrt(total(partial) / (float)width + epsilon);
  const float query_scale = native_rsqrt(total(partial + 8) / (float)width + epsilon);
  a = 0.0f;
  EACH a = fma(LOAD(key) * key_scale * LOAD(norm_key), LOAD(residual) * query_scale * LOAD(norm_query), a);
  PUT(2, a);
  barrier(CLK_LOCAL_MEM_FENCE);
  const float t = total(partial + 16) / sqrt((float)width);
  const float root = sqrt(fmax(fabs(t), 1e-6f));
  const float signed_root = t > 0.0f ? root : t < 0.0f ? -root : 0.0f;
  const float gate = 1.0f / (1.0f + exp(-signed_root));
  a = 0.0f;
  EACH { const float2 g = LOAD(value) * gate; a = fma(g, g, a); }
  PUT(3, a);
  barrier(CLK_LOCAL_MEM_FENCE);
  const float scale = native_rsqrt(total(partial + 24) / (float)width + epsilon);
  EACH {
    const float2 g = LOAD(value) * gate;
    STORE(gated, g);
    STORE(normed, g * scale * LOAD(norm_conv));
  }
}
