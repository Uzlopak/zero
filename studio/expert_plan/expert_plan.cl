// One group per layer. One-based slots and expert owners reserve zero for
// overflow and empty slots. rows=0 takes moe_group counts, otherwise routes.
// state holds the owner by slot, then each expert's score. Every call decays
// all scores by 2^(-1/16) and adds a used expert's weight: 1 for routes, and for
// counts its share of the piece's rows, count * used / sum of the counts, at
// most 1. A slot is as worth keeping as its owner's score. The host marks
// disabled slots between submissions. Only expert_fill publishes a new owner. One row of routes
// gets three lists of 16 in slots: every route's slot, the cached ones and the
// ones being loaded, ~0 where a route is not in the list.
// The score update rounds twice, as the assembly does.
#pragma OPENCL FP_CONTRACT OFF
__attribute__((intel_reqd_sub_group_size(8)))
kernel void expert_plan(global const uint* input, global uint* state, global uint* plan,
                        global uint* slots, global uint* hit, global uint* mail,
                        uint layer, uint n, uint used, uint capacity, uint rows) {
  local uint where[256], freq[256], key[256], victim[256], mapped[256], total, sum;
  uint x=get_local_id(0);
  uint owner=x<capacity ? state[x] : 0;
  bool enabled=x<capacity && owner!=0xffffffffu;
  if (!enabled) owner=0;
  where[x]=0;
  freq[x]=!rows && x<n ? input[x] : 0;
  victim[x]=0;
  if (!x) total=sum=0;
  barrier(CLK_LOCAL_MEM_FENCE);
  if (owner) where[owner-1]=x+1;
  if (x<used)
    for (uint t=0;t<rows;t++) {
      uint e=input[t*2*used+x];
      if (e<n) atomic_inc(freq+e);
    }
  barrier(CLK_LOCAL_MEM_FENCE);
  uint count=freq[x], slot=where[x];
  bool miss=count && !slot;
  if (miss) atomic_inc(&total);
  atomic_add(&sum,count);
  // Pin every active hit until all readers of the old contents have finished.
  // Scores are never negative, so their bits order like the floats.
  key[x]=enabled && (!owner || !freq[owner-1]) ? (owner ? state[256+owner-1] : 0) : 0xffffffffu;
  barrier(CLK_LOCAL_MEM_FENCE);
  uint rank=0, oldest=0;
  if (total && (miss || key[x]!=0xffffffffu)) {
    for (uint i=0;i<n;i++) {
      rank+=!where[i] && (freq[i]>count || (freq[i]==count && i<x));
      oldest+=key[i]<key[x] || (key[i]==key[x] && i<x);
    }
    if (key[x]!=0xffffffffu) victim[oldest]=x+1;
  }
  barrier(CLK_LOCAL_MEM_FENCE);
  if (miss) {
    slot=victim[rank];
    // The host needs the destination slot to back only the pages touched by
    // this miss. Keep the staging list below in logical expert order.
    mail[2+rank]=x | (slot<<16);
    plan[512+rank]=x;
  }
  mapped[x]=slot;
  plan[x]=count ? slot : 0;
  plan[256+x]=miss ? rank+1 : 0;
  if (!x) {
    plan[768]=total;
    *hit=!total;
    if (total) { mail[0]=layer; mail[1]=total; }
  }
  barrier(CLK_LOCAL_MEM_FENCE | CLK_GLOBAL_MEM_FENCE);
  if (x<n) {
    float weight=count ? min((float)count*(rows ? 1.0f : (float)used*native_recip((float)sum)),1.0f) : 0.0f;
    state[256+x]=as_uint(as_float(state[256+x])*as_float(0x3F75257Du)+weight);
  }
  if (rows==1 && x<used) {
    uint e=input[x], at=mapped[e]-1;
    slots[x]=at;
    slots[16+x]=where[e] ? at : ~0u;  // where[e] is zero only for an expert being loaded
    slots[32+x]=where[e] ? ~0u : at;
  }
}
