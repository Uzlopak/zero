#include "check_thread.hpp"
#include <algorithm>

namespace zero {
namespace {
bool scalar(const AsmOperand& o) { return o.file==AsmFile::grf && !o.indirect && !o.modifier; }
bool immediate(const AsmOperand& o, std::string_view text) {
  return o.file==AsmFile::immediate && o.text.substr(0,o.text.find(':'))==text;
}
// Lane 0's local id along x counts whole threads only in a group along x.
bool along_x(const AsmInfo& info) {
  return info.local_ids && (!info.group || ((*info.group)[1]==1 && (*info.group)[2]==1));
}
}

std::optional<size_t> asm_guard(const AsmProgram& program, size_t at) {
  const auto& flag=program.code[at].predicate_flag;
  if (flag.empty()) return {};
  const bool jumps=program.code[at].base=="jmpi" || program.code[at].base=="goto";
  for (size_t k=at;k-->0;) {
    const auto& in=program.code[k];
    // A jump's flag is set just before it; a predicate may be set ahead of the loop it guards.
    if (in.base=="jmpi" || in.base=="goto" || (jumps && program.code[k+1].labelled)) break;
    if (in.flag!=flag) continue;
    if (in.base!="cmp" || in.lanes!=1 || in.operands.size()!=3 || in.operands[2].file!=AsmFile::immediate) break;
    return k;
  }
  return {};
}

Result<uint32_t> asm_thread_step(const AsmProgram& program, const AsmInfo& info, size_t at, const AsmOperand& value) {
  if (!scalar(value)) return 0u;
  ZERO_ASSIGN(read,asm_operand_bytes(value,1,false));
  if (read.empty()) return 0u;
  for (size_t k=at;k-->0;) {
    const auto& in=program.code[k];
    if (in.operands.empty() || in.operands[0].file!=AsmFile::grf) continue;
    ZERO_ASSIGN(written,asm_operand_bytes(in.operands[0],std::max(in.lanes,1u),true));
    if (!std::ranges::binary_search(written,read.front())) continue;
    if (in.lanes!=1 || in.operands.size()<2) return 0u;
    const auto& source=in.operands[1];
    if (in.base=="mov") return asm_thread_step(program,info,k,source);
    if (in.operands.size()!=3 || !scalar(source)) return 0u;
    if (in.base=="and") return source.reg==0 && source.sub==2 && immediate(in.operands[2],"0xFF") ? 1u : 0u;
    return in.base=="shr" && along_x(info) && source.reg==1 && !source.sub && immediate(in.operands[2],"3") ? info.simd/8 : 0u;
  }
  return along_x(info) && value.reg==1 && !value.sub && value.type=="uw" ? info.simd : 0u;
}

bool asm_loads_ids(const AsmProgram& program) {
  return std::ranges::any_of(program.code,[](const AsmInstruction& in) {
    return std::ranges::any_of(in.operands,[](const AsmOperand& o) {
      return o.file==AsmFile::grf && o.reg==127 && !o.sub && o.region=="0;0" && o.type=="uw";
    });
  });
}

uint32_t asm_group_threads(const AsmInfo& info) {
  return info.group ? ((*info.group)[0]*(*info.group)[1]*(*info.group)[2]+info.simd-1)/info.simd : 0;
}
}
