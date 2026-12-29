#include "check_pairs_values.hpp"
#include "check_pairs_bits.hpp"
#include <algorithm>
#include <charconv>

namespace zero {
namespace {
struct Type { uint32_t bytes; bool sign; };
std::optional<Type> integer(std::string_view type) {
  if (type=="ud") return Type{4,false};
  if (type=="d") return Type{4,true};
  if (type=="uw") return Type{2,false};
  if (type=="w") return Type{2,true};
  if (type=="ub") return Type{1,false};
  if (type=="b") return Type{1,true};
  return {};
}
uint32_t width_mask(uint32_t bytes) { return bytes==4 ? ~0u : (1u<<bytes*8)-1; }

// The value of an immediate in one lane; `v` and `uv` hold a nibble a lane.
std::optional<uint32_t> immediate(const AsmOperand& o, uint32_t lane) {
  auto text=o.text.substr(0,o.text.find(':'));
  const bool hex=text.starts_with("0x");
  if (hex) text.remove_prefix(2);
  uint64_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value,hex ? 16 : 10);
  if (error!=std::errc{} || end!=text.data()+text.size()) return {};
  if (o.type=="v" || o.type=="uv") {
    const uint32_t nibble=uint32_t(value>>4*(lane%8))&15;
    value=o.type=="v" && nibble>7 ? nibble|~15u : nibble;
  } else if (!integer(o.type)) return {};
  return o.modifier=='-' ? uint32_t(0)-uint32_t(value) : uint32_t(value);
}

// Where lane `lane` of a register operand lies: a unit, and the shift within it. a0 has two bytes a unit.
struct Place { uint32_t unit, shift; };
std::optional<Place> place(const AsmOperand& o, uint32_t lanes, uint32_t lane, bool destination, uint32_t bytes) {
  if (o.indirect || (o.file!=AsmFile::grf && o.file!=AsmFile::address)) return {};
  const auto elements=asm_region_elements(o.region.empty() ? std::string_view("1") : o.region,lanes,destination);
  if (!elements || lane>=elements->size()) return {};
  const uint32_t at=(o.sub+(*elements)[lane])*bytes;
  if (o.file==AsmFile::address) return bytes==2 ? std::optional(Place{kUnitAddress+at/2,0}) : std::nullopt;
  const uint32_t unit=o.reg*8+at/4;
  return unit<kUnitFlag ? std::optional(Place{unit,at%4*8}) : std::nullopt;
}

std::optional<Bits> read(const ThreadUnits& state, const AsmOperand& o, uint32_t lanes, uint32_t lane) {
  if (o.file==AsmFile::flag) {
    const uint32_t unit=asm_flag_unit(o.reg,o.sub);
    return Bits{state[unit] ? ~0u : 0u,~0u};
  }
  if (o.modifier=='~' || o.modifier=='a') return {};
  if (o.file==AsmFile::immediate) {
    const auto value=immediate(o,lane);
    return value ? std::optional(Bits{0,*value}) : std::nullopt;
  }
  const auto type=integer(o.type);
  if (!type) return {};
  const auto at=place(o,lanes,lane,false,type->bytes);
  if (!at) return {};
  const uint32_t mask=width_mask(type->bytes);
  Bits bits{(state.differs[at->unit]>>at->shift)&mask,(state.ones[at->unit]>>at->shift)&mask};
  if (type->sign && type->bytes<4) {
    const uint32_t top=1u<<(type->bytes*8-1);
    if (bits.differs&top) bits.differs|=~mask;
    if (bits.ones&top) bits.ones|=~mask;
  }
  if (o.modifier=='-') return bits_negated(bits);
  return bits;
}

// The least a word of a0 holds after `in`: known after a mov of a constant, and after adding one to a value that cannot
// wrap with it; else 0.
uint32_t least(const AsmInstruction& in, const ThreadUnits& state, uint32_t lanes) {
  const auto& last=in.operands.back();
  const auto constant=last.file==AsmFile::immediate ? immediate(last,0) : std::nullopt;
  if (!constant || *constant>0xFFFF) return 0;
  if (in.base=="mov" && in.operands.size()==2) return *constant;
  if (in.base!="add" || in.operands.size()!=3) return 0;
  const auto& added=in.operands[1];
  const auto most=read(state,added,lanes,0);
  if (!most || added.modifier || uint64_t(most->ones)+*constant>0xFFFF) return 0;
  return *constant+(added.file==AsmFile::address && added.sub<state.floor.size() ? state.floor[added.sub] : 0);
}

struct Write { uint32_t unit, shift, mask; Bits bits; };
void apply(ThreadUnits& state, const Write& w, bool merge) {
  const uint32_t field=w.mask<<w.shift;
  const uint32_t differs=(w.bits.differs&w.mask)<<w.shift, ones=(w.bits.ones&w.mask)<<w.shift;
  if (merge) {
    state.differs[w.unit]|=differs;
    state.ones[w.unit]|=ones;
  } else {
    state.differs[w.unit]=(state.differs[w.unit]&~field)|differs;
    state.ones[w.unit]=(state.ones[w.unit]&~field)|ones;
  }
}
}

