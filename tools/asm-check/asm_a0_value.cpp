#include "asm_a0_value.hpp"
#include <algorithm>
#include <charconv>

namespace zero {
namespace {
int64_t bounded(__int128 v) {
  return int64_t(std::clamp<__int128>(v,-kAsmUnbounded,kAsmUnbounded));
}
AsmRange span(__int128 lo, __int128 hi) { return {bounded(lo),bounded(hi),false}; }

// What the type can hold; an unknown of a type that is no integer stays unbounded.
AsmRange type_range(std::string_view type) {
  if (type=="ub") return {0,0xFF};
  if (type=="b") return {-0x80,0x7F};
  if (type=="uw") return {0,0xFFFF};
  if (type=="w") return {-0x8000,0x7FFF};
  if (type=="ud") return {0,0xFFFFFFFF};
  if (type=="d") return {INT32_MIN,INT32_MAX};
  return {};
}
// A bound that a loop has stepped away. It stays open, so that the other bound outlives a type's range.
bool open(int64_t bound) { return bound>=kAsmUnbounded/2 || bound<=-kAsmUnbounded/2; }
// The value as the type holds it: itself where it fits, anything of the type where it may not. A value open on one side
// keeps its other bound: this takes a loop not to step it round its type.
AsmRange held(const AsmRange& v, std::string_view type) {
  const auto range=type_range(type);
  if (open(v.lo) && open(v.hi)) return range;
  if (open(v.hi)) return v.lo>=range.lo && v.lo<=range.hi ? AsmRange{v.lo,kAsmUnbounded} : range;
  if (open(v.lo)) return v.hi>=range.lo && v.hi<=range.hi ? AsmRange{-kAsmUnbounded,v.hi} : range;
  return v.lo>=range.lo && v.hi<=range.hi ? AsmRange{v.lo,v.hi} : range;
}

AsmRange immediate(const AsmOperand& o) {
  if (o.type=="v") return {-8,7};
  if (o.type=="uv") return {0,15};
  if (asm_floating(o.type)) return {};
  auto text=o.text.substr(0,o.text.find(':'));
  const bool below=text.starts_with('-');
  if (below) text.remove_prefix(1);
  int base=10;
  if (text.starts_with("0x")) { base=16; text.remove_prefix(2); }
  uint64_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value,base);
  if (error!=std::errc{} || end!=text.data()+text.size() || value>0xFFFFFFFF) return type_range(o.type);
  int64_t v=int64_t(value);
  if (base==16 && o.type=="d") v=int32_t(uint32_t(value));
  if (base==16 && o.type=="w") v=int16_t(uint16_t(value));
  return below ? AsmRange{-v,-v} : AsmRange{v,v};
}

// The element of `size` bytes at byte `at` of the words.
AsmRange element(const AsmWords& words, uint32_t at, uint32_t size, std::string_view type) {
  const AsmRange low=words.get(at/2);
  if (size==1) return at%2==0 && low.lo>=0 && low.hi<=0xFF && !low.whole ? low : type_range(type);
  if (size==2) return low.whole ? type_range(type) : held(low,type);
  if (size!=4) return {};
  const AsmRange high=words.get(at/2+1);
  // A zero upper word leaves the lower one as it is only if that one is not negative: else it was written as a word.
  if (high.whole || (high.lo==0 && high.hi==0 && low.lo>=0)) return held(low,type);
  if (low.lo>=0 && low.hi<=0xFFFF && high.lo>=0 && high.hi<=0xFFFF)
    return held({low.lo+high.lo*0x10000,low.hi+high.hi*0x10000},type);
  return type_range(type);
}

// The first byte of each element a direct operand of the register file or of a0 names.
Result<std::vector<uint32_t>> elements(const AsmOperand& o, uint32_t lanes, bool destination) {
  const uint32_t size=asm_type_bytes(o.type);
  std::vector<uint32_t> at;
  if (o.file==AsmFile::address) {
    ZERO_ASSIGN(steps,asm_region_elements(o.region,lanes,destination));
    for (const uint32_t e:steps) at.push_back(kAsmWordAddress*2+(o.sub+e)*size);
  } else if (o.file==AsmFile::grf) {
    ZERO_ASSIGN(bytes,asm_operand_bytes(o,lanes,destination));
    for (const uint32_t b:bytes) if (b%size==0) at.push_back(b);
  }
  return at;
}

// All that any lane reads of a source.
Result<AsmRange> source(const AsmOperand& o, uint32_t lanes, const AsmWords& words) {
  AsmRange value;
  if (o.file==AsmFile::immediate) value=immediate(o);
  else if (o.indirect || (o.file!=AsmFile::grf && o.file!=AsmFile::address) || asm_floating(o.type))
    value=type_range(o.type);
  else {
    ZERO_ASSIGN(at,elements(o,lanes,false));
    if (at.empty()) return type_range(o.type);
    const uint32_t size=asm_type_bytes(o.type);
    value=element(words,at[0],size,o.type);
    for (const uint32_t a:at) value=asm_range_join(value,element(words,a,size,o.type));
  }
  if (o.modifier=='-') value={-value.hi,-value.lo};
  else if (o.modifier=='a') value={0,std::max(-value.lo,value.hi)};
  else if (o.modifier) value={};
  return value;
}

AsmRange product(const AsmRange& a, const AsmRange& b) {
  const __int128 p[]={__int128(a.lo)*b.lo,__int128(a.lo)*b.hi,__int128(a.hi)*b.lo,__int128(a.hi)*b.hi};
  return span(*std::ranges::min_element(p),*std::ranges::max_element(p));
}
AsmRange sum(const AsmRange& a, const AsmRange& b) { return span(__int128(a.lo)+b.lo,__int128(a.hi)+b.hi); }

AsmRange combine(std::string_view base, const std::vector<AsmRange>& v) {
  const auto exact=[](const AsmRange& r, int64_t most) { return r.lo==r.hi && r.lo>=0 && r.lo<=most; };
  if (base=="mov" && v.size()==1) return v[0];
  if (base=="add" && v.size()==2) return sum(v[0],v[1]);
  if (base=="add3" && v.size()==3) return sum(sum(v[0],v[1]),v[2]);
  if (base=="mul" && v.size()==2) return product(v[0],v[1]);
  if (base=="mad" && v.size()==3) return sum(v[0],product(v[1],v[2]));
  if (base=="sel" && v.size()==2) return asm_range_join(v[0],v[1]);
  if (base=="shl" && v.size()==2 && exact(v[1],31)) return product(v[0],{int64_t(1)<<v[1].lo,int64_t(1)<<v[1].lo});
  if ((base=="asr" || (base=="shr" && v[0].lo>=0)) && v.size()==2 && exact(v[1],31))
    return {v[0].lo>>v[1].lo,v[0].hi>>v[1].lo};
  if (base=="and" && v.size()==2 && (v[0].lo>=0 || v[1].lo>=0)) {
    int64_t most=kAsmUnbounded;
    for (const AsmRange& r:v) if (r.lo>=0) most=std::min(most,r.hi);
    return {0,most};
  }
  return {};
}

void store(AsmWords& words, uint32_t at, uint32_t size, const AsmRange& value, bool keeps) {
  const auto put=[&](uint32_t word, const AsmRange& v) {
    words.set(word,keeps ? asm_range_join(words.get(word),v) : v);
  };
  const uint32_t word=at/2;
  if (size==4) {
    // Two halves where the upper one is one number, as in two addresses packed in a dword.
    if (value.lo>=0 && value.hi<=0xFFFFFFFF && value.lo>>16==value.hi>>16) {
      put(word,{value.lo&0xFFFF,value.hi&0xFFFF});
      put(word+1,{value.lo>>16,value.hi>>16});
    } else {
      put(word,value);
      put(word+1,{-kAsmUnbounded,kAsmUnbounded,true});
    }
    return;
  }
  // A word of a dword held whole: the other word is no longer known from it.
  if (word<kAsmWordAddress && words.get(word|1).whole) {
    if (word%2) words.set(word-1,held(words.get(word-1),"uw"));
    words.set(word|1,AsmRange{});
  }
  if (size==2) put(word,value);
  else for (uint32_t b=0;b<size;b+=2) put((at+b)/2,AsmRange{});
}
}

