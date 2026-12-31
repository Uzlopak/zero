#include "check_tokens_access.hpp"
#include <algorithm>
#include <array>

namespace zero {
namespace {
void unite(std::vector<uint32_t>& into, const std::vector<uint32_t>& from) {
  std::vector<uint32_t> both;
  std::ranges::set_union(into,from,std::back_inserter(both));
  into=std::move(both);
}

// The message lengths are in the descriptor, the second source's in its `:n`.
Result<TokenAccess> send(const AsmInstruction& in, TokenNotes& notes) {
  TokenAccess access;
  const auto& ops=in.operands;
  if (ops.size()<5) { notes.insert({in.line,"send not understood, not checked"}); return access; }
  const auto descriptor=asm_descriptor(in);
  if (!descriptor) notes.insert({in.line,"descriptor in a register: lengths unknown, one register assumed"});
  const uint32_t mlen=descriptor ? (*descriptor>>25)&0xF : 1, rlen=descriptor ? (*descriptor>>20)&0x1F : 1;
  if (ops[0].file==AsmFile::grf) access.written=asm_whole(ops[0].reg,rlen);
  if (ops[1].file==AsmFile::grf) {
    access.read=asm_whole(ops[1].reg,mlen);
    // A one-lane transposed LSC message (bit 15) uses only the address at the start of the register: one dword, or two
    // for A64 (bits 7-8 = 3). The rest of the register may be written while the message is open.
    if (std::max(in.lanes,1u)==1 && descriptor && (*descriptor&0x8000) && (*descriptor&0x3F)!=0x1F)
      access.read.resize(std::min<size_t>(access.read.size(),((*descriptor>>7)&3)==3 ? 2 : 1));
  }
  if (ops[2].file==AsmFile::grf) {
    uint32_t length=1;
    if (!ops[2].type.empty()) { ZERO_ASSIGN(value,parse_number<uint32_t>(ops[2].type,"message length")); length=value; }
    unite(access.read,asm_whole(ops[2].reg,length));
  }
  return access;
}

uint32_t operand_bits(std::string_view type) {
  if (type=="u4" || type=="s4") return 4;
  if (type=="u2" || type=="s2") return 2;
  if (type=="ub" || type=="b") return 8;
  return type=="hf" || type=="bf" ? 16 : 32;
}

// dpas.8xR dst src0 src1 src2. A dpasw thread holds half of the rows of src2.
Result<TokenAccess> dpas(const AsmInstruction& in) {
  TokenAccess access;
  const size_t cross=in.opcode.find('x');
  if (cross==in.opcode.npos || in.operands.size()!=4) return failure("dpas not understood");
  ZERO_ASSIGN(rows,parse_number<uint32_t>(in.opcode.substr(cross+1),"dpas rows"));
  const uint32_t first=operand_bits(in.operands[2].type), second=operand_bits(in.operands[3].type);
  const uint32_t step=std::min(8u,32/std::max(first,second));
  const uint32_t source1=(8*8*step*first+255)/256;
  const uint32_t held=in.base=="dpasw" ? std::max(1u,rows/2) : rows;
  const std::array<uint32_t,4> count{rows,rows,source1,(held*8*step*second+255)/256};
  if (in.operands[0].file==AsmFile::grf) access.written=asm_whole(in.operands[0].reg,rows);
  for (size_t i=1;i<4;++i)
    if (in.operands[i].file==AsmFile::grf) unite(access.read,asm_whole(in.operands[i].reg,count[i]));
  return access;
}
}

std::optional<uint32_t> asm_beside(const TokenAccess& access, const std::vector<uint32_t>& result) {
  const auto own=[&](uint32_t unit) { return std::ranges::binary_search(result,unit); };
  if (std::ranges::any_of(access.written,own) || std::ranges::any_of(access.read,own)) return {};
  for (const uint32_t unit:access.read)
    if (std::ranges::any_of(result,[&](uint32_t r) { return asm_register_unit(r) && r/8==unit/8; })) return unit/8;
  return {};
}

std::optional<uint32_t> asm_descriptor(const AsmInstruction& in) {
  if (in.operands.empty() || !in.operands.back().text.starts_with("0x")) return {};
  const auto text=in.operands.back().text.substr(2);
  uint32_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value,16);
  if (error!=std::errc{} || end!=text.data()+text.size()) return {};
  return value;
}

Result<TokenAccess> token_access(const AsmInstruction& in, TokenNotes& notes) {
  constexpr std::array<std::string_view,19> kSkipped{"jmpi","goto","join","if","else","endif","while","break","cont","call","calla",
      "ret","brd","brc","halt","switchj","nop","sync","illegal"};
  if (std::ranges::contains(kSkipped,in.base) || in.operands.empty()) return TokenAccess{};
  if (in.base=="send" || in.base=="sendc") return send(in,notes);
  if (in.base=="dpas" || in.base=="dpasw") return dpas(in);
  TokenAccess access;
  if (std::ranges::any_of(in.operands,[](const AsmOperand& o) { return o.indirect; }))
    notes.insert({in.line,"indirect operand, not checked"});
  bool destination=true;
  for (const auto& operand:in.operands) {
    ZERO_ASSIGN(units,asm_units(operand,in.lanes,destination));
    std::erase_if(units.touched,[](uint32_t u) { return !asm_register_unit(u); });
    unite(destination ? access.written : access.read,units.touched);
    destination=false;
  }
  return access;
}
}
