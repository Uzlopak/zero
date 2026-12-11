// The 16 best entries of a range of one row of `vocab` logits, best first, equal scores by lower id first (the order of
// dflash2_top_k). Grid (groups, rows) of 128 items: group g takes the ids [g * chunk, min(vocab, (g + 1) * chunk)), chunk =
// ceil(vocab / groups). Each item keeps its own sorted top 16 of the entries i, i + 128, ... of the range; then 16 rounds take
// the best head among the items' lists. The group's list goes to cand_ids / cand_scores [row][group][16] (fewer than 16 entries
// in a range leave -inf with id 0xffffffff), which dflash2_topk_merge_ze reduces.
#define TOP 16
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(128, 1, 1)))
kernel void dflash2_topk_ze(global const float* logits, global uint* cand_ids, global float* cand_scores, uint vocab,
                            uint groups) {
  const uint lane = get_local_id(0), group = get_group_id(0), row = get_group_id(1);
  const uint chunk = (vocab + groups - 1) / groups, begin = min(group * chunk, vocab), end = min(begin + chunk, vocab);
  global const float* x = logits + (ulong)row * vocab;
  float best[TOP];
  uint where[TOP];
  for (uint i = 0; i < TOP; ++i) { best[i] = -INFINITY; where[i] = 0xffffffffu; }
  // Ascending ids within an item: an equal score never beats an earlier entry.
  for (uint i = begin + lane; i < end; i += 128) {
    const float v = x[i];
    if (!(v > best[TOP - 1])) continue;
    uint at = TOP - 1;
    while (at > 0 && v > best[at - 1]) { best[at] = best[at - 1]; where[at] = where[at - 1]; --at; }
    best[at] = v;
    where[at] = i;
  }
  local float list_score[128 * TOP];
  local uint list_id[128 * TOP];
  local float partial_score[2][16];
  local uint partial_id[2][16];
  const uint sub = get_sub_group_id(), in_sub = get_sub_group_local_id();
  for (uint i = 0; i < TOP; ++i) { list_score[lane * TOP + i] = best[i]; list_id[lane * TOP + i] = where[i]; }
  uint next = 0;   // this item's list entry not yet taken
  // Each round: every subgroup finds the best head of its 8 items in registers, the 16 subgroups publish theirs (one barrier,
  // the two halves of the partial arrays alternate so none is needed before reuse), and every item reads all 16 and agrees
  // on the winner (best score, lower id on a tie); the item whose head it is moves to its next entry.
  for (uint round = 0; round < TOP; ++round) {
    const float s = next < TOP ? list_score[lane * TOP + next] : -INFINITY;
    const uint id = next < TOP ? list_id[lane * TOP + next] : 0xffffffffu;
    const float top = sub_group_reduce_max(s);
    const uint low = sub_group_reduce_min(s == top ? id : 0xffffffffu);
    const uint half_index = round & 1;
    if (in_sub == 0) { partial_score[half_index][sub] = top; partial_id[half_index][sub] = low; }
    barrier(CLK_LOCAL_MEM_FENCE);
    float win_score = partial_score[half_index][0];
    uint win_id = partial_id[half_index][0];
    #pragma unroll
    for (uint i = 1; i < 16; ++i) {
      const float c = partial_score[half_index][i];
      const uint ci = partial_id[half_index][i];
      if (c > win_score || (c == win_score && ci < win_id)) { win_score = c; win_id = ci; }
    }
    if (s == win_score && id == win_id && next < TOP) ++next;
    if (lane == 0) { const uint r = round; const uint i = win_id; const float sc = win_score; cand_ids[((ulong)row * groups + group) * TOP + r] = i; cand_scores[((ulong)row * groups + group) * TOP + r] = sc; };
  }
}
