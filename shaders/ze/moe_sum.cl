// y[t][i] = shared[t][i] * sigmoid(gate[t]) + sum over the routes of weight[t][slot] * experts[t][slot][i].
// gate is 16 floats per token.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void moe_sum(global const float* shared, global const float* gate, global const float* experts,
                    global const uint* routes, global float* y, uint n, uint used) {
  // Grid ((n + 127) / 128, tokens): row `token` of the grid is one token, so the token is uniform.
  const uint token = get_group_id(1), i = get_global_id(0), at = token * n + i;
  if (i >= n) return;  // the last group of a row may be partial
  global const float* weights = (global const float*)routes + token * 2 * used + used;
  float sum = shared[at] / (1.0f + exp(-gate[token * 16]));
  // Slot s's output for this value: experts[(token * used + s) * n + i], one row of n per slot.
  global const float* expert = experts + (size_t)token * used * n + i;
  #pragma nounroll
  for (uint slot = 0; slot < used; ++slot, expert += n) sum += weights[slot] * *expert;
  y[at] = sum;
}
