#include "check_bytes.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "check_tokens_access.hpp"
#include <format>
#include <map>

namespace zero {
namespace {
// A dword whose upper bytes are undefined, and the load that left it so: dword<<32 | instruction.
uint64_t entry(uint32_t dword, size_t load) { return uint64_t(dword)<<32 | load; }
uint32_t dword_of(uint64_t e) { return uint32_t(e>>32); }
size_t load_at(uint64_t e) { return size_t(e&0xFFFFFFFF); }

// The dwords a message fills: its response length from the descriptor, and whether it loads `d8u32`.
struct Load { std::vector<uint32_t> dwords; bool bytes=false; };
Load load_of(const AsmInstruction& in) {
  const auto descriptor=asm_descriptor(in);
  if (!in.base.starts_with("send") || !descriptor || in.operands.empty() || in.operands[0].file!=AsmFile::grf) return {};
  const bool memory=in.opcode=="send.ugm" || in.opcode=="send.slm" || in.opcode=="send.ugml";
  return {asm_whole(in.operands[0].reg,(*descriptor>>20)&31),memory && (*descriptor&0x3F)<4 && ((*descriptor>>9)&7)==4};
}

// What an instruction does with registers: the dwords it reads wider than a byte, those it writes in full, and the pairs
// of a copy, which computes nothing and hands the state of its source on.
struct Use {
  std::vector<uint32_t> wide, written;
  std::vector<std::pair<uint32_t,uint32_t>> copies;   // source, destination
};

// An `and` whose immediate keeps bits of the low byte only.
bool masked(const AsmInstruction& in) {
  if (in.base!="and") return false;
  return std::ranges::any_of(in.operands,[](const AsmOperand& o) {
    if (o.file!=AsmFile::immediate || !o.text.starts_with("0x")) return false;
    const auto digits=o.text.substr(2,o.text.find(':')-2);
    const size_t first=digits.find_first_not_of('0');
    return first==digits.npos || digits.size()-first<=2;
  });
}

bool copy(const AsmInstruction& in) {
  return in.base=="mov" && in.operands.size()==2 && in.predicate_flag.empty() &&
      std::ranges::all_of(in.operands,[](const AsmOperand& o) {
        return o.file==AsmFile::grf && !o.indirect && (o.type=="ud" || o.type=="d");
      });
}

Result<Use> use_of(const AsmInstruction& in) {
  Use use;
  if (in.base.starts_with("send") || in.base.starts_with("dpas") || in.base=="sync") return use;
  std::vector<uint32_t> from, to;
  for (size_t i=0;i<in.operands.size();++i) {
    const auto& operand=in.operands[i];
    if (operand.file!=AsmFile::grf || operand.indirect) continue;
    ZERO_ASSIGN(units,asm_units(operand,in.lanes,i==0));
    (i==0 ? to : from)=units.touched;
    if (i==0) use.written=std::move(units.full);
    else if (asm_type_bytes(operand.type)>1 && !masked(in)) use.wide.insert(use.wide.end(),units.touched.begin(),units.touched.end());
  }
  if (copy(in) && from.size()==to.size()) {
    for (size_t i=0;i<from.size();++i) use.copies.push_back({from[i],to[i]});
    use.wide.clear();
  }
  return use;
}
}

Result<std::vector<Finding>> check_bytes(const AsmProgram& program, const AsmInfo&) {
  std::vector<Use> uses;
  for (const auto& in:program.code) {
    auto use=use_of(in);
    if (!use) return failure("line "+std::to_string(in.line)+": "+use.error().message);
    uses.push_back(std::move(*use));
  }
  std::map<std::pair<size_t,size_t>,uint32_t> found;   // (instruction, load) -> the first dword
  std::unordered_map<uint64_t,AsmList> states;
  const auto visit=[&](uint64_t node, const AsmList& incoming, const auto& emit) {
    const size_t at=size_t(node);
    const Load load=load_of(program.code[at]);
    const Use& use=uses[at];
    AsmList out;
    for (const uint64_t e:incoming) {
      const uint32_t dword=dword_of(e);
      if (std::ranges::contains(use.wide,dword)) found.try_emplace({at,load_at(e)},dword);
      if (!std::ranges::contains(use.written,dword) && !std::ranges::contains(load.dwords,dword)) out.push_back(e);
      for (const auto& [from,to]:use.copies)
        if (from==dword) out.push_back(entry(to,load_at(e)));
    }
    if (load.bytes) for (const uint32_t dword:load.dwords) out.push_back(entry(dword,at));
    std::ranges::sort(out);
    const auto twice=std::ranges::unique(out);
    out.erase(twice.begin(),twice.end());
    for (const size_t next:asm_successors(program,at)) emit(next,out);
  };
  if (!program.code.empty()) asm_flow(states,0,AsmList{},visit);
  std::vector<Finding> findings;
  for (const auto& [at_load,dword]:found) {
    const size_t line=program.code[at_load.first].line, load=program.code[at_load.second].line;
    findings.push_back({line,"bytes",AsmLevel::error,
        std::format("reads r{} wider than a byte, loaded as d8u32 (line {}): only the low byte is defined",dword/8,load),load,{}});
  }
  return findings;
}
}
