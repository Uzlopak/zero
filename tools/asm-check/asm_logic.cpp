#include "asm_logic.hpp"
#include "asm_uses.hpp"
#include "check_tokens_counters.hpp"
#include <algorithm>
#include <charconv>

namespace zero {
namespace {
bool integer(std::string_view type) {
  constexpr std::array<std::string_view,8> kTypes{"ub","b","uw","w","ud","d","uq","q"};
  return std::ranges::contains(kTypes,type);
}

// The function an instruction's name stands for and how many sources it takes.
std::optional<AsmLogic> named(const AsmInstruction& in) {
  if (in.opcode=="and") return AsmLogic{0x8,2,{}};
  if (in.opcode=="or") return AsmLogic{0xE,2,{}};
  if (in.opcode=="xor") return AsmLogic{0x6,2,{}};
  if (in.opcode=="not") return AsmLogic{0x1,1,{}};
  if (!in.opcode.starts_with("bfn.0x")) return {};
  const auto digits=in.opcode.substr(6);
  uint8_t table=0;
  const auto [end,error]=std::from_chars(digits.data(),digits.data()+digits.size(),table,16);
  if (error!=std::errc{} || end!=digits.data()+digits.size()) return {};
  return AsmLogic{table,3,{}};
}

// The table read with input `i` inverted.
uint8_t inverted(uint8_t table, uint32_t i) {
  uint8_t out=0;
  for (uint32_t row=0;row<8;++row) out|=uint8_t((table>>(row^(1u<<i))&1)<<row);
  return out;
}

// An immediate as the 64 bits an instruction of a wider type sees: extended by its own signedness.
std::optional<uint64_t> widened(const AsmOperand& operand) {
  if (!integer(operand.type)) return {};
  const auto value=asm_immediate(operand);
  if (!value) return {};
  const uint32_t width=8*asm_type_bytes(operand.type);
  if (width==64) return uint64_t(*value);
  uint64_t out=uint64_t(*value)&((uint64_t(1)<<width)-1);
  const bool sign=operand.type=="b" || operand.type=="w" || operand.type=="d";
  if (sign && out>>(width-1)&1) out|=~uint64_t(0)<<width;
  return out;
}
}

Result<std::optional<AsmLogic>> asm_logic(const AsmInstruction& in) {
  auto logic=named(in);
  if (!logic || in.operands.size()!=logic->inputs+1 || !in.flag.empty() || in.has_tag("AccWrEn")) return std::nullopt;
  const AsmOperand& to=in.operands[0];
  if (to.file!=AsmFile::grf || to.indirect || to.modifier || !integer(to.type)) return std::nullopt;
  const uint32_t size=asm_type_bytes(to.type), inputs=logic->inputs;
  ZERO_ASSIGN(places,asm_region_elements(to.region,in.lanes,true));
  logic->bytes.resize(places.size()*size);
  for (uint32_t lane=0;lane<places.size();++lane)
    for (uint32_t b=0;b<size;++b)
      logic->bytes[lane*size+b].slot=to.reg*kRegisterBytes+(to.sub+places[lane])*size+b;
  for (uint32_t i=0;i<inputs;++i) {
    const AsmOperand& from=in.operands[i+1];
    if (from.file==AsmFile::immediate) {
      const auto value=widened(from);
      if (!value) return std::nullopt;
      for (size_t k=0;k<logic->bytes.size();++k)
        logic->bytes[k].from[i]=asm_logic_constant(uint32_t(*value>>(8*(k%size))&0xFF));
      continue;
    }
    if (from.file!=AsmFile::grf || from.indirect || !integer(from.type) || asm_type_bytes(from.type)!=size) return std::nullopt;
    if (from.modifier) {
      if ((from.modifier!='-' && from.modifier!='~') || inputs==3) return std::nullopt;
      logic->table=inverted(logic->table,i);
    }
    ZERO_ASSIGN(elements,asm_region_elements(from.region,in.lanes,false));
    for (uint32_t lane=0;lane<elements.size();++lane)
      for (uint32_t b=0;b<size;++b)
        logic->bytes[lane*size+b].from[i]=int32_t(from.reg*kRegisterBytes+(from.sub+elements[lane])*size+b);
  }
  // Only the rows that the inputs can reach count.
  logic->table&=uint8_t((1u<<(1u<<inputs))-1);
  std::ranges::sort(logic->bytes,{},&AsmLogicByte::slot);
  for (const AsmLogicByte& byte:logic->bytes) {
    if (byte.slot>=kSlotFlag) return std::nullopt;
    for (uint32_t i=0;i<inputs;++i)
      if (byte.from[i]>=int32_t(kSlotFlag)) return std::nullopt;
  }
  return logic;
}
}
