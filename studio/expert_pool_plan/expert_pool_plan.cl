// expert_plan for layers that share a pool of slots: one group per layer's pass, a work-item per expert.
// state holds the pool's owner by slot, member*256+expert+1 (0 empty, ~0 disabled), then from members*256 on
// each member's 256 scores. capacity counts the pool's slots; member is this layer's place in the pool. The
// plan, mail and route lists are expert_plan's, with slots counted in the pool.
//
// A miss takes empty slots and then the lowest-scored owner, ties to the lower slot; this layer's used experts
// stay. A prompt piece (rows=0) takes another layer's slot only while its own holds fewer than its share of the
// enabled slots and that one more, so the victims are chosen one at a time, in the order ExpertRule takes them.
// The score update rounds twice, as expert_plan does.
#pragma OPENCL FP_CONTRACT OFF
#define NONE 0xffffffffu
#define EMPTY 254
#define OFF 255
__attribute__((intel_reqd_sub_group_size(8), reqd_work_group_size(256,1,1)))
kernel void expert_pool_plan(global const uint* input, global uint* state, global uint* plan,
                             global uint* slots, global uint* hit, global uint* mail,
                             uint layer, uint n, uint used, uint capacity, uint rows,
                             uint member, uint members) {
  local uint where[256], freq[256], mapped[256], victim[256], held[32], least[32], first[32];
  local uint key[5120], total, sum, off, choice;
  local uchar tag[5120];
  uint x=get_local_id(0), sg=get_sub_group_id(), lane=get_sub_group_local_id();
  where[x]=0;
  freq[x]=!rows && x<n ? input[x] : 0;
  victim[x]=0;
  if (x<32) held[x]=0;
  if (!x) total=sum=off=0;
  barrier(CLK_LOCAL_MEM_FENCE);
  for (uint s=x;s<capacity;s+=256) {
    uint owner=state[s];
    if (owner && owner!=NONE && (owner-1)>>8==member) where[(owner-1)&255]=s+1;
  }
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
  barrier(CLK_LOCAL_MEM_FENCE);
  uint rank=0;
  if (miss)
    for (uint i=0;i<n;i++) rank+=!where[i] && (freq[i]>count || (freq[i]==count && i<x));
  if (total) {
    // A key is the owner's score, whose bits order like the floats as scores are never negative; an empty
    // slot's is 0 and a slot that stays has none.
    for (uint s=x;s<capacity;s+=256) {
      uint owner=state[s];
      uint who=!owner ? EMPTY : owner==NONE ? OFF : (owner-1)>>8;
      uint k=0;
      if (who==OFF) { k=NONE; atomic_inc(&off); }
      else if (who!=EMPTY) {
        atomic_inc(held+who);
        k=who==member && freq[(owner-1)&255] ? NONE : state[members*256+owner-1];
      }
      tag[s]=who;
      key[s]=k;
    }
    barrier(CLK_LOCAL_MEM_FENCE);
    uint share=(capacity-off)/members;
    for (uint r=0;r<total;r++) {
      uint best=NONE, at=NONE;
      for (uint s=x;s<capacity;s+=256) {
        uint who=tag[s], k=key[s];
        if (!rows && who<members && who!=member && (held[member]>=share || held[who]<=share)) continue;
        if (k<best) { best=k; at=s; }
      }
      uint low=sub_group_reduce_min(best);
      uint here=sub_group_reduce_min(best==low ? at : NONE);
      if (!lane) { least[sg]=low; first[sg]=here; }
      barrier(CLK_LOCAL_MEM_FENCE);
      if (!x) {
        uint k=NONE, s=NONE;
        for (uint g=0;g<32;g++)
          if (least[g]<k || (least[g]==k && first[g]<s)) { k=least[g]; s=first[g]; }
        choice=s;
        if (s!=NONE) {
          uint who=tag[s];
          victim[r]=s+1;
          key[s]=NONE;
          if (who!=member) {
            held[member]++;
            if (who<members) held[who]--;
          }
        }
      }
      barrier(CLK_LOCAL_MEM_FENCE);
      if (choice==NONE) break;
    }
  }
  if (miss) {
    slot=victim[rank];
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
    uint at=(members+member)*256+x;
    state[at]=as_uint(as_float(state[at])*as_float(0x3F75257Du)+weight);
  }
  if (rows==1 && x<used) {
    uint e=input[x], at=mapped[e]-1;
    slots[x]=at;
    slots[16+x]=where[e] ? at : ~0u;
    slots[32+x]=where[e] ? ~0u : at;
  }
}
