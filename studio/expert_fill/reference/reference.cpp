// What `expert_fill` computes, for the mode in args[11] (0 prefill copy, 1 decode compact, 2 direct verify).
// Expert e has a slot (plan[e], one-based, 0 none) and a staging source (plan[256+e], one-based, 0 none).
// Units are 16-byte vectors: gate and up hold gu units an expert, down holds dn, a staging row holds 2*gu+dn.
// A slot with a source takes the staged weights; the gathered copy of expert e is the source, else the slot.
// Mode 1 visits only the list plan[512+j] for j < plan[768]; mode 2 ignores sources and gathers the slots.
#include "studio/reference.hpp"
#include <cstring>
#include <map>

namespace zero {
namespace {
constexpr size_t kUnit=16;
constexpr size_t kExperts=256;  // plan: expert e at e, 256+e; the miss list at 512+j; the count at 768
constexpr size_t kPlanWords=769;

uint32_t word(const std::vector<char>& v, size_t i) {
  uint32_t x;
  std::memcpy(&x,v.data()+i*4,4);
  return x;
}

void store(std::vector<char>& v, size_t i, uint32_t x) { std::memcpy(v.data()+i*4,&x,4); }

Status move_units(std::vector<char>& dst, size_t dst_unit, const std::vector<char>& src, size_t src_unit, size_t units) {
  if ((dst_unit+units)*kUnit>dst.size() || (src_unit+units)*kUnit>src.size())
    return failure("studio: expert_fill copies past the end of a buffer");
  std::memcpy(dst.data()+dst_unit*kUnit,src.data()+src_unit*kUnit,units*kUnit);
  return {};
}
}

Result<std::vector<char>> studio_reference_expert_fill(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=13 || spec.outputs.size()==0)
    return failure("studio: expert_fill takes staging, gate, up, down, all_gate, all_up, all_down, plan, state, gu, dn, mode, first");
  ZERO_ASSIGN(gu,parse_number<uint32_t>(args[9],"gu"));
  ZERO_ASSIGN(dn,parse_number<uint32_t>(args[10],"dn"));
  ZERO_ASSIGN(mode,parse_number<uint32_t>(args[11],"mode"));
  ZERO_ASSIGN(first,parse_number<uint32_t>(args[12],"first"));
  if (mode>2 || spec.elements>kExperts) return failure("studio: expert_fill needs mode 0, 1 or 2 and at most 256 experts");

  std::map<std::string,std::vector<char>> bytes;
  for (const auto& buffer:spec.buffers) {
    const auto in=inputs.find(buffer.name);
    bytes[buffer.name]=in!=inputs.end() ? in->second : std::vector<char>(buffer.bytes,0);
  }
  const auto buffer=[&](size_t arg) -> Result<std::vector<char>*> {
    const auto it=bytes.find(args[arg]);
    if (it==bytes.end()) return failure("studio: expert_fill argument "+args[arg]+" is not a buffer");
    return &it->second;
  };
  ZERO_ASSIGN(staging,buffer(0));
  ZERO_ASSIGN(gate,buffer(1));
  ZERO_ASSIGN(up,buffer(2));
  ZERO_ASSIGN(down,buffer(3));
  ZERO_ASSIGN(all_gate,buffer(4));
  ZERO_ASSIGN(all_up,buffer(5));
  ZERO_ASSIGN(all_down,buffer(6));
  ZERO_ASSIGN(plan,buffer(7));
  ZERO_ASSIGN(state,buffer(8));
  if (plan->size()<kPlanWords*4) return failure("studio: expert_fill plan holds 769 words");

  const uint32_t total=word(*plan,768);
  for (size_t j=0;j<spec.elements;++j) {
    if (mode==1 && j>=total) break;
    const size_t e=mode==1 ? word(*plan,512+j) : j;
    if (e>=kExperts) return failure("studio: expert_fill expert index past 256");
    const uint32_t slot=word(*plan,e), src=word(*plan,256+e);
    if (!slot && !src) continue;
    if (slot && src) {
      if (size_t(slot-1)*4>=state->size()) return failure("studio: expert_fill slot past state");
      store(*state,slot-1,uint32_t(first+e+1));
    }
    if (mode==2 && !slot) continue;
    if (mode!=2 && src) {
      const size_t base=size_t(src-1)*(2*gu+dn);
      if (slot) {
        ZERO_CHECK(move_units(*gate,size_t(slot-1)*gu,*staging,base,gu));
        ZERO_CHECK(move_units(*up,size_t(slot-1)*gu,*staging,base+gu,gu));
        ZERO_CHECK(move_units(*down,size_t(slot-1)*dn,*staging,base+2*gu,dn));
      }
      if (!(mode==1 && slot)) {
        ZERO_CHECK(move_units(*all_gate,e*gu,*staging,base,gu));
        ZERO_CHECK(move_units(*all_up,e*gu,*staging,base+gu,gu));
        ZERO_CHECK(move_units(*all_down,e*dn,*staging,base+2*gu,dn));
      }
    } else if (mode!=1) {
      ZERO_CHECK(move_units(*all_gate,e*gu,*gate,size_t(slot-1)*gu,gu));
      ZERO_CHECK(move_units(*all_up,e*gu,*up,size_t(slot-1)*gu,gu));
      ZERO_CHECK(move_units(*all_down,e*dn,*down,size_t(slot-1)*dn,dn));
    }
  }

  std::vector<char> out;
  for (const auto& id:spec.outputs) {
    const auto it=bytes.find(id);
    if (it==bytes.end()) return failure("studio: expert_fill output "+id+" is not a buffer");
    out.insert(out.end(),it->second.begin(),it->second.end());
  }
  return out;
}
}
