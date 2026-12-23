// Per token and stream: gated[s] = value * sigmoid(r(key[s].query[s] / sqrt(width))),
// r(t) = sign(t) * sqrt(max(|t|, 1e-6)). Grid: (streams, tokens, 1).
// width is a multiple of 128; the host bounds the token-major indices below 2^31.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void ple_gate(global const float* key, global const float* query, global const float* value,
                     global float* gated, uint width, uint streams) {
  const uint token = get_group_id(1), base = (token * streams + get_group_id(0)) * width, lane = get_local_id(0);
  global const float* token_value = value + (size_t)token * width;
  local float partial[8];
  float dot_ = 0.0f;
  #pragma nounroll
  for (uint i = lane; i < width; i += 128) dot_ += key[base + i] * query[base + i];
  const float sum = sub_group_reduce_add(dot_);
  if (get_sub_group_local_id() == 0) partial[get_sub_group_id()] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  float total = 0.0f;
  // 128 work-items are 8 subgroups of 16: a constant count, unrolled, reads the partials in one SLM block and adds
  // them in the same order.
  #pragma unroll
  for (uint s = 0; s < 8; ++s) total += partial[s];
  const float t = total / sqrt((float)width);
  const float root = sqrt(fmax(fabs(t), 1e-6f));
  const float signed_root = t > 0.0f ? root : t < 0.0f ? -root : 0.0f;
  const float gate = 1.0f / (1.0f + exp(-signed_root));
  #pragma nounroll
  for (uint i = lane; i < width; i += 128) gated[base + i] = token_value[i] * gate;
}
