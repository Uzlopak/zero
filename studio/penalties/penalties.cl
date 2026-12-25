// ze-options: -cl-intel-greater-than-4GB-buffer-required -cl-fp32-correctly-rounded-divide-sqrt
// Three ordered dispatches clear, count and adjust. Each Y row owns its counts
// and sees only its prefix of the verifier's provisional history.
#pragma OPENCL FP_CONTRACT OFF

__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void penalties(global const uint* history, global const uint* params, global uint* counts,
                      global float* logits, global float* original, uint vocab, uint mode) {
  const size_t row = get_group_id(1), id = get_global_id(0), base = row * vocab;
  if (mode == 1) {
    const size_t length = params[0], rows = get_num_groups(1);
    if (length < rows) return;
    const size_t end = length - rows + row + 1;
    const size_t start = end - min(end, (size_t)params[1]);
    for (size_t i = start + id; i < end; i += get_global_size(0)) {
      const uint token = history[i];
      if (token < vocab) atomic_inc(counts + base + token);
    }
    return;
  }
  if (id >= vocab) return;
  const size_t at = base + id;
  if (mode == 0) {
    counts[at] = 0;
    return;
  }
  const float x = logits[at];
  original[at] = x;
  const uint count = counts[at];
  if (!count || !isfinite(x)) return;
  const float repeat = as_float(params[2]), presence = as_float(params[3]), frequency = as_float(params[4]);
  float score = x > 0.0f ? x / repeat : x * repeat;
  score -= presence;
  score -= frequency * convert_float_rte(count);
  // Greedy treats +inf as an invalid row and -inf as a mask. Overflow in
  // either direction must invalidate the row.
  logits[at] = isfinite(score) ? score : INFINITY;
}
