#include "check_affine.hpp"
#include <bit>
#include <charconv>

namespace zero {
namespace {
std::optional<int64_t> number(const AsmOperand& operand) {
  auto text=operand.text.substr(0,operand.text.find(':'));
  const bool negative=text.starts_with('-');
  if (negative) text.remove_prefix(1);
  int base=10;
  if (text.starts_with("0x")) { text.remove_prefix(2); base=16; }
  uint64_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value,base);
  if (error!=std::errc{} || end!=text.data()+text.size()) return {};
  return negative ? -int64_t(value) : int64_t(value);
}
// The bits of a float immediate, which the disassembler prints with digits enough to give them back.
std::optional<int64_t> float_bits(const AsmOperand& operand) {
  const auto text=operand.text.substr(0,operand.text.find(':'));
  float value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value);
  if (error!=std::errc{} || end!=text.data()+text.size()) return {};
  return int64_t(std::bit_cast<uint32_t>(value));
}
Affine plain(int64_t constant, int64_t step=0) { return {0,constant,step,AffineKind::plain}; }
Affine mixed(const Affine& a, uint64_t salt) {
  return affine_unknown(affine_mix(a.sym,uint64_t(a.constant)),salt);
}

// What lane `lane` reads of source `i`.
Result<AffineValue> source(const AsmInstruction& in, size_t i, uint32_t lane, const AsmInfo& info,
    const AffineRegisters& registers) {
  const auto& o=in.operands[i];
  if (o.file==AsmFile::immediate) {
    // A float immediate is its bits, which compiled code uses for addresses too.
    const auto bits=o.type=="f" && !o.text.starts_with("0x") ? float_bits(o) : number(o);
    if (!bits || o.type=="hf" || o.type=="bf") return AffineValue{};
    if (o.type!="v" && o.type!="uv") return AffineValue{plain(*bits)};
    // Beside a dword lane i takes nibble 2i, else nibble i.
    const uint32_t nibble=(asm_type_bytes(in.operands[0].type)==4 ? 2*lane : lane)%8;
    const int64_t value=(*bits>>(4*nibble))&0xF;
    return AffineValue{plain(o.type=="v" && value>7 ? value-16 : value)};
  }
  const uint32_t bytes=asm_type_bytes(o.type);
  if (o.file==AsmFile::acc && bytes==4 && !o.modifier && !o.reg && o.sub+lane<32) return registers[kAffineAcc+o.sub+lane];
  if (o.file!=AsmFile::grf || o.indirect || !bytes || bytes>4 || o.region.empty() || (o.modifier && o.modifier!='-'))
    return AffineValue{};
  ZERO_ASSIGN(elements,asm_region_elements(o.region,std::max(in.lanes,1u),false));
  const uint32_t at=o.reg*32+(o.sub+elements[lane])*bytes;
  if (at/4>=kAffineDwords) return AffineValue{};
  if (bytes==2)
    if (const auto& word=registers[kAffineDwords+at/2]; word)
      return AffineValue{o.modifier=='-' ? Affine{0-word->sym,-word->constant,-word->step,AffineKind::plain} : *word};
  if (!registers[at/4]) return AffineValue{};
  Affine value=*registers[at/4];
  if (value.kind==AffineKind::low_byte) {
    if (bytes!=1 || at%4) return AffineValue{};
    value=plain(0,1);
  } else if (value.kind==AffineKind::ids) {
    // A word a lane: along x the lanes of thread t are items simd*t and on, and the other ids are 0 in a group along x.
    if (bytes!=2 || !info.group || (*info.group)[1]!=1 || (*info.group)[2]!=1) return AffineValue{};
    const uint32_t word=at/2-16;                        // from r1
    value=word<16 ? plain(word,info.simd) : plain(0);
  } else if (value.kind==AffineKind::header) {
    // Its low byte is the thread number; the dword can be copied and masked.
    if (bytes==4 && !o.modifier) return AffineValue{value};
    if (at%4) return AffineValue{};
    value=plain(0,1);
  } else if (bytes<4) {
    // The low part of a small number is the number. Of an unknown it is an unknown again.
    const uint32_t shift=(at%4)*8;
    if (value.number()) value=plain((value.constant>>shift)&(bytes==2 ? 0xFFFF : 0xFF));
    else if (value.uniform()) value=mixed(value,shift*8+bytes);
    else if (shift) return AffineValue{};
  }
  if (o.modifier=='-') value={0-value.sym,-value.constant,-value.step,AffineKind::plain,value.joined};
  return AffineValue{value};
}

