// y[t][i] = shared[t][i] * sigmoid(gate[t]) + sum over the routes of weight[t][slot] * experts[t][slot][i].
// Grid: tokens one after another; a batch needs n a multiple of 128. gate is 16 floats per token.
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void moe_sum(global const float* shared, global const float* gate, global const float* experts,
                    global const uint* routes, global float* y, uint n, uint used) {
  const uint at = get_global_id(0), token = at / n, i = at - token * n;
  // A single token may leave a partial group.
  if (get_global_size(0) < n + 128 && at >= n) return;
  global const float* weights = (global const float*)routes + token * 2 * used + used;
  float sum = shared[at] / (1.0f + exp(-gate[token * 16]));
  #pragma nounroll
  for (uint slot = 0; slot < used; ++slot) sum += weights[slot] * experts[(token * used + slot) * n + i];
  y[at] = sum;
}
