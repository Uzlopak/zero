// What `expert_plan` computes in one dispatch, written sequentially. Owners and slots are one-based (0: none).
// The owner 0xffffffff marks a disabled slot; its key and that of a slot whose expert is used by this batch is
// 0xffffffff (pinned, never evicted). state[256 + e] is expert e's score, a float.
// rows=0 reads per-expert route counts; rows>0 reads route rows of 2*used words whose first `used` words are
// expert ids, and ids >= n are ignored. Misses take the free slots by their owner's score, an empty slot first
// (ties: lower slot), and the missing experts are ranked by count (ties: lower id). Every score then decays by
// 2^(-1/16) and a used expert adds its weight: 1 for routes, min(1, count * used / sum of the counts) for counts.
#include "studio/reference.hpp"
#include <algorithm>
#include <bit>
#include <cstring>
#include <map>
#include <vector>

namespace zero {
namespace {
constexpr uint32_t kNone=0xffffffffu;
constexpr size_t kStateWords=512, kPlanWords=769, kMailWords=258;
constexpr size_t kRouteWords=16;  // each of a row's three lists: slots, cached, being loaded

uint32_t word(const std::vector<char>& bytes, size_t i) {
  uint32_t v;
  std::memcpy(&v,bytes.data()+4*i,4);
  return v;
}
void put(std::vector<char>& bytes, size_t i, uint32_t v) { std::memcpy(bytes.data()+4*i,&v,4); }

size_t size_of(const StudioCase& spec, const std::string& name) {
  for (const auto& buffer:spec.buffers) if (buffer.name==name) return buffer.bytes;
  return 0;
}
}

Result<std::vector<char>> studio_reference_expert_plan(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=11) return failure("studio: expert_plan takes input, state, plan, slots, hit, mail, layer, n, used, capacity, rows");
  ZERO_ASSIGN(layer,parse_number<uint32_t>(args[6],"layer"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[7],"n"));
  ZERO_ASSIGN(used,parse_number<uint32_t>(args[8],"used"));
  ZERO_ASSIGN(capacity,parse_number<uint32_t>(args[9],"capacity"));
  ZERO_ASSIGN(rows,parse_number<uint32_t>(args[10],"rows"));
  const auto in=inputs.find(args[0]), state_in=inputs.find(args[1]);
  if (in==inputs.end() || state_in==inputs.end()) return failure("studio: expert_plan needs input and state as inputs");
  if (n>256 || used>256 || capacity>n) return failure("studio: expert_plan needs n, used <= 256 and capacity <= n");
  const size_t need=rows ? size_t(rows)*2*used : n;
  if (in->second.size()<need*4 || state_in->second.size()<kStateWords*4)
    return failure("studio: expert_plan input or state too small");
  const size_t listed=rows==1 ? 3*kRouteWords : used;
  if (rows==1 && used>kRouteWords) return failure("studio: expert_plan lists at most 16 routes of a row");
  if (size_of(spec,args[1])<kStateWords*4 || size_of(spec,args[2])<kPlanWords*4 || size_of(spec,args[3])<listed*4 ||
      size_of(spec,args[4])<4 || size_of(spec,args[5])<kMailWords*4)
    return failure("studio: expert_plan buffers too small");

  const auto& input=in->second;
  std::vector<uint32_t> state(kStateWords), plan(kPlanWords,0), mail(kMailWords,0), slots(listed,0);
  for (size_t i=0;i<kStateWords;++i) state[i]=word(state_in->second,i);
  uint32_t hit=0;