AsmRange asm_range_join(const AsmRange& a, const AsmRange& b) {
  const bool a_zero=a.lo==0 && a.hi==0, b_zero=b.lo==0 && b.hi==0;
  if ((a.whole && (b.whole || b_zero)) || (b.whole && a_zero)) return {-kAsmUnbounded,kAsmUnbounded,true};
  return {std::min(a.lo,b.lo),std::max(a.hi,b.hi),false};
}

AsmRange AsmWords::get(uint32_t word) const {
  return word<index.size() && index[word]>=0 ? values[size_t(index[word])] : AsmRange{};
}
void AsmWords::set(uint32_t word, const AsmRange& value) {
  if (word<index.size() && index[word]>=0) values[size_t(index[word])]=value;
}

Status asm_range_step(const AsmInstruction& in, const AsmUse& use, AsmWords words) {
  bool followed=false;
  for (const uint32_t s:use.writes) {
    const uint32_t word=s<kSlotFlag ? s/2 : s>=kSlotAddress ? kAsmWordAddress+(s-kSlotAddress)/2 : kAsmWords;
    followed=followed || (word<words.index.size() && words.index[word]>=0);
  }
  if (!followed) return {};
  const uint32_t lanes=std::max(in.lanes,1u);
  const bool message=in.base.starts_with("send") || in.base.starts_with("dpas");
  const AsmOperand* to=in.operands.empty() ? nullptr : &in.operands[0];
  if (!message && to && !to->indirect && (to->file==AsmFile::grf || to->file==AsmFile::address)) {
    std::vector<AsmRange> values;
    for (size_t o=1;o<in.operands.size();++o) {
      ZERO_ASSIGN(value,source(in.operands[o],lanes,words));
      values.push_back(value);
    }
    const AsmRange result=held(values.empty() ? AsmRange{} : combine(in.base,values),to->type);
    const bool keeps=!in.predicate.starts_with("W") || (!in.predicate_flag.empty() && in.base!="sel");
    ZERO_ASSIGN(at,elements(*to,lanes,true));
    for (const uint32_t a:at) store(words,a,asm_type_bytes(to->type),result,keeps);
    return {};
  }
  for (const uint32_t s:use.writes) {
    if (s<kSlotFlag) words.set(s/2,AsmRange{});
    else if (s>=kSlotAddress) words.set(kAsmWordAddress+(s-kSlotAddress)/2,AsmRange{});
  }
  return {};
}
}
