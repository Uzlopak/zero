#include "check_forms_units.hpp"
#include "check_tokens_access.hpp"
#include <algorithm>
#include <array>
#include <charconv>

namespace zero {
namespace {
// The LSC descriptor of a `send`: the opcode in bits 0-5, the data size of an atomic and the scope of a fence in bits 9-11.
constexpr uint32_t kLoadQuad=0x02, kStoreQuad=0x06, kAtomicAdd=0x0C, kAtomicFadd=0x13, kFence=0x1F, kScopeSysrel=5, kData64=3;
constexpr uint32_t kLoadBlock=0x03, kStoreBlock=0x07;

bool signed_narrow(std::string_view type) { return type=="b" || type=="s4" || type=="s2"; }
}

std::string_view refused(const AsmInstruction& in) {
  constexpr std::array<std::string_view,7> kOpcodes{"math.pow","math.fdiv","math.idiv","math.iqot","math.irem","math.sqtm","sync.fence"};
  return in.base=="srnd" || in.base=="madw" || std::ranges::contains(kOpcodes,in.opcode)
      ? "the assembler refuses this instruction for the Arc 140T" : std::string_view{};
}

std::string_view wrong_offset(const AsmInstruction& in) {
  for (const auto& operand:in.operands) {
    if (!operand.indirect) continue;
    // r[a0.n,offset]
    const size_t comma=operand.text.find(','), close=operand.text.find(']');
    if (comma==operand.text.npos || close==operand.text.npos || comma>close) continue;
    int32_t offset=0;
    const auto digits=operand.text.substr(comma+1,close-comma-1);
    const auto [end,error]=std::from_chars(digits.data(),digits.data()+digits.size(),offset);
    if (error!=std::errc{} || end!=digits.data()+digits.size() || offset<-512 || offset>511)
      return "an indirect offset goes from -512 to 511 bytes";
  }
  return {};
}

std::string_view wrong_send(const AsmInstruction& in) {
  if (in.operands.empty()) return {};
  auto text=in.operands.back().text;
  if (!text.starts_with("0x")) return {};
  text.remove_prefix(2);
  uint32_t descriptor=0;
  std::from_chars(text.data(),text.data()+text.size(),descriptor,16);
  const uint32_t code=descriptor&0x3F, field=(descriptor>>9)&7;
  if (in.opcode=="send.tgm" && (code==kLoadQuad || code==kStoreQuad)) return "a typed LSC load_quad or store_quad hangs";
  if (in.opcode=="send.ugm" && (code==kLoadBlock || code==kStoreBlock))
    return "a 2D block load (load_block2d) hung this GPU; store_block2d was never tried";
  if (in.opcode=="send.ugm" && code==kFence && field==kScopeSysrel) return "a ugm fence of scope sysrel hangs";
  if (in.opcode=="send.slm" && code==kAtomicFadd) return "an SLM atomic fadd computes umax";
  if (in.opcode=="send.slm" && code==kAtomicAdd && field==kData64) return "a 64-bit SLM atomic iadd loses the carry";
  return {};
}

Result<bool> answers_over_payload(const AsmInstruction& in) {
  if (in.base!="send" && in.base!="sendc") return false;
  TokenNotes notes;   // what cannot be decoded is the `tokens` rule's to report
  ZERO_ASSIGN(access,token_access(in,notes));
  return std::ranges::find_first_of(access.written,access.read)!=access.written.end();
}

// `dpas.8xR dst src0 src1 src2`: the restrictions of the PRM, vol. 2a.
std::string_view wrong_dpas(const AsmInstruction& in) {
  const size_t cross=in.opcode.find('x');
  if (cross==in.opcode.npos || in.opcode.substr(0,cross).find(".8")==std::string_view::npos)
    return "a systolic depth below 8 runs as 8: write 8x<rows>";
  if (!in.predicate_flag.empty()) return "a predicated dpas is not allowed";
  if (in.lanes!=8) return "a dpas runs 8 lanes on this GPU";
  if (in.operands.size()!=4) return "dpas takes four operands";
  uint32_t widest=8;
  for (const auto& operand:{in.operands[2],in.operands[3]})
    widest=std::max(widest,operand.type=="u2" || operand.type=="s2" ? 2u : operand.type=="u4" || operand.type=="s4" ? 4u
        : operand.type=="ub" || operand.type=="b" ? 8u : 16u);
  if ((signed_narrow(in.operands[2].type) || signed_narrow(in.operands[3].type)) && in.operands[0].type!="d")
    return "a signed source needs a signed result";
  for (size_t i=0;i<4;++i) {
    const auto& operand=in.operands[i];
    if (operand.indirect || (operand.file!=AsmFile::grf && operand.file!=AsmFile::null))
      return "dpas takes no indirect or accumulator operand";
    // Subregisters count elements: dst and src0 by 8, src1 at .0, src2 by 8 times the operands a step, .0 for bytes.
    const uint32_t step=i<2 ? 8 : i==2 || widest<16 ? 0 : 16;
    if (step ? operand.sub%step : operand.sub) return "dpas does not allow this subregister";
  }
  return {};
}

std::string_view wrong_macro(const AsmProgram& program, size_t at) {
  const auto& in=program.code[at];
  if (!in.has_tag("Atomic")) return {};
  if (in.base!="dpas" && in.base!="dpasw") return "only a dpas takes {Atomic}";
  const bool follows=at+1<program.code.size() && !program.code[at+1].labelled && program.code[at+1].opcode==in.opcode;
  return follows ? std::string_view{} : "{Atomic} needs a dpas of the same kind behind it";
}

std::string_view wrong_in_kernel(const AsmInstruction& in, const AsmInfo& info) {
  if (in.base!="dpasw") return {};
  if (info.eufusion_off) return "dpasw shares rows between the threads of a pair: EU fusion is off";
  if (info.group && (*info.group)[0]*(*info.group)[1]*(*info.group)[2]/info.simd%2)
    return "dpasw needs an even number of threads a group";
  return {};
}
}
