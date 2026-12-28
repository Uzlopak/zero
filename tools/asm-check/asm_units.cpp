#include "asm_units.hpp"

namespace zero {
Result<AsmUnits> asm_units(const AsmOperand& operand, uint32_t lanes, bool destination) {
  AsmUnits units;
  if (operand.file==AsmFile::flag) units.touched=units.full={asm_flag_unit(operand.reg,operand.sub)};
  else if (operand.file==AsmFile::acc) units.touched=units.full={kUnitAcc+operand.reg%32};
  else if (operand.file==AsmFile::address) {
    const uint32_t bytes=operand.type.empty() ? 4 : asm_type_bytes(operand.type);
    ZERO_ASSIGN(elements,asm_region_elements(operand.region.empty() ? std::string_view("1") : operand.region,
        std::max(lanes,1u),destination));
    for (const uint32_t element:elements)
      for (uint32_t at=(operand.sub+element)*bytes;at<(operand.sub+element+1)*bytes && at<32;at+=2) {
        const uint32_t unit=kUnitAddress+at/2;
        if (!std::ranges::contains(units.touched,unit)) units.touched.push_back(unit);
      }
    std::ranges::sort(units.touched);
    units.full=units.touched;
  }
  else {
    ZERO_ASSIGN(bytes,asm_operand_bytes(operand,std::max(lanes,1u),destination));
    // A dword is covered completely when all four of its bytes are.
    for (size_t i=0;i<bytes.size();) {
      const uint32_t dword=bytes[i]/4;
      if (dword>=kUnitFlag) return failure("register beyond the file: "+std::string(operand.text));
      size_t end=i;
      while (end<bytes.size() && bytes[end]/4==dword) ++end;
      units.touched.push_back(dword);
      if (end-i==4) units.full.push_back(dword);
      i=end;
    }
  }
  return units;
}

std::vector<uint32_t> asm_whole(uint32_t reg, uint32_t count) {
  std::vector<uint32_t> dwords;
  for (uint32_t d=reg*8;d<(reg+count)*8 && d<kUnitFlag;++d) dwords.push_back(d);
  return dwords;
}
}