AffineValue sum(const Affine& a, const Affine& b) {
  return Affine{a.sym+b.sym,a.constant+b.constant,a.step+b.step,AffineKind::plain};
}
AffineValue product(const Affine& a, const Affine& b) {
  const Affine& factor=a.number() ? a : b;
  const Affine& grows=a.number() ? b : a;
  if (factor.number())
    return Affine{grows.sym*uint64_t(factor.constant),grows.constant*factor.constant,grows.step*factor.constant,AffineKind::plain};
  if (!a.uniform() || !b.uniform()) return {};
  return affine_unknown(mixed(a,1).sym,mixed(b,2).sym);
}

// The result of one lane from its sources.
AffineValue combine(const AsmInstruction& in, const std::vector<Affine>& s) {
  const auto base=in.base;
  if (base=="mov" && s.size()==1) return s[0];
  if (base=="and" && s.size()==2 && s[0].kind==AffineKind::header && s[1].number() && s[1].constant==0xFF)
    return plain(0,1);
  if (std::ranges::any_of(s,[](const Affine& one) { return one.kind!=AffineKind::plain; })) return {};
  // A mask wide enough for every thread of a group leaves the thread number.
  if (base=="and" && s.size()==2 && s[1].number() && !(s[1].constant&(s[1].constant+1)) && !s[0].sym &&
      !s[0].constant && s[0].step>0 && s[0].step*64<=s[1].constant+1) return s[0];
  // A whole multiple of the thread number divided by a power of two, as lane 0's local id is.
  if (base=="shr" && s.size()==2 && s[1].number() && !s[0].sym && !s[0].constant && s[0].step &&
      !(s[0].step&((int64_t{1}<<(s[1].constant&31))-1))) return plain(0,s[0].step>>(s[1].constant&31));
  if (base=="add" || base=="addc") return s.size()==2 ? sum(s[0],s[1]) : AffineValue{};
  if (base=="add3" && s.size()==3) return sum(*sum(s[0],s[1]),s[2]);
  if (base=="mul" && s.size()==2) return product(s[0],s[1]);
  if (base=="mad" && s.size()==3) {
    const auto two=product(s[1],s[2]);
    return two ? sum(s[0],*two) : AffineValue{};
  }
  if (base=="shl" && s.size()==2 && s[1].number()) return product(s[0],plain(int64_t{1}<<(s[1].constant&31)));
  if (std::ranges::all_of(s,&Affine::number) && s.size()==2) {
    const uint32_t a=uint32_t(s[0].constant), b=uint32_t(s[1].constant);
    if (base=="and") return plain(a&b);
    if (base=="or") return plain(a|b);
    if (base=="xor") return plain(a^b);
    if (base=="shr") return plain(a>>(b&31));
  }
  if (s.empty() || !std::ranges::all_of(s,&Affine::uniform)) return {};
  uint64_t all=std::hash<std::string_view>{}(in.opcode);
  for (const Affine& one:s) all=affine_mix(all,mixed(one,3).sym);
  return affine_unknown(all,4);
}
}

Result<std::vector<std::pair<Affine,Affine>>> affine_compared(const AsmInstruction& in, const AsmInfo& info,
    const AffineRegisters& registers) {
  std::vector<std::pair<Affine,Affine>> values;
  if (in.operands.size()!=3) return values;
  for (uint32_t lane=0;lane<std::max(in.lanes,1u);++lane) {
    ZERO_ASSIGN(left,source(in,1,lane,info,registers));
    ZERO_ASSIGN(right,source(in,2,lane,info,registers));
    if (!left || !right) return std::vector<std::pair<Affine,Affine>>{};
    values.emplace_back(*left,*right);
  }
  return values;
}

