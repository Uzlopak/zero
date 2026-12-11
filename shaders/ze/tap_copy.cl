// dst[(((position + t) % capacity) * taps + slot) * width + c] = src[t * width + c]: one window's rows, e.g. a layer's
// mixed block input, into the drafter's tap ring. The position is read from device memory so a recorded batch
// follows the sequence. Grid (width / 128, tokens): x is the channel, group y the token.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void tap_copy(global const float* src, global float* dst, global const uint* position, uint width, uint capacity,
                     uint taps, uint slot) {
  const uint c = get_global_id(0), t = get_group_id(1);
  const uint row = (position[0] + t) % capacity;
  dst[((ulong)row * taps + slot) * width + c] = src[t * width + c];
}
