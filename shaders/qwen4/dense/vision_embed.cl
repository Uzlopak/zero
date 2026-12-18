// The last coordinate is a one-based row into the projector output. Zero leaves text intact.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void vision_embed(global float* residual, global const float* image, global const uint4* positions,
                         global const uint* step, uint hidden, uint streams) {
  const uint token = get_group_id(1), col = get_global_id(0);
  const uint row = positions[step[0] + token].w;
  if (!row) return;
  const float value = image[(row - 1) * hidden + col];
  for (uint s = 0; s < streams; ++s) residual[(token * streams + s) * hidden + col] = value;
}
