#include "check_kernel.hpp"
#include "asm_message.hpp"
#include "check_pairs.hpp"
#include <algorithm>
#include <charconv>
#include <format>

namespace zero {
namespace {
// Thread slots of an Xe core of the Arc 140T.
constexpr uint32_t kSlots=128, kSlotsLarge=64;
// The local memory of one group.
constexpr uint32_t kLocalBytes=65536;

std::optional<uint32_t> hex(std::string_view text) {
  if (!text.starts_with("0x")) return {};
  text.remove_prefix(2);
  uint32_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value,16);
  return error==std::errc{} && end==text.data()+text.size() ? std::optional{value} : std::nullopt;
}

// The highest register the instruction touches; nothing where it cannot be told.
Result<std::optional<uint32_t>> highest(const AsmInstruction& in) {
  uint32_t high=0;
  if (in.base=="send" || in.base=="sendc") {
    if (in.operands.size()!=5) return std::optional<uint32_t>{};
    const auto descriptor=hex(in.operands[4].text);
    if (!descriptor) return std::optional<uint32_t>{};
    uint32_t data=0;
    const auto length=in.operands[2].type;
    std::from_chars(length.data(),length.data()+length.size(),data);
    const uint32_t counts[]{(*descriptor>>20)&0x1F,(*descriptor>>25)&0xF,data};
    for (size_t i=0;i<3;++i)
      if (in.operands[i].file==AsmFile::grf && counts[i]) high=std::max(high,in.operands[i].reg+counts[i]-1);
    return std::optional{high};
  }
  for (size_t i=0;i<in.operands.size();++i) {
    const auto& operand=in.operands[i];
    if (operand.indirect) return std::optional<uint32_t>{};
    if (operand.file!=AsmFile::grf) continue;
    // A dpas takes up to eight registers an operand.
    if (in.base=="dpas" || in.base=="dpasw") { high=std::max(high,operand.reg+7); continue; }
    ZERO_ASSIGN(bytes,asm_operand_bytes(operand,in.lanes ? in.lanes : 1,i==0));
    if (!bytes.empty()) high=std::max(high,bytes.back()/kRegisterBytes);
  }
  return std::optional{high};
}
}

Result<std::vector<Finding>> check_registers(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  if (info.grf!=256 || program.code.empty()) return findings;
  uint32_t high=0;
  for (const auto& in:program.code) {
    ZERO_ASSIGN(used,highest(in));
    if (!used) return findings;
    high=std::max(high,*used);
  }
  if (high<128)
    findings.push_back({program.code.front().line,"registers",AsmLevel::speed,
        std::format("256 registers a thread (.ze_info) and none above r{} used: half the threads for nothing",high),0,{}});
  return findings;
}

Result<std::vector<Finding>> check_spills(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  if (program.code.empty()) return findings;
  const size_t line=program.code.front().line;
  if (info.spill)
    findings.push_back({line,"spills",AsmLevel::speed,std::format("{} bytes of registers spill to memory",info.spill),0,{}});
  if (info.printf) findings.push_back({line,"spills",AsmLevel::speed,"printf in a kernel writes to memory",0,{}});
  if (info.private_size)
    findings.push_back({line,"spills",AsmLevel::speed,
        std::format("{} bytes of private memory a thread",info.private_size),0,{}});
  return findings;
}

Result<std::vector<Finding>> check_slots(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  if (program.code.empty()) return findings;
  const auto found=[&](AsmLevel level, std::string message) {
    findings.push_back({program.code.front().line,"slots",level,std::move(message),0,{}});
  };
  // What the code uses has to be declared: the driver sets up only what .ze_info asks for.
  const auto uses=[&](bool declared, const auto& use, std::string message) {
    if (declared) return;
    if (const auto at=std::ranges::find_if(program.code,use);at!=program.code.end())
      findings.push_back({at->line,"slots",AsmLevel::error,std::move(message),0,{}});
  };
  uses(info.slm || info.slm_argument,[](const AsmInstruction& in) {
    const auto message=asm_message(in);
    return message && message->memory==AsmMemory::slm && (message->load() || message->store() || message->atomic());
  },"SLM is used and .ze_info declares no slm_size: the group gets none");
  uses(info.barriers,[](const AsmInstruction& in) { return in.opcode=="sync.bar"; },
      "a barrier wait and .ze_info declares no barrier_count: the group gets no barrier");
  if (info.slm>kLocalBytes)
    found(AsmLevel::error,std::format("{} bytes of SLM: a group gets {} at most",info.slm,kLocalBytes));
  if (!info.group) return findings;
  const uint32_t items=(*info.group)[0]*(*info.group)[1]*(*info.group)[2], threads=(items+info.simd-1)/info.simd;
  const uint32_t slots=info.grf==256 ? kSlotsLarge : kSlots;
  if (items%info.simd)
    found(AsmLevel::speed,std::format("{} items a group on SIMD{} leave {} lanes of the last thread idle",items,info.simd,
        info.simd-items%info.simd));
  // The other group of the pair matters only where something can differ: a jump the pairs rule names, or dpasw, which
  // would read the other group's rows.
  if (threads==1 && !info.eufusion_off) {
    ZERO_ASSIGN(pairs,check_pairs(program,info));
    if (!pairs.empty() || std::ranges::any_of(program.code,[](const AsmInstruction& in) { return in.base=="dpasw"; }))
      found(AsmLevel::report,"a group of one thread runs beside another group's in a pair");
  }
  // A group with a barrier or SLM sits on one Xe core, all of it at once.
  if (!threads || (!info.barriers && !info.slm)) return findings;
  if (threads>slots)
    found(AsmLevel::error,std::format("{} threads a group with a barrier or SLM do not fit the {} slots of an Xe core",threads,slots));
  else if (slots%threads)
    found(AsmLevel::speed,std::format("{} threads a group leave {} of the {} thread slots of an Xe core idle",threads,
        slots%threads,slots));
  else if (threads>1 && threads<=slots/16)
    found(AsmLevel::report,std::format("{} threads a group with a barrier or SLM: a larger group usually wins",threads));
  return findings;
}
}
