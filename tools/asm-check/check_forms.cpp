#include "check_forms.hpp"
#include "check_forms_units.hpp"
#include <algorithm>
#include <array>

namespace zero {
namespace {
bool quad(std::string_view type) { return type=="q" || type=="uq"; }
bool dword(std::string_view type) { return type=="d" || type=="ud"; }
bool word(std::string_view type) { return type=="w" || type=="uw"; }
bool byte(std::string_view type) { return type=="b" || type=="ub"; }
bool integer32(std::string_view type) { return dword(type) || quad(type); }
// The elements between two lanes of a source or destination; 0 for a scalar.
uint32_t stride(const AsmOperand& operand, uint32_t lanes) {
  const auto elements=asm_region_elements(operand.region,lanes,false);
  return lanes>1 && elements ? (*elements)[1] : 0;
}
bool packed(const AsmOperand& operand, uint32_t lanes) { return stride(operand,lanes)==1; }
// `r[a0.n]<w,h>`: every lane takes its own pointer.
bool per_lane_pointer(const AsmOperand& operand) {
  return operand.indirect && operand.region.find(',')!=std::string_view::npos && operand.region.find(';')==std::string_view::npos;
}

// An :f source with a stride or an offset that differs from the :f destination's assembles and gives wrong values: a
// `mov` from <2;1,0> and a `mad` from <8;2> did (dense_bf16_decode, 2026-12-31). Mesa's gen_validate and IGC's
// fixRegRegionFloatPipe state the rule: each lane at the same place in its register, or one scalar for all.
bool moved_float(const AsmInstruction& in) {
  const auto& to=in.operands[0];
  if (in.lanes<2 || to.type!="f" || to.indirect || (to.file!=AsmFile::grf && to.file!=AsmFile::acc)) return false;
  const auto places=asm_region_elements(to.region,in.lanes,true);
  if (!places) return false;
  constexpr uint32_t kFloats=kRegisterBytes/4;
  for (size_t i=1;i<in.operands.size();++i) {
    const auto& from=in.operands[i];
    if (from.file!=AsmFile::grf || from.indirect || from.type!="f") continue;
    const auto elements=asm_region_elements(from.region,in.lanes,false);
    if (!elements || std::ranges::count(*elements,elements->front())==static_cast<std::ptrdiff_t>(in.lanes)) continue;
    for (uint32_t lane=0;lane<in.lanes;++lane)
      if ((from.sub+(*elements)[lane])%kFloats!=(to.sub+(*places)[lane])%kFloats) return true;
  }
  return false;
}

// Regions that assemble and that the GPU reads another way (studio/_opcodes/README.md).
std::string_view region(const AsmInstruction& in) {
  const auto& ops=in.operands;
  if (ops.size()<2) return {};
  const auto sources=std::ranges::subrange(ops.begin()+1,ops.end());
  if (in.base=="add" && ops.size()==3 && byte(ops[2].type) && stride(ops[2],in.lanes))
    return "an add reads a byte second source as words";
  // To a float, an integer source is read at the destination's stride, so only a lane a dword is right.
  if (ops[0].type=="f" || ops[0].type=="hf")
    for (const auto& source:sources)
      if (source.file==AsmFile::grf && !source.indirect && (word(source.type) || byte(source.type)) && stride(source,in.lanes)) {
        const uint32_t size=asm_type_bytes(source.type);
        if (stride(source,in.lanes)*size!=4 || (ops[0].type=="hf" && source.sub*size%4))
          return "an integer source of a float is read a lane a dword: take it from a dword";
      }
  if ((ops[0].type=="f" || ops[0].type=="hf") && std::ranges::any_of(sources,per_lane_pointer))
    return "a float read through a pointer for each lane gives wrong values: use :ud";
  if (moved_float(in))
    return "a float source must lie lane for lane where the destination does, or be a scalar: move it there with a :ud mov";
  if (ops[0].type=="hf" && ops[0].file==AsmFile::grf && !ops[0].sub)
    for (const auto& source:sources)
      if (source.file==AsmFile::grf && !source.indirect && source.type==ops[0].type && stride(source,in.lanes) &&
          (source.sub==2 || source.sub==4))
        return "a float instruction writing .0 reads a source at .2 or .4 from .0: move it down with an integer mov";
  return {};
}

// What a `mov` does not do with 16-bit floats: only `:f` converts, and a shuffle of words does not happen.
std::string_view conversion(const AsmInstruction& in) {
  const auto &to=in.operands[0], &from=in.operands[1];
  if (from.type=="bf" && (to.type=="hf" || dword(to.type))) return "a mov from :bf to :hf or :d copies raw bits: convert through :f";
  if (to.type=="bf" && (from.type=="hf" || dword(from.type))) return "a mov from :hf or :d to :bf gives garbage: convert through :f";
  if ((from.type=="hf" || from.type=="bf") && from.region=="1;8,2")
    return "a word shuffle of 16-bit floats leaves the register unchanged: move them as :uw";
  return {};
}

// Why the form of one instruction is wrong, or nothing.
std::string_view wrong(const AsmInstruction& in) {
  const auto& ops=in.operands;
  const auto base=in.base;
  if (base=="send" || base=="sendc") return wrong_send(in);
  if (base=="dpas" || base=="dpasw") return wrong_dpas(in);
  if (in.opcode=="sync.host") return "sync.host hangs";
  if (base=="brd" || base=="brc" || base=="halt") return "leaves lanes off that no join brings back: use goto and join";
  if (base=="sync" || base=="jmpi" || base=="goto" || base=="join") return {};
  if (std::ranges::any_of(ops,[](const AsmOperand& o) { return quad(o.type); }))
    return "a 64-bit register instruction resets the GPU";
  if (base=="mul" && ops.size()==3 && integer32(ops[1].type) && integer32(ops[2].type))
    return "a mul of two 32-bit sources resets the GPU";
  if (base=="mac" && ops.size()==3 && dword(ops[2].type)) return "a mac takes 17 bits of a dword second source";
  if (base=="dp4a" && std::ranges::any_of(ops,[](const AsmOperand& o) { return byte(o.type); }))
    return "dp4a takes :d or :ud operands; with bytes it computes something else";
  if (base=="mad" && ops.size()==4) {
    if (ops[3].type=="bf") return "a :bf third source of mad is not read";
    if (word(ops[3].type) && !word(ops[1].type) && packed(ops[3],in.lanes))
      return "a packed word as the third source of an integer mad is not read";
    const bool single=std::ranges::any_of(ops,[](const AsmOperand& o) { return o.type=="f"; });
    for (size_t i=1;i<4;++i)
      if (single && ops[i].type=="hf" && packed(ops[i],in.lanes)) return "a packed :hf source beside :f is not read";
    if (ops[0].type=="hf" && std::ranges::any_of(ops,[](const AsmOperand& o) { return o.type=="f"; }))
      return "a mad with an :hf result from :f sources is wrong";
    const auto source=[&](std::string_view type) { return ops[1].type==type || ops[2].type==type || ops[3].type==type; };
    if (source("hf") && source("bf")) return "a mad with an :hf and a :bf source is wrong";
  }
  // Seen with a :d second source and :uw ones: wrong values, no error (dflash2_conv_ze, 2026-12-30).
  if (base=="add3" && ops.size()==4 && word(ops[3].type) && !word(ops[1].type) && packed(ops[3],in.lanes))
    return "a packed word as the third source of add3 is not read";
  if (base=="mov" && ops.size()==2) {
    if (const auto reason=conversion(in);!reason.empty()) return reason;
    if (ops[1].type=="bf" && ops[1].region=="2;1,0") return "a mov from :bf<2;1,0> copies the whole dword";
    if (in.lanes>=16 && ops[1].type=="f" && (ops[0].type=="bf" || ops[0].type=="hf") && (ops[0].region.empty() || ops[0].region=="1"))
      return "a 16-lane mov from :f to a packed 16-bit float gives lanes 8-15 twice and loses 0-7";
  }
  return region(in);
}

// The wait forms the assembler refuses, probed one line each with iga64 for the Arc 140T: a distance and a token stand
// together only as `A@n,$t` on a send, `@n,$t` on math and dpas, and `@n,$t.dst` on everything else.
std::string_view wrong_waits(const AsmInstruction& in) {
  if (in.wait.unit=='M') return "M@ is a wait for a pipe this chip does not have: the assembler refuses it";
  if (in.distances>1 || in.token_tags>1) return "one distance and one token an instruction: put the other wait on a sync.nop before";
  if (!in.distances || !in.token_tags) return {};
  const bool sends=in.base=="send" || in.base=="sendc", owns=in.base=="math" || in.base=="dpas" || in.base=="dpasw";
  const bool right=sends ? in.wait.unit=='A' && in.token : !in.wait.unit && (owns ? bool(in.token) : !in.result_waits.empty());
  if (right) return {};
  return "the assembler refuses this distance wait beside a token (a send takes A@n,$t, math and dpas @n,$t, others "
      "@n,$t.dst): put a sync.nop before";
}

// A packed immediate of nibbles beside a dword: lane i takes nibble 2i. Right only when written for that.
bool nibbles_beside_dword(const AsmInstruction& in) {
  return std::ranges::any_of(in.operands,[](const AsmOperand& o) { return o.type=="v" || o.type=="uv"; }) &&
         std::ranges::any_of(in.operands,[](const AsmOperand& o) { return dword(o.type); });
}

// `or f1.0 f1.0 f1.1` after several `cmp` once read the bit from before them, despite `{A@1}` (expert_pool_plan).
bool combines_flags(const AsmInstruction& in) {
  if (in.base!="or" && in.base!="and" && in.base!="xor") return false;
  return in.operands.size()==3 && in.operands[1].file==AsmFile::flag && in.operands[2].file==AsmFile::flag;
}

// The bytes that lanes `from` to `from+count` of a direct register operand touch.
Result<std::vector<uint32_t>> lane_bytes(const AsmOperand& operand, uint32_t lanes, bool destination, uint32_t from, uint32_t count) {
  const uint32_t size=asm_type_bytes(operand.type);
  ZERO_ASSIGN(elements,asm_region_elements(operand.region,lanes,destination));
  std::vector<uint32_t> bytes;
  for (uint32_t lane=from;lane<from+count;++lane)
    for (uint32_t b=0;b<size;++b) bytes.push_back(operand.reg*kRegisterBytes+(operand.sub+elements[lane])*size+b);
  return bytes;
}

// A compressed instruction (a destination of two registers, or 16 lanes of which an operand holds dwords) runs as two
// halves, and the second reads its sources after the first has written. The PRM (vol. 9, register region restrictions)
// forbids a source of the second half in the register the first half writes; IGC copies such a source out of the way.
// Compared by byte, so that words worked on in place pass. Indirect operands name no register and are not looked at.
Result<bool> reads_first_half(const AsmInstruction& in) {
  const auto& ops=in.operands;
  if (in.lanes<2 || ops.size()<2 || in.base.starts_with("send") || in.base.starts_with("dpas")) return false;
  if (ops[0].file!=AsmFile::grf || ops[0].indirect) return false;
  uint32_t widest=0;
  for (const auto& operand:ops)
    if (operand.file==AsmFile::grf) widest=std::max(widest,asm_type_bytes(operand.type));
  ZERO_ASSIGN(result,asm_operand_bytes(ops[0],in.lanes,true));
  const bool two_registers=result.front()/kRegisterBytes!=result.back()/kRegisterBytes;
  if (!two_registers && in.lanes*widest<=kRegisterBytes) return false;
  const uint32_t half=in.lanes/2;
  ZERO_ASSIGN(written,lane_bytes(ops[0],in.lanes,true,0,half));
  for (size_t i=1;i<ops.size();++i) {
    if (ops[i].file!=AsmFile::grf || ops[i].indirect) continue;
    ZERO_ASSIGN(read,lane_bytes(ops[i],in.lanes,false,half,half));
    if (std::ranges::any_of(read,[&](uint32_t byte) { return std::ranges::contains(written,byte); })) return true;
  }
  return false;
}

bool lane_mask(std::string_view base) {
  constexpr std::array<std::string_view,13> kJumps{"jmpi","goto","join","if","else","endif","while","break","cont","call","calla",
      "ret","sync"};
  return std::ranges::contains(kJumps,base);
}
}

Result<std::vector<Finding>> check_forms(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  if (info.barriers>1 && !program.code.empty())
    findings.push_back({program.code[0].line,"forms",AsmLevel::error,"the driver aborts with more than one barrier a group",0,{}});
  for (size_t at=0;at<program.code.size();++at) {
    const auto& in=program.code[at];
    const auto say=[&](AsmLevel level, std::string_view message) {
      findings.push_back({in.line,"forms",level,std::string(message),0,{}});
    };
    auto reason=refused(in);
    if (reason.empty()) reason=wrong_waits(in);
    if (reason.empty()) reason=wrong_offset(in);
    if (reason.empty()) reason=wrong(in);
    if (reason.empty()) reason=wrong_macro(program,at);
    if (reason.empty()) reason=wrong_in_kernel(in,info);
    if (reason.empty() && combines_flags(in))
      reason="two flags read as registers can be stale: take a minimum with sel, or let the cmp write its mask to a register";
    if (reason.empty() && info.simd==8 && in.lanes>=16 && !in.predicate.starts_with('W') && !lane_mask(in.base))
      reason="16 lanes without (W) in a SIMD8 kernel: lanes 8-15 stay off and keep their old values";
    ZERO_ASSIGN(overlapped,reads_first_half(in));
    ZERO_ASSIGN(answered,answers_over_payload(in));
    if (!reason.empty()) say(AsmLevel::error,reason);
    // No probe has seen it go wrong, so a warning, as the next one.
    else if (answered)
      say(AsmLevel::warning,"the response overwrites the message's own payload: Intel's compiler never sends that on this chip");
    // The PRM forbids it, but no probe has seen it go wrong, so a warning.
    else if (overlapped)
      say(AsmLevel::warning,"the second half reads what the first half wrote: the PRM forbids this in a compressed instruction");
    // Right only when written for it (asr_decoder_head), so a warning.
    else if (nibbles_beside_dword(in))
      say(AsmLevel::warning,"beside a dword lane i takes nibble 2i of a :v or :uv immediate");
  }
  return findings;
}
}
