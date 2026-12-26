// Strides are uint4 vectors. Decode and packed prefill visit only misses. Verify routes
// retain their logical IDs, so materialize active rows in one layer of scratch.
__attribute__((intel_reqd_sub_group_size(8)))
kernel void expert_fill(global const uint4* staging, global uint4* gate, global uint4* up, global uint4* down,
                        global uint4* all_gate, global uint4* all_up, global uint4* all_down,
                        global const uint* plan, global uint* state, uint gu, uint dn, uint mode, uint first) {
  bool compact=mode==1;
  uint j=get_group_id(1);
  if (compact && j>=plan[768]) return;
  uint e=compact ? plan[512+j] : j;
  uint slot=plan[e], src=plan[256+e];
  if (!slot && !src) return;
  // first names this layer among those that share the slots, 0 without a pool.
  if (slot && src && !get_global_id(0)) state[slot-1]=first+e+1;
  // Zero strides in compact mode only publish ownership. Direct verify
  // gathers the updated slots, leaving overflow already written in place.
  if (mode==2) {
    if (!slot) return;
    src=0;
  }
  for (uint i=get_global_id(0);i<dn;i+=get_global_size(0)) {
    uint a=(slot-1)*gu+i, b=(slot-1)*dn+i, base=(src-1)*(gu*2+dn)+i;
    if (i<gu) {
      uint4 g=src ? staging[base] : gate[a];
      uint4 u=src ? staging[base+gu] : up[a];
      if (slot && src) { gate[a]=g; up[a]=u; }
      if (!compact || !slot) { all_gate[e*gu+i]=g; all_up[e*gu+i]=u; }
    }
    uint4 d=src ? staging[base+2*gu] : down[b];
    if (slot && src) down[b]=d;
    if (!compact || !slot) all_down[e*dn+i]=d;
  }
}