  std::vector<uint32_t> owner(256,0);
  std::vector<bool> enabled(256,false);
  for (uint32_t x=0;x<capacity;++x) {
    enabled[x]=state[x]!=kNone;
    owner[x]=enabled[x] ? state[x] : 0;
  }
  std::vector<uint32_t> freq(256,0), where(256,0);
  for (uint32_t e=0;e<n;++e) if (!rows) freq[e]=word(input,e);
  for (uint32_t t=0;t<rows;++t)
    for (uint32_t x=0;x<used;++x) {
      const uint32_t e=word(input,size_t(t)*2*used+x);
      if (e<n) ++freq[e];
    }
  for (uint32_t x=0;x<256;++x)
    if (owner[x]) {
      if (owner[x]>256) return failure("studio: expert_plan owner names no expert");
      where[owner[x]-1]=x+1;
    }
  uint32_t total=0;
  for (uint32_t e=0;e<256;++e) if (freq[e] && !where[e]) ++total;

  // Score bits of slots whose expert is idle, and 0 for an empty slot; every other slot is not evictable.
  // Scores are never negative, so their bits order like the floats.
  std::vector<uint32_t> key(256,kNone);
  for (uint32_t s=0;s<256;++s)
    if (enabled[s] && (!owner[s] || !freq[owner[s]-1])) key[s]=owner[s] ? state[256+owner[s]-1] : 0;

  std::vector<uint32_t> rank(256,0), victim(256,0), mapped(256,0);
  for (uint32_t e=0;e<256;++e)
    if (freq[e] && !where[e]) {
      uint32_t r=0;
      for (uint32_t i=0;i<n;++i) if (!where[i] && (freq[i]>freq[e] || (freq[i]==freq[e] && i<e))) ++r;
      rank[e]=r;
    }
  for (uint32_t s=0;s<256;++s)
    if (key[s]!=kNone) {
      uint32_t oldest=0;
      for (uint32_t i=0;i<n;++i) if (key[i]<key[s] || (key[i]==key[s] && i<s)) ++oldest;
      victim[oldest]=s+1;
    }
  for (uint32_t e=0;e<256;++e) {
    if (freq[e] && !where[e]) {
      const uint32_t r=rank[e], slot=victim[r];
      mapped[e]=slot;
      mail[2+r]=e | (slot<<16);
      plan[512+r]=e;
      plan[256+e]=r+1;
    } else {
      mapped[e]=where[e];
    }
    plan[e]=freq[e] ? mapped[e] : 0;
  }
  plan[768]=total;
  hit=!total;
  if (total) {
    mail[0]=layer;
    mail[1]=total;
  }
  uint32_t sum=0;
  for (uint32_t e=0;e<256;++e) sum+=freq[e];
  const float scale=rows ? 1.0f : float(used)*(1.0f/float(sum));
  for (uint32_t e=0;e<n;++e) {
    float score=std::bit_cast<float>(state[256+e])*std::bit_cast<float>(0x3F75257Du);
    if (freq[e]) score+=std::min(float(freq[e])*scale,1.0f);
    state[256+e]=std::bit_cast<uint32_t>(score);
  }
  if (rows==1)
    for (uint32_t x=0;x<used;++x) {
      const uint32_t e=word(input,x);
      if (e>=256) return failure("studio: expert_plan expert id out of range");
      slots[x]=mapped[e]-1;
      slots[kRouteWords+x]=where[e] ? slots[x] : kNone;
      slots[2*kRouteWords+x]=where[e] ? kNone : slots[x];
    }

  std::map<std::string,std::vector<char>> out;
  const auto fill=[&](const std::string& name, size_t words, const std::vector<uint32_t>& values) {
    auto& bytes=out[name];
    bytes.assign(size_of(spec,name),0);
    for (size_t i=0;i<words;++i) put(bytes,i,values[i]);
  };
  fill(args[1],kStateWords,state);
  fill(args[2],kPlanWords,plan);
  fill(args[3],listed,slots);
  fill(args[4],1,std::vector<uint32_t>{hit});
  fill(args[5],kMailWords,mail);
  std::vector<char> result;
  for (const auto& id:spec.outputs) {
    const auto it=out.find(id);
    if (it==out.end()) return failure("studio: expert_plan outputs must be state, plan, slots, hit and mail");
    result.insert(result.end(),it->second.begin(),it->second.end());
  }
  return result;
}
}
