// ngram_draft: params = {length, n, limit} (one recorded batch serves every step). Draftless drafting from the sequence itself: history holds `length` tokens, the last one the pending token.
// The most recent earlier position p whose n tokens ending at p equal the last n tokens (p <= length - 2) gives the draft: the
// tokens after p, at most `limit` and never past the pending one. out = {count, matched length (the equal tokens
// before p + 1, at most 64), the draft tokens...}; count 0 when no earlier position matches. One group of 128.
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void ngram_draft(global const uint* history, global uint* out, global const uint* params) {
  const uint length = params[0], n = params[1], limit = params[2];
  local uint best;
  const uint id = get_local_id(0);
  if (id == 0) best = 0;
  barrier(CLK_LOCAL_MEM_FENCE);
  if (n >= 1 && length >= n + 1) {
    for (uint p = n - 1 + id; p + 1 < length; p += 128) {
      bool same = true;
      for (uint j = 0; j < n; ++j) same = same && history[p - j] == history[length - 1 - j];
      if (same) atomic_max(&best, p + 1);
    }
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  if (id == 0) {
    uint count = 0, matched = 0;
    if (best != 0) {
      const uint p = best - 1;
      count = min(limit, length - 1 - p);
      while (matched < 64 && matched <= p && history[p - matched] == history[length - 1 - matched]) ++matched;
      for (uint i = 0; i < count; ++i) out[2 + i] = history[p + 1 + i];
    }
    out[0] = count;
    out[1] = matched;
  }
}
