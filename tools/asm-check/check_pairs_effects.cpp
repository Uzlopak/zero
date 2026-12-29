#include "check_pairs_effects.hpp"
#include "check_tokens_access.hpp"
#include <algorithm>
#include <array>

namespace zero {
namespace {
void append(std::vector<uint32_t>& to, const std::vector<uint32_t>& from) { to.insert(to.end(),from.begin(),from.end()); }
uint32_t dword(const AsmOperand& o) { return o.reg*8+o.sub; }
bool full_dword(std::string_view type) { return type=="ud" || type=="d" || type=="f"; }

// Lane i of the result depends on lane i of each source only: all operands dwords, packed or scalar.
bool lanewise(const AsmInstruction& in) {
  const auto& destination=in.operands[0];
  if (destination.file!=AsmFile::null && (destination.file!=AsmFile::grf || destination.indirect)) return false;
  if (destination.region!="1" || !full_dword(destination.type)) return false;
  constexpr std::array<std::string_view,5> kRegions{"1;1,0","1;0","0;1,0","0;0","0"};
  return std::ranges::all_of(in.operands.begin()+1,in.operands.end(),[&](const AsmOperand& o) {
    if (o.file==AsmFile::immediate) return true;
    return o.file==AsmFile::grf && !o.indirect && full_dword(o.type) && std::ranges::contains(kRegions,o.region);
  });
}

std::vector<Effect> send_effects(const AsmInstruction& in) {
  const auto& ops=in.operands;
  if (ops.size()<5 || ops[0].file!=AsmFile::grf) return {};
  Effect effect;
  for (size_t i=1;i+1<ops.size();++i) {
    if (ops[i].file==AsmFile::address)
      for (uint32_t word=ops[i].sub*2;word<ops[i].sub*2+2 && word<16;++word) effect.reads.push_back(kUnitAddress+word);
    if (ops[i].file!=AsmFile::grf) continue;
    uint32_t length=1;
    std::from_chars(ops[i].type.data(),ops[i].type.data()+ops[i].type.size(),length);
    append(effect.reads,asm_whole(ops[i].reg,length));
  }
  const auto descriptor=asm_descriptor(in);
  const bool atomic=descriptor && (in.opcode.starts_with("send.ugm") || in.opcode.starts_with("send.slm")) &&
      (*descriptor&0x3F)>=8 && (*descriptor&0x3F)<=0x1A;
  effect.touched=effect.full=asm_whole(ops[0].reg,descriptor ? (*descriptor>>20)&0x1F : 4);
  effect.by_itself=atomic || !descriptor;
  return {effect};
}

// The operand's reach past its address, if one word of a0 gives the address of every lane (not `<w,h>` regions).
std::optional<Through> through(const AsmOperand& o, uint32_t lanes, bool destination) {
  if (o.region.find(',')!=o.region.npos && o.region.find(';')==o.region.npos) return {};
  const auto elements=asm_region_elements(o.region.empty() ? std::string_view("1") : o.region,lanes,destination);
  if (!elements || elements->empty()) return {};
  const uint32_t size=asm_type_bytes(o.type), most=std::ranges::max(*elements);
  return Through{o.sub,o.offset,o.offset+int32_t((most+1)*size)};
}

Result<std::vector<Effect>> dpas_effects(const AsmInstruction& in) {
  const size_t cross=in.opcode.find('x');
  if (cross==in.opcode.npos || in.operands.size()!=4 || in.operands[0].file!=AsmFile::grf) return failure("dpas not understood");
  ZERO_ASSIGN(rows,parse_number<uint32_t>(in.opcode.substr(cross+1),"dpas rows"));
  Effect effect;
  const std::array<uint32_t,3> count{rows,8,rows};
  for (size_t i=0;i<3;++i)
    if (in.operands[i+1].file==AsmFile::grf) append(effect.reads,asm_whole(in.operands[i+1].reg,count[i]));
  effect.touched=effect.full=asm_whole(in.operands[0].reg,rows);
  return std::vector<Effect>{effect};
}
}

bool differs_through(const Effect& effect, const ThreadUnits& state) {
  if (!effect.from.empty() && state.stored) return true;
  return std::ranges::any_of(effect.from,[&](const Through& at) {
    // From the least address the word can hold to the most.
    const int32_t least=int32_t(state.floor[at.word]), most=int32_t(state.ones[kUnitAddress+at.word]&0xFFFF);
    const uint32_t first=uint32_t(std::max(least+at.first,0))/4;
    const uint32_t end=std::min(uint32_t(std::max(most+at.end,0)+3)/4,kUnitFlag);
    for (uint32_t unit=first;unit<end;++unit) if (state[unit]) return true;
    return false;
  });
}

Result<std::vector<Effect>> thread_effects(const AsmInstruction& in) {
  constexpr std::array<std::string_view,19> kSkipped{"jmpi","goto","join","if","else","endif","while","break","cont","call","calla",
      "ret","brd","brc","halt","switchj","nop","sync","illegal"};
  if (std::ranges::contains(kSkipped,in.base) || in.operands.empty()) return std::vector<Effect>{};
  if (in.base=="send" || in.base=="sendc") return send_effects(in);
  if (in.base=="dpas" || in.base=="dpasw") return dpas_effects(in);
  const uint32_t lanes=std::max(in.lanes,1u);
  const uint32_t flag=in.flag.size()>=4 ? asm_flag_unit(uint32_t(in.flag[1]-'0'),uint32_t(in.flag[3]-'0')) : 0;
  const auto& destination=in.operands[0];
  std::vector<Effect> effects;
  const bool carries=in.base=="mach" || in.base=="mac" || in.base=="addc" || in.base=="subb";
  if (lanes>1 && !carries && lanewise(in)) {
    for (uint32_t lane=0;lane<lanes;++lane) {
      std::vector<uint32_t> reads;
      for (size_t i=1;i<in.operands.size();++i)
        if (const auto& o=in.operands[i];o.file==AsmFile::grf)
          reads.push_back(dword(o)+(o.region=="1;1,0" || o.region=="1;0" ? lane : 0));
      if (flag) effects.push_back({{flag},lane ? std::vector<uint32_t>{} : std::vector<uint32_t>{flag},reads,false});
      if (destination.file==AsmFile::grf) effects.push_back({{dword(destination)+lane},{dword(destination)+lane},reads,false});
    }
    return effects;
  }
  Effect base;
  for (size_t i=1;i<in.operands.size();++i) {
    const auto& o=in.operands[i];
    if (o.indirect) {
      const auto at=through(o,lanes,false);
      if (at && o.sub<16) { base.from.push_back(*at); base.reads.push_back(kUnitAddress+o.sub); }
      else base.by_itself=true;
      continue;
    }
    if (o.text.starts_with("sr0") || o.text.starts_with("tm0") || o.text.starts_with("msg")) {
      base.by_itself=true;
      continue;
    }
    ZERO_ASSIGN(units,asm_units(o,lanes,false));
    append(base.reads,units.touched);
  }
  if (in.base=="mach" || in.base=="mac") base.reads.push_back(kUnitAcc);
  const auto write=[&](const AsmUnits& units) {
    effects.push_back({units.touched,units.full,base.reads,base.by_itself,base.from});
  };
  if (destination.file!=AsmFile::null && !destination.indirect) { ZERO_ASSIGN(units,asm_units(destination,lanes,true)); write(units); }
  if (destination.indirect) {
    Effect stored{{},{},base.reads,base.by_itself,base.from,true};
    if (destination.sub<16) stored.reads.push_back(kUnitAddress+destination.sub);
    else stored.by_itself=true;
    effects.push_back(std::move(stored));
  }
  if (flag) write({{flag},{flag}});
  if (carries || in.base=="mul") write({{kUnitAcc},{kUnitAcc}});
  return effects;
}

void thread_step(const AsmInstruction& in, const std::vector<Effect>& effects, ThreadUnits& state) {
  if (thread_values(in,state)) return;
  const bool guarded=!in.predicate_flag.empty() &&
      state[asm_flag_unit(uint32_t(in.predicate_flag[1]-'0'),uint32_t(in.predicate_flag[3]-'0'))];
  const auto differs=[&](uint32_t u) { return state[u]; };
  std::vector<bool> dependent(effects.size());
  for (size_t i=0;i<effects.size();++i)
    dependent[i]=effects[i].by_itself || guarded || std::ranges::any_of(effects[i].reads,differs) ||
        differs_through(effects[i],state);
  for (size_t i=0;i<effects.size();++i) {
    if (effects[i].stores && dependent[i]) state.stored=true;
    if (dependent[i]) for (const uint32_t u:effects[i].touched) state.taint(u);
    else {
      // What is written is the same in both threads but of unknown value; a part left standing keeps its own.
      if (in.predicate_flag.empty()) for (const uint32_t u:effects[i].full) state.differs[u]=0;
      for (const uint32_t u:effects[i].touched) state.ones[u]=~0u;
    }
    for (const uint32_t u:effects[i].touched)
      if (u>=kUnitAddress && u<kUnitAddress+16) state.floor[u-kUnitAddress]=0;
  }
}
}
