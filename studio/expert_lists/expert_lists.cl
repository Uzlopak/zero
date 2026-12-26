// One group. After tiling, move the small lists of cached experts into the
// second half, in physical slot order. Overflow stays in logical order in the
// first half. With pooled slots a cached list stays at its expert's number and
// its length carries the slot's distance from that number in the upper half,
// which the expert kernels add. No two active experts share a slot. The original
// tile addresses and token indices still address disjoint ranges of the shared
// inputs and outputs.
// counts has 4n words. The third and fourth quarter repeat the lengths of the
// cached lists by whether their weights are already in place (plan[256+e] is 0)
// or still being loaded, so that the former can be computed while the latter are
// read. starts and order serve all three.
__attribute__((intel_reqd_sub_group_size(8)))
kernel void expert_lists(global const uint* plan, global uint* counts, global uint* starts,
                         global uint* order, uint n, uint rows, uint pooled) {
  uint e=get_local_id(0);
  if (e<n) counts[n+e]=counts[2*n+e]=counts[3*n+e]=0;
  barrier(CLK_GLOBAL_MEM_FENCE);
  if (e>=n || !plan[e]) return;
  uint dst=n+(pooled ? e : plan[e]-1), count=counts[e];
  uint length=pooled ? count|((plan[e]-1-e)<<16) : count;
  counts[dst]=length;
  counts[dst+(plan[256+e] ? 2*n : n)]=length;
  counts[e]=0;
  starts[dst]=starts[e];
  for (uint j=0;j<count;j++) order[dst*rows+j]=order[e*rows+j];
}
