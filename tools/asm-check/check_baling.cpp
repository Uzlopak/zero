#include "check_baling.hpp"
#include "asm_cfg.hpp"
#include "asm_message.hpp"
#include <algorithm>
#include <array>
#include <charconv>
#include <format>
#include <iterator>
#include <unordered_map>

namespace zero {
namespace {
using Bytes=std::vector<uint32_t>;   // of the register file, sorted

bool scalar(std::string_view region) { return region=="0;1,0" || region=="0;0" || region=="0"; }
bool packed(std::string_view region) { return region=="1;1,0" || region=="1;0" || region=="1"; }
bool everywhere(const AsmInstruction& in) { return in.predicate.starts_with("W"); }   // NoMask
bool indirect(const AsmInstruction& in) { return std::ranges::any_of(in.operands,&AsmOperand::indirect); }
bool overlap(const Bytes& a, const Bytes& b) {
  return std::ranges::any_of(a,[&](uint32_t byte) { return std::ranges::binary_search(b,byte); });
}
Bytes registers(uint32_t first, uint32_t count) {
  Bytes bytes;
  for (uint32_t byte=first*kRegisterBytes;byte<(first+count)*kRegisterBytes;++byte) bytes.push_back(byte);
  return bytes;
}

// Whether the operand may carry the modifier there. Logic instructions read a `-` as `not`, and unsigned or compared
// integers would not wrap as the `mov` did.
bool takes(const AsmInstruction& in, std::string_view type) {
  constexpr std::array<std::string_view,7> kBases{"mov","add","add3","mul","mad","sel","cmp"};
  const auto found=std::ranges::find(kBases,in.base);
  if (found==kBases.end()) return false;
  if (type=="f" || type=="hf") return true;
  return (type=="d" || type=="w") && found-kBases.begin()<5 && in.operands[0].modifier!='s';
}

// A `mov` of a scalar, which any reader could take the scalar region of.
bool copies_scalar(const AsmInstruction& in) {
  const auto &to=in.operands[0], &from=in.operands[1];
  return from.file==AsmFile::grf && !from.indirect && !from.modifier && scalar(from.region) && from.type==to.type;
}

// A `mov` of a negated or absolute value that reaches the reader unchanged in any region it could take.
bool candidate(const AsmInstruction& in) {
  if (in.base!="mov" || !in.predicate_flag.empty() || !in.flag.empty() || in.operands.size()!=2) return false;
  const auto &to=in.operands[0], &from=in.operands[1];
  if (to.file!=AsmFile::grf || to.indirect || to.modifier || to.region!="1") return false;
  if (copies_scalar(in)) return true;
  return from.file==AsmFile::grf && !from.indirect && (from.modifier=='-' || from.modifier=='a') && from.type==to.type &&
      (scalar(from.region) || (packed(from.region) && from.sub==to.sub));
}

// The one instruction of the same straight stretch that could read the source of `at` instead of its result.
Result<std::optional<size_t>> reader(const AsmProgram& program, size_t at, const Bytes& result) {
  const auto& mov=program.code[at];
  ZERO_ASSIGN(source,asm_operand_bytes(mov.operands[1],mov.lanes,false));
  constexpr std::array<std::string_view,11> kEnds{"send","sendc","dpas","dpasw","jmpi","goto","join","if","else",
      "endif","while"};
  for (size_t j=at+1;j<program.code.size();++j) {
    const auto& in=program.code[j];
    if (in.labelled || std::ranges::contains(kEnds,in.base) || indirect(in)) break;
    bool reads=false, fits=true, writes=false;
    for (size_t i=0;i<in.operands.size();++i) {
      const auto& o=in.operands[i];
      ZERO_ASSIGN(bytes,asm_operand_bytes(o,std::max(in.lanes,1u),!i));
      if (!i) writes=overlap(bytes,source);
      if (!i || !overlap(bytes,result)) continue;
      reads=true;
      fits=fits && bytes==result && o.type==mov.operands[0].type && (in.lanes==1 || packed(o.region));
    }
    if (reads)
      return fits && in.lanes==mov.lanes && (!everywhere(in) || everywhere(mov)) && takes(in,mov.operands[0].type)
          ? std::optional{j} : std::optional<size_t>{};
    if (writes) break;
    if (!in.operands.empty()) {
      ZERO_ASSIGN(written,asm_operand_bytes(in.operands[0],std::max(in.lanes,1u),true));
      if (overlap(written,result)) break;
    }
  }
  return std::optional<size_t>{};
}

// The registers a message takes and brings, off its descriptor; nothing where that is held in a register.
struct Lengths { uint32_t payload=0, response=0, data=0; };
std::optional<Lengths> lengths(const AsmInstruction& in) {
  if (in.operands.size()!=5 || !in.operands[4].text.starts_with("0x")) return {};
  const auto text=in.operands[4].text.substr(2);
  uint32_t descriptor=0;
  if (std::from_chars(text.data(),text.data()+text.size(),descriptor,16).ec!=std::errc{}) return {};
  Lengths out{(descriptor>>25)&0xF,(descriptor>>20)&0x1F,0};
  const auto length=in.operands[2].type;
  std::from_chars(length.data(),length.data()+length.size(),out.data);
  return out;
}

// Whether the instruction may read one of `live`; what it writes for certain leaves the set.
Result<bool> reads(const AsmInstruction& in, Bytes& live, bool whole) {
  if (indirect(in)) return true;
  Bytes written;
  if (in.base.starts_with("send")) {
    const auto message=lengths(in);
    if (!message) return true;
    for (const auto& [i,count]:{std::pair{1u,message->payload},std::pair{2u,message->data}})
      if (in.operands[i].file==AsmFile::grf && overlap(registers(in.operands[i].reg,count),live)) return true;
    if (in.operands[0].file==AsmFile::grf) written=registers(in.operands[0].reg,message->response);
  } else {
    const bool matrix=in.base=="dpas" || in.base=="dpasw";
    for (size_t i=1;i<in.operands.size();++i) {
      const auto& o=in.operands[i];
      // A dpas takes up to eight registers an operand.
      Bytes bytes;
      if (matrix && o.file==AsmFile::grf) bytes=registers(o.reg,8);
      else if (!matrix) { ZERO_ASSIGN(direct,asm_operand_bytes(o,std::max(in.lanes,1u),false)); bytes=std::move(direct); }
      if (overlap(bytes,live)) return true;
    }
    if (!matrix && !in.operands.empty()) {
      ZERO_ASSIGN(direct,asm_operand_bytes(in.operands[0],std::max(in.lanes,1u),true));
      written=std::move(direct);
    }
  }
  if (in.predicate_flag.empty() && (!whole || everywhere(in) || in.base.starts_with("send")))
    std::erase_if(live,[&](uint32_t byte) { return std::ranges::binary_search(written,byte); });
  return false;
}

// Whether something on a way from the reader reads the result again before it is written anew.
Result<bool> used_again(const AsmProgram& program, size_t from, Bytes result, bool whole) {
  const auto& first=program.code[from];
  if (first.predicate_flag.empty()) {
    ZERO_ASSIGN(written,asm_operand_bytes(first.operands[0],std::max(first.lanes,1u),true));
    std::erase_if(result,[&](uint32_t byte) { return std::ranges::binary_search(written,byte); });
  }
  std::unordered_map<size_t,Bytes> seen;
  std::vector<std::pair<size_t,Bytes>> open;
  const auto go=[&](size_t at, const Bytes& live) {
    if (live.empty()) return;
    for (const size_t next:asm_successors(program,at)) {
      if (next>=program.code.size()) continue;
      auto& known=seen[next];
      if (std::ranges::includes(known,live)) continue;
      Bytes both;
      std::ranges::set_union(known,live,std::back_inserter(both));
      known=std::move(both);
      open.emplace_back(next,live);
    }
  };
  go(from,result);
  while (!open.empty()) {
    auto [at,live]=std::move(open.back());
    open.pop_back();
    ZERO_ASSIGN(read,reads(program.code[at],live,whole));
    if (read) return true;
    go(at,live);
  }
  return false;
}
}

Result<std::vector<Finding>> check_baling(const AsmProgram& program, const AsmInfo&) {
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& mov=program.code[i];
    if (!candidate(mov)) continue;
    ZERO_ASSIGN(result,asm_operand_bytes(mov.operands[0],mov.lanes,true));
    ZERO_ASSIGN(next,reader(program,i,result));
    if (!next) continue;
    ZERO_ASSIGN(again,used_again(program,*next,result,everywhere(mov)));
    if (!again)
      findings.push_back({mov.line,"baling",AsmLevel::report,std::vformat(
          mov.operands[1].modifier ? "only line {} reads what this negation or absolute value writes: it can take the source "
          "so itself" : "only line {} reads this copy of a scalar: it can read the scalar itself",
          std::make_format_args(program.code[*next].line)),program.code[*next].line,{}});
  }
  return findings;
}
}
