#include "asm_uniform.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include <algorithm>
#include <bitset>

namespace zero {
namespace {
constexpr uint32_t kFlags=4;    // f0.0 to f1.1
constexpr uint32_t kWidths=3;   // 8, 16 and 32 lanes
// A bit set: the flag may differ between that many lanes.
using Differs=std::bitset<kFlags*kWidths>;

uint32_t width(uint32_t lanes) { return lanes<=8 ? 0 : lanes<=16 ? 1 : 2; }

// "f1.0" is the third flag; anything else is none of them.
uint32_t flag_at(std::string_view flag) {
  if (flag.size()!=4 || flag[1]<'0' || flag[1]>'1' || flag[3]<'0' || flag[3]>'1') return kFlags;
  return uint32_t(flag[1]-'0')*2+uint32_t(flag[3]-'0');
}

bool scalar(const AsmOperand& o) {
  if (o.file==AsmFile::immediate) return o.type!="v" && o.type!="uv" && o.type!="vf";
  return (o.file==AsmFile::grf || o.file==AsmFile::acc) && !o.indirect &&
      (o.region=="0;1,0" || o.region=="0;0" || o.region=="0");
}

// The widths below `agree` hold one value, those from it on may not.
void set(Differs& differs, uint32_t flag, uint32_t agree) {
  for (uint32_t w=0;w<kWidths && flag<kFlags;++w) differs[flag*kWidths+w]=w>=agree;
}

void apply(const AsmInstruction& in, Differs& differs) {
  if (!in.operands.empty() && in.operands[0].file==AsmFile::flag) {
    const auto& to=in.operands[0];
    const uint32_t first=(to.reg*2+to.sub)%kFlags;
    set(differs,first,0);
    if (asm_type_bytes(to.type)==4) set(differs,first+1,0);
  }
  // The condition of `sel` and `csel` chooses and writes no flag.
  if (in.flag.empty() || in.base=="sel" || in.base=="csel") return;
  const uint32_t to=flag_at(in.flag);
  // Without (W) the lanes that are off keep their bits, and they may be back at the jump.
  bool one=(in.predicate=="W" || in.predicate.starts_with("W&")) && in.operands.size()>1 &&
      in.text.contains("|M0)") && std::all_of(in.operands.begin()+1,in.operands.end(),scalar);
  uint32_t agree=!one || in.lanes<8 ? 0 : width(in.lanes)+1;
  // Under a guard, a flag keeps the old bits where the guard is off: the guard and they have to hold one value too.
  if (in.predicate!="W" && to<kFlags) {
    const uint32_t guard=flag_at(in.predicate_flag);
    if (guard>=kFlags || differs[guard*kWidths+width(in.lanes)]) agree=0;
    for (uint32_t w=0;w<agree;++w)
      if (differs[to*kWidths+w]) agree=w;
  }
  set(differs,to,agree);
}
}

std::vector<bool> asm_uniform_guards(const AsmProgram& program) {
  std::vector<bool> uniform(program.code.size());
  if (program.code.empty()) return uniform;
  std::unordered_map<uint64_t,Differs> states;
  asm_flow(states,0,Differs().set(),[&](uint64_t at, const Differs& incoming, const auto& emit) {
    Differs state=incoming;
    apply(program.code[at],state);
    for (const size_t next:asm_successors(program,at)) emit(next,state);
  });
  for (size_t i=0;i<program.code.size();++i) {
    const uint32_t flag=flag_at(program.code[i].predicate_flag);
    if (flag<kFlags && states.contains(i)) uniform[i]=!states.at(i)[flag*kWidths+width(program.code[i].lanes)];
  }
  return uniform;
}
}
