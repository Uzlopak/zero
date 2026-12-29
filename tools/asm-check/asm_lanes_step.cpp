#include "asm_lanes_step.hpp"
#include "asm_lanes_value.hpp"
#include "asm_message.hpp"
#include <charconv>

namespace zero {
namespace {
void forget(AsmLanes& lanes, uint32_t first, uint32_t count) {
  for (uint32_t r=first;r<first+count && r<lanes.registers.size();++r) lanes.registers[r]={};
}

// The registers a send or a dpas answers with.
uint32_t answered(const AsmInstruction& in) {
  if (in.base=="dpas" || in.base=="dpasw") {
    uint32_t rows=8;
    const auto tail=in.opcode.substr(in.opcode.find('x')+1);
    std::from_chars(tail.data(),tail.data()+tail.size(),rows);
    return rows;
  }
  if (const auto message=asm_message(in)) return message->response;
  // Another message, or a descriptor in a register: up to the end of the file.
  return 256;
}

AsmLaneValue result(const AsmInstruction& in, const std::vector<AsmLaneValue>& v) {
  const auto base=in.base;
  if (base=="mov" && v.size()==1) return v[0];
  if ((base=="add" || base=="addc") && v.size()==2) return asm_lane_sum(v[0],v[1]);
  if (base=="add3" && v.size()==3) return asm_lane_sum(asm_lane_sum(v[0],v[1]),v[2]);
  if (base=="mul" && v.size()==2) return asm_lane_product(v[0],v[1]);
  if (base=="mad" && v.size()==3) return asm_lane_sum(v[0],asm_lane_product(v[1],v[2]));
  if (base=="shl" && v.size()==2) return asm_lane_shift(v[0],v[1]);
  // Anything computed from values that are the same in every lane is the same in every lane; what a `sel` picks is not.
  for (const auto& value:v)
    if (!value.known || value.step) return {};
  if (v.empty() || (base=="sel" && !in.predicate_flag.empty())) return {};
  return {true,false,0,{}};
}

// The register an instruction reads lane by lane: the one that brings the step, else the first.
const AsmOperand* walked(const AsmInstruction& in, const std::vector<AsmLaneValue>& v) {
  const AsmOperand* found=nullptr;
  for (size_t i=1;i<in.operands.size();++i) {
    const auto& source=in.operands[i];
    if (source.file!=AsmFile::grf || source.indirect || source.region=="0;1,0" || source.region=="0") continue;
    if (v[i-1].step) return &source;
    if (!found) found=&source;
  }
  return found;
}

// Whether register `r` of those `in` writes from `first` on has a gap before it: `add rN r(N-1) c` with a constant other
// than what the lanes of a register cover, or what the register it is computed from had.
bool gap_before(const AsmInstruction& in, const std::vector<AsmLaneValue>& v, const AsmLane& next, uint32_t first,
    uint32_t r, const AsmLanes& lanes) {
  const AsmOperand* from=walked(in,v);
  if (!from || next.kind==AsmLaneKind::unknown) return false;
  const uint32_t element=next.kind==AsmLaneKind::pair ? 8 : next.bytes;
  const uint32_t held=from->reg+(r-first)*asm_type_bytes(from->type)/element;
  if (r==first && in.base=="add" && v.size()==2 && from->reg+1==r && !from->sub && in.lanes*element==kRegisterBytes) {
    const auto& other=from==&in.operands[1] ? v[1] : v[0];
    if (other.constant) return *other.constant!=next.step*int64_t(in.lanes);
  }
  // In place, and in the further registers of a source that is as long, what was there stays.
  if (r==first ? held!=r : held==from->reg) return false;
  return held<lanes.registers.size() && lanes.registers[held].gap;
}
}

bool asm_join(AsmLanes& into, const AsmLanes& from) {
  bool changed=false;
  for (size_t r=0;r<into.registers.size();++r) {
    AsmLane& held=into.registers[r];
    if (held.kind==AsmLaneKind::unknown) continue;
    AsmLane other=from.registers[r];
    const bool gap=held.gap && other.gap;   // only a gap that every way shows
    other.gap=held.gap;
    if (!(held==other)) held={};
    else if (held.gap!=gap) held.gap=false;
    else continue;
    changed=true;
  }
  return changed;
}

Status asm_lanes_step(const AsmInstruction& in, AsmLanes& lanes) {
  if (in.operands.empty()) return {};
  const auto& to=in.operands[0];
  if (to.indirect) { forget(lanes,0,256); return {}; }
  if (to.file!=AsmFile::grf) return {};
  if (in.base.starts_with("send") || in.base=="dpas" || in.base=="dpasw") {
    forget(lanes,to.reg,answered(in));
    return {};
  }
  const uint32_t width=asm_type_bytes(to.type), count=in.lanes ? in.lanes : 1;
  std::vector<AsmLaneValue> values;
  for (size_t i=1;i<in.operands.size();++i) {
    ZERO_ASSIGN(value,asm_lane_source(in.operands[i],lanes,count,width));
    values.push_back(value);
  }
  const auto out=result(in,values);
  ZERO_ASSIGN(bytes,asm_operand_bytes(to,count,true));
  if (bytes.empty()) return {};
  const bool pair=width==4 && to.region=="2";
  // The high dwords of qwords leave what is known of the low ones.
  if (pair && to.sub%2==1) return {};
  AsmLane next;
  // One lane, a part of a register from the middle or a predicate: nothing to say about the lanes.
  if (out.known && count>1 && to.sub==0 && in.predicate_flag.empty() && (pair || to.region=="1"))
    next={pair ? AsmLaneKind::pair : AsmLaneKind::lanes,uint8_t(width),out.scaled,out.step};
  const uint32_t first=bytes.front()/kRegisterBytes, last=bytes.back()/kRegisterBytes;
  // A write of new values ends what was known of the register behind them; one in place moves them along.
  const AsmOperand* from=walked(in,values);
  if ((!from || from->reg!=first) && last+1<lanes.registers.size()) lanes.registers[last+1].gap=false;
  for (uint32_t r=first;r<=last && r<lanes.registers.size();++r) {
    AsmLane written=next;
    written.gap=gap_before(in,values,next,first,r,lanes);
    lanes.registers[r]=written;
  }
  return {};
}
}
