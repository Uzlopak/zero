#include "check_widen.hpp"
#include "asm_cfg.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <format>

namespace zero {
namespace {
constexpr uint32_t kWorth=4, kWidest=16, kWhole=8;       // lanes a single instruction of a run may have

bool plain(const AsmInstruction& in) {
  constexpr std::array<std::string_view,12> kBases{"mov","add","add3","mul","mad","and","or","xor","shl","shr","asr","math"};
  return std::ranges::contains(kBases,in.base) && std::has_single_bit(in.lanes) && in.lanes<=kWhole && in.flag.empty() &&
      !in.operands.empty() && std::ranges::all_of(in.operands,[](const AsmOperand& o) {
        return !o.indirect && (o.file==AsmFile::grf || o.file==AsmFile::immediate);
      });
}

int64_t element(const AsmOperand& o) {
  const uint32_t bytes=asm_type_bytes(o.type);
  return bytes ? int64_t(o.reg)*kRegisterBytes/bytes+o.sub : 0;
}

// Whether every operand holds 16-bit data of one kind: 8 lanes then fill half a register and 16 the whole one. A conversion from 32
// bits is wrong at 16 lanes, `mad` and `math` are not tried there, and a SIMD8 kernel needs (W) for 16.
bool narrow(const AsmInstruction& in, const AsmInfo& info, bool first) {
  if (in.lanes!=kWhole || in.base=="mad" || in.base=="math" || (info.simd<kWidest && in.predicate!="W")) return false;
  // All FP16 or all integer words: a conversion between the two reads other words of the register.
  const bool fp16=!in.operands.empty() && in.operands[0].type=="hf";
  return std::ranges::all_of(in.operands,[&](const AsmOperand& o) {
    const bool scalar=o.region=="0;1,0" || o.region=="0;0" || o.region=="0";
    // The first half has to start a register: 16 lanes from the middle of one would cross into the next.
    return (fp16 ? o.type=="hf" : o.type=="w" || o.type=="uw") && (!first || o.file!=AsmFile::grf || scalar || !o.sub);
  });
}

// Whether `now` continues `first`, `along` elements further; `steps` says which sources move along, set by the second.
// Its lanes are those of the one before, or half: an odd width split into a chain, whose regions differ by width.
bool continues(const AsmInstruction& first, const AsmInstruction& now, uint32_t along, std::vector<int>& steps) {
  if (!plain(now) || now.labelled || now.base!=first.base || now.predicate!=first.predicate ||
      now.operands.size()!=first.operands.size()) return false;
  for (size_t i=0;i<now.operands.size();++i) {
    const auto &a=first.operands[i], &b=now.operands[i];
    if (a.file!=b.file || a.type!=b.type || a.modifier!=b.modifier || (a.region!=b.region && first.lanes==now.lanes))
      return false;
    if (!i) { if (element(b)!=element(a)+along) return false; continue; }
    const bool same=a.text==b.text;
    const bool scalar=a.region=="0;1,0" || a.region=="0;0" || a.region=="0";
    const bool moves=a.file==AsmFile::grf && element(b)==element(a)+along &&
        (now.lanes==1 || b.region=="1;1,0" || b.region=="1;0");
    const bool stays=same && (a.file==AsmFile::immediate || scalar);
    if (steps[i]<0) steps[i]=moves ? 1 : 0;
    if (steps[i] ? !moves : !stays) return false;
  }
  return true;
}

// Whether `now` reads bytes that one of the run before it wrote.
Result<bool> reads(const AsmProgram& program, size_t start, size_t now) {
  const auto& in=program.code[now];
  for (size_t before=start;before<now;++before) {
    ZERO_ASSIGN(written,asm_operand_bytes(program.code[before].operands[0],program.code[before].lanes,true));
    for (size_t i=1;i<in.operands.size();++i) {
      ZERO_ASSIGN(read,asm_operand_bytes(in.operands[i],in.lanes,false));
      if (std::ranges::any_of(read,[&](uint32_t byte) { return std::ranges::binary_search(written,byte); })) return true;
    }
  }
  return false;
}
}

Result<std::vector<Finding>> check_widen(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  const auto looped=asm_in_loops(program);
  for (size_t i=0;i<program.code.size();) {
    const auto& first=program.code[i];
    size_t end=i+1;
    uint32_t last=first.lanes, total=first.lanes;
    std::string chain=std::to_string(first.lanes);
    bool halved=false;
    if (plain(first)) {
      std::vector<int> steps(first.operands.size(),-1);
      while (end<program.code.size()) {
        const auto& now=program.code[end];
        const bool whole=total==kWhole && narrow(first,info,true) && narrow(now,info,false);
        const bool half=now.lanes*2==last, even=now.lanes==last && !halved && (last<kWhole || whole);
        if (!(half || even) || !continues(first,now,total,steps)) break;
        ZERO_ASSIGN(chained,reads(program,i,end));
        if (chained) break;
        halved|=half;
        last=now.lanes;
        total+=last;
        chain+="+"+std::to_string(last);
        ++end;
      }
    }
    const uint32_t count=uint32_t(end-i), lanes=first.lanes;
    const uint32_t all=std::min(halved ? std::bit_ceil(total) : std::bit_floor(total),kWidest);
    if (plain(first) && all>=kWorth && count>1) {
      const auto what=halved
          ? std::format("a chain of {} lanes on neighbouring elements: padded to a full width, one of {} lanes does them",
              chain,all)
          : std::format("{} instructions of {} lane{} on neighbouring elements: one of {} lanes does them",count,lanes,
              lanes>1 ? "s" : "",all);
      findings.push_back({first.line,"widen",looped[i] ? AsmLevel::speed : AsmLevel::report,what,0,{}});
    }
    i=end;
  }
  return findings;
}
}
