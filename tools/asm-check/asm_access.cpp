#include "asm_access.hpp"
#include <algorithm>
#include <array>
#include <charconv>
#include <span>

namespace zero {
namespace {
void add_range(std::vector<uint32_t>& bytes, uint32_t first, uint32_t count) {
  for (uint32_t i=0;i<count;++i) bytes.push_back(first+i);
}

// The a0 subregisters an indirect operand takes its addresses from: one, or with a `<w,h>` region one each `w` lanes.
Status add_addresses(const AsmOperand& operand, uint32_t lanes, std::vector<uint32_t>& reads) {
  uint32_t count=1;
  if (!operand.region.empty() && operand.region.find(';')==operand.region.npos && operand.region.find(',')!=operand.region.npos) {
    ZERO_ASSIGN(width,parse_number<uint32_t>(operand.region.substr(0,operand.region.find(',')),"region"));
    count=width ? std::max(1u,lanes/width) : 1;
  }
  add_range(reads,kAsmAddress+operand.sub*2,count*2);
  return {};
}

// The elements of a0, a flag or an accumulator, from the byte where the register starts.
Status add_elements(const AsmOperand& operand, uint32_t base, uint32_t lanes, bool destination, std::vector<uint32_t>& bytes) {
  const uint32_t size=asm_type_bytes(operand.type);
  ZERO_ASSIGN(elements,asm_region_elements(operand.region,lanes,destination));
  for (const uint32_t e:elements) add_range(bytes,base+(operand.sub+e)*size,size);
  return {};
}

Status add_operand(const AsmOperand& operand, uint32_t lanes, bool destination, AsmAccess& access) {
  auto& bytes=destination ? access.writes : access.reads;
  if (operand.indirect) return add_addresses(operand,lanes,access.reads);
  if (operand.file==AsmFile::address) return add_elements(operand,kAsmAddress,lanes,destination,bytes);
  if (operand.file==AsmFile::flag) return add_elements(operand,kAsmFlag+operand.reg*4,lanes,destination,bytes);
  if (operand.file==AsmFile::acc) return add_elements(operand,kAsmAccumulator+operand.reg*kRegisterBytes,lanes,destination,bytes);
  ZERO_ASSIGN(found,asm_operand_bytes(operand,lanes,destination));
  if (!destination && !found.empty()) access.sources.push_back({found.front()/kRegisterBytes,found.back()/kRegisterBytes});
  bytes.insert(bytes.end(),found.begin(),found.end());
  return {};
}

// The lane the flag bits start at: the `M16` of `(16|M16)`.
uint32_t first_lane(std::string_view text) {
  uint32_t lane=0;
  if (const size_t at=text.find("|M");at!=std::string_view::npos)
    static_cast<void>(std::from_chars(text.data()+at+2,text.data()+text.size(),lane));
  return lane;
}

// `length` bytes of the flag `fR.S`, from the byte that holds lane `lane`: one bit a lane, to the end of fR at most.
void add_flag(std::string_view flag, uint32_t lane, uint32_t length, std::vector<uint32_t>& bytes) {
  if (flag.size()<4) return;
  const uint32_t from=uint32_t(flag[3]-'0')*2+lane/8;
  if (from<4) add_range(bytes,kAsmFlag+uint32_t(flag[1]-'0')*4+from,std::min(length,4-from));
}

uint32_t flag_bytes(uint32_t lanes) { return std::max((lanes+7)/8,1u); }

// A guard reads the bits of its lanes; with `.any` or `.all` it looks further, and takes the whole register.
void add_guard(const AsmInstruction& in, std::vector<uint32_t>& bytes) {
  const bool wide=in.predicate.find(".any")!=std::string_view::npos || in.predicate.find(".all")!=std::string_view::npos;
  add_flag(in.predicate_flag,first_lane(in.text),wide ? 4 : flag_bytes(in.lanes),bytes);
}

// The flags a line names beside its operands, and the accumulator it uses without naming it.
void add_implicit(const AsmInstruction& in, AsmAccess& access) {
  add_guard(in,access.guard);
  // `sel` with a condition takes a minimum or maximum and leaves the flag alone.
  if (in.base!="sel" && in.base!="csel") add_flag(in.flag,first_lane(in.text),flag_bytes(in.lanes),access.writes);
  if (in.base=="mac" || in.base=="mach") add_range(access.reads,kAsmAccumulator,in.lanes*4);
  if (in.base=="mach" || in.base=="addc" || in.base=="subb" || in.has_tag("AccWrEn"))
    add_range(access.writes,kAsmAccumulator,in.lanes*4);
}

void unique(std::vector<uint32_t>& v) {
  std::ranges::sort(v);
  const auto extra=std::ranges::unique(v);
  v.erase(extra.begin(),extra.end());
}
}

Result<AsmAccess> asm_access(const AsmInstruction& in) {
  AsmAccess access;
  constexpr std::array<std::string_view,8> kJumps{"jmpi","goto","join","while","if","else","endif","illegal"};
  access.boundary=std::ranges::contains(kJumps,in.base);
  access.opaque=!access.boundary && (in.base=="nop" || in.base=="sync" || in.base.starts_with("send") || in.base.starts_with("dpas"));
  // Of jumps, messages and dpas only the flag that guards them is followed.
  if (access.boundary || access.opaque) {
    add_guard(in,access.guard);
    return access;
  }
  constexpr std::array<std::string_view,15> kTimed{"add","mul","mad","sel","cmp","and","or","xor","shl","shr","asr",
      "add3","bfn","csel","dp4a"};
  access.banked=std::ranges::contains(kTimed,in.base);
  bool any_float=false, any_integer=false, any_wide=false, float_result=false, destination=true;
  for (const auto& operand:in.operands) {
    if (!operand.type.empty()) {
      (asm_floating(operand.type) ? any_float : any_integer)=true;
      any_wide=any_wide || asm_type_bytes(operand.type)==8;
      if (destination) float_result=asm_floating(operand.type);
    }
    ZERO_CHECK(add_operand(operand,in.lanes,destination,access));
    destination=false;
  }
  add_implicit(in,access);
  unique(access.reads); unique(access.writes);
  // The result decides the unit of a conversion.
  if (in.base=="math") access.unit=AsmUnit::none;
  else if (any_wide) access.unit=AsmUnit::other;
  else access.unit=float_result || !any_integer ? AsmUnit::floating : AsmUnit::integer;
  return access;
}
}
