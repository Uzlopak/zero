#include "asm_lanes_value.hpp"
#include <charconv>

namespace zero {
namespace {
std::optional<int64_t> number(const AsmOperand& operand) {
  auto text=operand.text.substr(0,operand.text.find(':'));
  if (text.starts_with('-') || text.starts_with('~')) text.remove_prefix(1);
  int base=10;
  if (text.starts_with("0x")) { text.remove_prefix(2); base=16; }
  uint64_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value,base);
  if (error!=std::errc{} || end!=text.data()+text.size() || operand.modifier=='~') return {};
  return operand.modifier=='-' ? -int64_t(value) : int64_t(value);
}

// The eight nibbles of a `:v` or `:uv` immediate. Beside a dword lane i takes nibble 2i, else nibble i.
AsmLaneValue vector(const AsmOperand& operand, uint32_t count, uint32_t width) {
  const auto bits=number(operand);
  if (!bits || count<2) return {};
  const auto at=[&](uint32_t lane) {
    const uint32_t nibble=(width==4 ? 2*lane : lane)%8;
    const int64_t value=(*bits>>(4*nibble))&0xF;
    return operand.type=="v" && value>7 ? value-16 : value;
  };
  const int64_t step=at(1)-at(0);
  for (uint32_t lane=2;lane<count;++lane)
    if (at(lane)-at(lane-1)!=step) return {};
  return {true,false,step,{}};
}
}

Result<AsmLaneValue> asm_lane_source(const AsmOperand& operand, const AsmLanes& lanes, uint32_t count, uint32_t width) {
  if (operand.file==AsmFile::immediate) {
    if (operand.type=="v" || operand.type=="uv") return vector(operand,count,width);
    return AsmLaneValue{true,false,0,number(operand)};
  }
  // A scalar region gives every lane the same element, whatever the register holds.
  if (operand.region=="0;1,0" || operand.region=="0") return AsmLaneValue{true,false,0,{}};
  if (operand.file!=AsmFile::grf || operand.indirect || operand.modifier=='~' || operand.modifier=='a' ||
      operand.reg>=lanes.registers.size() || operand.region.empty() || count<2) return AsmLaneValue{};
  const AsmLane& held=lanes.registers[operand.reg];
  const uint32_t bytes=asm_type_bytes(operand.type);
  if (held.kind==AsmLaneKind::unknown || !bytes) return AsmLaneValue{};
  ZERO_ASSIGN(at,asm_region_elements(operand.region,count,false));
  const int64_t stride=int64_t(at[1])-int64_t(at[0]);
  for (size_t lane=2;lane<at.size();++lane)
    if (int64_t(at[lane])-int64_t(at[lane-1])!=stride) return AsmLaneValue{};
  const int64_t sign=operand.modifier=='-' ? -1 : 1;
  // The lanes have to land on the held elements, one after the other or every n-th: also on their low parts.
  const int64_t apart=stride*int64_t(bytes), size=held.kind==AsmLaneKind::pair ? 8 : held.bytes;
  if (!apart) return AsmLaneValue{true,false,0,{}};
  if (apart%size || bytes>size || int64_t(operand.sub)*bytes%size) return AsmLaneValue{};
  return AsmLaneValue{true,held.scaled,sign*held.step*(apart/size),{}};
}

AsmLaneValue asm_lane_sum(const AsmLaneValue& a, const AsmLaneValue& b) {
  // A step with a factor nobody knows cannot be added to another.
  if (!a.known || !b.known || (a.step && b.step && (a.scaled || b.scaled))) return {};
  return {true,a.step ? a.scaled : b.scaled,a.step+b.step,{}};
}

AsmLaneValue asm_lane_product(const AsmLaneValue& a, const AsmLaneValue& b) {
  if (!a.known || !b.known || (a.step && b.step)) return {};
  if (!a.step && !b.step) return {true,false,0,{}};
  const AsmLaneValue& grows=a.step ? a : b;
  const AsmLaneValue& factor=a.step ? b : a;
  if (factor.constant) return {true,grows.scaled,grows.step**factor.constant,{}};
  return {true,true,grows.step,{}};
}

AsmLaneValue asm_lane_shift(const AsmLaneValue& value, const AsmLaneValue& by) {
  if (!value.known || !by.known || by.step) return {};
  if (by.constant) return {true,value.scaled,value.step<<(*by.constant&31),{}};
  return {true,value.step!=0 || value.scaled,value.step,{}};
}
}
