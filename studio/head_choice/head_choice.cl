// The greedy choice of a head whose threads raise best[row] to key << 32 | ~id themselves (order_key in dense_q6k_head.cl).
// mode 0, before the head: best[row] = 0. mode 1, after it: result[row * 16] = the id, or -1 when no score was above -inf
// (key <= 0x00800000) or one was NaN or +inf (key 0xffffffff). Grid Y selects the row; one work-item of eight works.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(8, 1, 1)))
kernel void head_choice(global ulong* best, global uint* result, uint mode) {
  if (get_local_id(0)) return;
  const uint row = get_group_id(1);
  if (!mode) { best[row] = 0; return; }
  const ulong top = best[row];
  const uint key = (uint)(top >> 32);
  result[row * 16] = key - 0x00800001u < 0xfeffffffu ? ~(uint)top : 0xffffffffu;
}
