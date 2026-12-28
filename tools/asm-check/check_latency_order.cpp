#include "check_latency_order.hpp"
#include "asm_cfg.hpp"
#include "asm_message.hpp"
#include "asm_units.hpp"
#include "check_latency_load.hpp"
#include <array>
#include <format>
#include <set>
#include <unordered_set>

namespace zero {
namespace {
// Straight-line code from here on: whether nothing may jump in or out, or order memory.
bool straight(const AsmInstruction& in) {
  constexpr std::array<std::string_view,9> kEnds{"jmpi","goto","join","if","else","endif","while","dpas","dpasw"};
  return !in.labelled && in.opcode!="sync.bar" && !std::ranges::contains(kEnds,in.base);
}
bool early(const AsmProgram& program, size_t from) {
  size_t done=0;
  for (size_t i=from+1;i<program.code.size() && straight(program.code[i]) && done<kLoadWork;++i) {
    if (waits_for(program.code[i],*program.code[from].token)) return true;
    done+=works(program.code[i]);
  }
  return false;
}
// What has been computed from a load: whole registers, and the address register.
struct Taint { std::unordered_set<uint32_t> registers; bool address=false; };
// Whether the operand reads any of that; `registers` of a message's payload, nothing for another operand.
Result<bool> reads(const AsmInstruction& in, size_t operand, const Taint& taint, uint32_t registers) {
  const auto& o=in.operands[operand];
  if (o.indirect) return true;
  if (o.file==AsmFile::address) return taint.address;
  if (o.file!=AsmFile::grf) return false;
  if (registers) {
    for (uint32_t r=o.reg;r<o.reg+registers;++r)
      if (taint.registers.contains(r)) return true;
    return false;
  }
  ZERO_ASSIGN(bytes,asm_operand_bytes(o,in.lanes ? in.lanes : 1,false));
  return std::ranges::any_of(bytes,[&](uint32_t byte) { return taint.registers.contains(byte/kRegisterBytes); });
}
// The next global load that could have been sent with the one at `from`: asked for only once that one is here,
// waited for at once itself, and with an address that does not come from it.
Result<std::optional<size_t>> late(const AsmProgram& program, size_t from) {
  const auto& first=program.code[from];
  Taint taint;
  const auto answer=asm_message(first);
  for (uint32_t r=0;answer && r<answer->response;++r) taint.registers.insert(first.operands[0].reg+r);
  size_t done=0;
  bool here=false;
  for (size_t i=from+1;i<program.code.size() && straight(program.code[i]) && (here || done<kLoadWork);++i) {
    const auto& in=program.code[i];
    if (waits_for(in,*first.token)) here=true;
    else done+=works(in);
    if (in.base=="sync" || in.operands.empty()) continue;
    if (in.base.starts_with("send")) {
      const auto message=asm_message(in);
      if (!message || !message->load()) break;
      ZERO_ASSIGN(address,reads(in,1,taint,message->payload));
      ZERO_ASSIGN(surface,reads(in,3,taint,0));
      if (address || surface) {
        for (uint32_t r=0;r<message->response;++r) taint.registers.insert(in.operands[0].reg+r);
        continue;
      }
      if (!here || !global_load(in)) continue;
      if (early(program,i)) return std::optional{i};
      break;
    }
    bool from_it=false;
    for (size_t source=1;source<in.operands.size();++source) {
      ZERO_ASSIGN(one,reads(in,source,taint,0));
      from_it=from_it || one;
    }
    if (!from_it) continue;
    const auto& to=in.operands[0];
    if (!in.flag.empty() || to.indirect) break;           // a flag may steer any address
    taint.address|=to.file==AsmFile::address;
    if (to.file!=AsmFile::grf) continue;
    ZERO_ASSIGN(bytes,asm_operand_bytes(to,in.lanes ? in.lanes : 1,true));
    for (const uint32_t byte:bytes) taint.registers.insert(byte/kRegisterBytes);
  }
  return std::optional<size_t>{};
}
}

Result<std::vector<Finding>> check_load_order(const AsmProgram& program) {
  const auto looped=asm_in_loops(program);
  std::vector<Finding> findings;
  std::set<size_t> told;
  for (size_t i=0;i<program.code.size();++i) {
    if (looped[i] || !global_load(program.code[i])) continue;
    ZERO_ASSIGN(next,late(program,i));
    if (next && !looped[*next] && told.insert(*next).second)
      findings.push_back({program.code[*next].line,"latency",AsmLevel::report,std::format(
          "asked for only after the load of line {} is waited for, and its address does not come from it: send both first",
          program.code[i].line),program.code[i].line,{}});
  }
  return findings;
}
}
