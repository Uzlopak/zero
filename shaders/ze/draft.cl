// Glue between the trunk and the draft block (port of shaders/qwen35_draft.comp), so that a drafting step needs no host reads.
// One kernel, one workgroup of 128 (subgroup 16) per row, the pass chosen by `mode`:
//   0 join:  row r = [rms(embedding(ids[3 + extra + r])) * token_weight, rms(state r) * state_weight], 2 * width floats at joined[r * 2 * width];
//            state r = rows[r] when flags bit 2 is set, otherwise the carry for r = 0 and rows[r - 1] after it. The sums of squares are reduced as
//            Vulkan does at logical subgroup 16 (sum16), then the eight subgroup sums in order.
//   1 store: ids[3 + extra] = result[0]   (the proposal joins the id list)
//   2 keep:  carry = rows[tokens - 1]     (one thread per channel)
//   3 decide: counts the checked tokens that match the proposals (ids[4 + good + 1] == result[good]) and writes the commit step
//            {position, good + 1, epsilon, base} and the catch-up step {position + 1, good, epsilon, base}.
// step = {position, tokens, epsilon, rope_base}. Embedding table: n rows of `width` int8 as words; scales one half per 32 weights.
float sum16(float v) {
  float a[16];
  for (uint l = 0; l < 16; ++l) a[l] = intel_sub_group_shuffle(v, l);
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
float embedding_value(global const uint* payload, global const uint* scales, uint width, uint token, uint channel) {
  const uint block = token * (width / 32) + channel / 32;
  const float scale = vload_half2(0, (global const half*)(scales + block / 2))[block & 1];
  const uint word = payload[token * (width / 4) + channel / 4];
  return scale * (float)((int)(word << (24 - 8 * (channel & 3))) >> 24);
}
float inverse_rms(float lanes, local float* partial, float epsilon, uint width) {
  const float sum = sum16(lanes);
  barrier(CLK_LOCAL_MEM_FENCE);
  if (get_sub_group_local_id() == 0) partial[get_sub_group_id()] = sum;
  barrier(CLK_LOCAL_MEM_FENCE);
  float total = 0.0f;
  for (uint s = 0; s < get_num_sub_groups(); ++s) total += partial[s];
  return native_rsqrt(total * native_recip((float)width) + epsilon);
}
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void draft(global uint* ids, global const uint* payload, global const uint* scales, global float* joined,
                  global const float* token_weight, global const float* state_weight, global float* carry,
                  global const float* rows, global const int* result, global uint* commit, global const uint* step,
                  global uint* catch_up, uint width, uint n, uint extra, uint flags, uint mode) {
  const uint position = step[0], tokens = step[1];
  const float epsilon = as_float(step[2]);
  const uint lane = get_local_id(0);
  local float partial[8];
  if (mode == 0) {
    const uint row = get_group_id(0);
    if (row >= tokens) return;
    const uint token = ids[3 + extra + row];
    if (token >= n) return;  // uniform: precedes the barriers
    float embedded = 0.0f, state = 0.0f;
    #pragma nounroll
    for (uint i = lane; i < width; i += 128) {
      const float e = embedding_value(payload, scales, width, token, i);
      const float s = (flags & 4) ? rows[row * width + i] : (row == 0 ? carry[i] : rows[(row - 1) * width + i]);
      embedded += e * e;
      state += s * s;
    }
    const float token_scale = inverse_rms(embedded, partial, epsilon, width);
    barrier(CLK_LOCAL_MEM_FENCE);
    const float state_scale = inverse_rms(state, partial, epsilon, width);
    const uint at = row * 2 * width;
    #pragma nounroll
    for (uint i = lane; i < width; i += 128) {
      const float s = (flags & 4) ? rows[row * width + i] : (row == 0 ? carry[i] : rows[(row - 1) * width + i]);
      joined[at + i] = embedding_value(payload, scales, width, token, i) * token_scale * token_weight[i];
      joined[at + width + i] = s * state_scale * state_weight[i];
    }
  } else if (mode == 1) {
    if (lane == 0) ids[3 + extra] = (uint)result[0];
  } else if (mode == 2) {
    const uint i = get_global_id(0);
    if (i < width && tokens != 0) carry[i] = rows[(tokens - 1) * width + i];
  } else if (lane == 0) {
    uint good = 0;
    while (good + 1 < tokens && (int)ids[4 + good + 1] == result[good]) ++good;
    commit[0] = position; commit[1] = good + 1; commit[2] = step[2]; commit[3] = step[3];
    catch_up[0] = position + 1; catch_up[1] = good; catch_up[2] = step[2]; catch_up[3] = step[3];
  }
}