Status affine_step(const AsmInstruction& in, size_t at, const AsmInfo& info, AffineRegisters& registers) {
  if (in.operands.empty()) return {};
  const auto& to=in.operands[0];
  if (to.indirect) {
    std::ranges::fill(registers,std::nullopt);
    return {};
  }
  const bool acc=to.file==AsmFile::acc && !to.reg;
  if (to.file!=AsmFile::grf && !acc) {
    // What goes to the accumulator beside the result is not followed.
    if (in.has_tag("AccWrEn")) std::fill(registers.begin()+kAffineAcc,registers.end(),std::nullopt);
    return {};
  }
  const bool matrix=in.base=="dpas" || in.base=="dpasw";
  const uint32_t lanes=std::max(in.lanes,1u);
  std::vector<uint32_t> written;
  if (acc) {}
  else if (matrix) for (uint32_t d=to.reg*8;d<(to.reg+8)*8;++d) written.push_back(d);
  else {
    ZERO_ASSIGN(bytes,asm_operand_bytes(to,lanes,true));
    for (const uint32_t byte:bytes) if (written.empty() || written.back()!=byte/4) written.push_back(byte/4);
  }
  // One dword or word a lane, of an integer type or a float copied bit for bit: anything else leaves it unknown.
  const bool words=to.type=="uw" || to.type=="w";
  const bool copied=in.base=="mov" && to.type=="f" && in.operands.size()==2 && in.operands[1].type=="f" &&
      !in.operands[1].modifier;
  uint32_t stride=1;                                  // dwords or words from one lane's to the next
  if (lanes>1) std::from_chars(to.region.data(),to.region.data()+to.region.size(),stride);
  std::vector<AffineValue> results;
  const bool followed=(words || copied || to.type=="ud" || to.type=="d") && !matrix && in.base!="math" &&
      in.predicate_flag.empty() && !to.modifier;
  for (uint32_t lane=0;followed && lane<lanes;++lane) {
    std::vector<Affine> sources;
    bool known=true;
    AffineValue result;
    for (size_t i=1;known && i<in.operands.size();++i) {
      ZERO_ASSIGN(value,source(in,i,lane,info,registers));
      if (value) sources.push_back(*value); else known=false;
    }
    if (known) result=combine(in,sources);
    if (result && std::ranges::any_of(sources,&Affine::joined)) result->joined=true;
    results.push_back(result);
  }
  // Behind a mach the accumulator holds the low half of the product; behind other writes to it, what all have alike.
  std::vector<AffineValue> spilled;
  for (uint32_t lane=0;in.has_tag("AccWrEn") && lane<std::min(lanes,32u);++lane) {
    std::vector<Affine> sources;
    for (size_t i=1;i<in.operands.size();++i) {
      ZERO_ASSIGN(value,source(in,i,lane,info,registers));
      if (value) sources.push_back(*value);
    }
    AffineValue low;
    if (sources.size()+1==in.operands.size()) {
      if (in.base=="mach" && sources.size()==2) low=product(sources[0],sources[1]);
      else if (std::ranges::all_of(sources,&Affine::uniform)) {
        uint64_t all=at+5;
        for (const Affine& one:sources) all=affine_mix(all,mixed(one,lane).sym);
        low=affine_unknown(all,6);
      }
    }
    spilled.push_back(low);
  }
  // A `mov` of the thread number into the low byte of a dword, as compiled start code keeps it.
  bool byte=false;
  if (!acc && to.type=="b" && in.base=="mov" && lanes==1 && in.operands.size()==2 && in.predicate_flag.empty() &&
      !(to.sub%4) && to.reg*8+to.sub/4<kAffineDwords) {
    ZERO_ASSIGN(value,source(in,1,0,info,registers));
    byte=value && value->kind==AffineKind::plain && !value->sym && !value->constant && value->step==1;
  }
  for (const uint32_t d:written) affine_clear(registers,d);
  if (byte) registers[to.reg*8+to.sub/4]=Affine{0,0,0,AffineKind::low_byte};
  if (in.has_tag("AccWrEn")) {
    std::fill(registers.begin()+kAffineAcc,registers.end(),std::nullopt);
    std::ranges::copy(spilled,registers.begin()+kAffineAcc);
  }
  if (acc && !followed) std::fill(registers.begin()+kAffineAcc,registers.end(),std::nullopt);
  const uint32_t first=acc ? kAffineAcc+to.sub : words ? kAffineDwords+to.reg*16+to.sub : to.reg*8+to.sub;
  const uint32_t end=acc ? kAffineValues : words ? kAffineAcc : kAffineDwords;
  for (uint32_t lane=0;lane<results.size();++lane)
    if (first+lane*stride<end) registers[first+lane*stride]=results[lane];
  return {};
}
}