bool thread_values(const AsmInstruction& in, ThreadUnits& state) {
  if (in.operands.size()<2 || !bits_known(in.base)) return false;
  const uint32_t lanes=std::max(in.lanes,1u);
  const auto& destination=in.operands[0];
  const bool compare=in.base=="cmp";
  const auto type=integer(destination.type);
  const bool to_flag=destination.file==AsmFile::flag;
  if (destination.file!=AsmFile::null && !to_flag && (!type || destination.indirect || destination.modifier)) return false;
  if (!in.flag.empty() && !compare && in.base!="sel") return false;
  std::vector<Write> writes;
  bool flag_differs=false;
  for (uint32_t lane=0;lane<lanes;++lane) {
    std::vector<Bits> sources;
    for (size_t i=1;i<in.operands.size();++i) {
      const auto bits=read(state,in.operands[i],lanes,lane);
      if (!bits) return false;
      sources.push_back(*bits);
    }
    std::optional<Bits> result;
    if (compare) {
      if (sources.size()!=2) return false;
      const bool differs=bits_compare_differs(in.condition,sources[0],sources[1]);
      flag_differs|=differs;
      result=differs ? Bits{~0u,~0u} : Bits{0,~0u};
    } else result=bits_apply(in,sources);
    if (!result) return false;
    if (to_flag) { flag_differs|=result->differs!=0; continue; }
    if (destination.file==AsmFile::null) continue;
    const auto at=place(destination,lanes,lane,true,type->bytes);
    if (!at) return false;
    writes.push_back({at->unit,at->shift,width_mask(type->bytes),*result});
  }
  const auto flag_unit=[](std::string_view name, size_t at) {
    return asm_flag_unit(uint32_t(name[at]-'0'),uint32_t(name[at+2]-'0'));
  };
  const bool predicated=!in.predicate_flag.empty();
  // Under a flag that differs, one thread writes and the other does not.
  const bool split=predicated && state[flag_unit(in.predicate_flag,1)];
  const uint32_t floor=destination.file==AsmFile::address ? least(in,state,lanes) : 0;
  for (auto w:writes) {
    if (split) w.bits={~0u,~0u};
    apply(state,w,predicated);
    if (destination.file!=AsmFile::address) continue;
    auto& word=state.floor[w.unit-kUnitAddress];
    word=predicated ? std::min(word,floor) : floor;
  }
  const auto set_flag=[&](uint32_t unit) {
    const bool differs=flag_differs || split || (predicated && state[unit]);
    state.differs[unit]=differs ? 1 : 0;
  };
  if (compare && in.flag.size()>=4) set_flag(flag_unit(in.flag,in.flag.find('f')+1));
  if (to_flag) set_flag(asm_flag_unit(destination.reg,destination.sub));
  return true;
}
}
