// y[i] = shared[i] * sigmoid(gate) + sum over the routes of weight[slot] * experts[slot][i].
__attribute__((intel_reqd_sub_group_size(16), reqd_work_group_size(128, 1, 1)))
kernel void moe_sum(global const float* shared, global const float* gate, global const float* experts,
                    global const uint* routes, global float* y, uint n, uint used) {
  const uint i = get_global_id(0);
  if (i >= n) return;
  global const float* weights = (global const float*)routes + used;
  float sum = shared[i] / (1.0f + exp(-gate[0]));
  #pragma nounroll
  for (uint slot = 0; slot < used; ++slot) sum += weights[slot] * experts[slot * n + i];
  y[i] = sum;
}
