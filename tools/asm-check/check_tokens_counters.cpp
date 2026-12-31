#include "check_tokens_counters.hpp"
#include "asm_cfg.hpp"
#include <algorithm>
#include <charconv>

namespace zero {
namespace {
bool integer(std::string_view type) { return type=="ud" || type=="d" || type=="uw" || type=="w"; }
}

std::optional<int64_t> asm_immediate(const AsmOperand& operand) {
  if (operand.file!=AsmFile::immediate || (operand.modifier && operand.modifier!='-')) return {};
  auto text=operand.text.substr(0,operand.text.find(':'));
  const int base=text.starts_with("0x") ? 16 : 10;
  if (base==16) text.remove_prefix(2);
  int64_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value,base);
  if (error!=std::errc{} || end!=text.data()+text.size()) return {};
  return operand.modifier ? -value : value;   // the parser keeps the minus apart
}

std::optional<AsmConstant> asm_constant(const AsmInstruction& in) {
  if (in.base!="mov" || in.predicate!="W" || in.lanes!=1 || !in.condition.empty() || in.operands.size()!=2) return {};
  const auto& to=in.operands[0];
  const auto value=asm_immediate(in.operands[1]);
  const uint32_t bytes=asm_type_bytes(to.type);
  if (!value || to.file!=AsmFile::grf || to.indirect || !bytes || !integer(to.type)) return {};
  return AsmConstant{to.reg*kRegisterBytes+to.sub*bytes,bytes,uint64_t(*value)};
}

std::optional<AsmAdded> asm_added(const AsmInstruction& in) {
  if (in.base!="add" || in.predicate!="W" || in.lanes!=1 || !in.condition.empty() || in.operands.size()!=3) return {};
  const auto& to=in.operands[0];
  const auto& from=in.operands[1];
  const auto by=asm_immediate(in.operands[2]);
  const uint32_t bytes=asm_type_bytes(to.type);
  // `-1:uw` is 65535, not minus one.
  if (!by || !*by || (*by<0 && in.operands[2].type!="w" && in.operands[2].type!="d") ||
      to.file!=AsmFile::grf || from.file!=AsmFile::grf || to.indirect || from.indirect || from.modifier ||
      to.reg!=from.reg || to.sub!=from.sub || to.type!=from.type || from.region!="0;1,0" || !bytes || !integer(to.type))
    return {};
  return AsmAdded{to.reg*kRegisterBytes+to.sub*bytes,bytes,to.type=="d" || to.type=="w",*by};
}

namespace {
// The lowest value each `uw` subregister of a0 can hold.
using Lowest=std::array<uint32_t,16>;

void addressed(const AsmInstruction& in, Lowest& lowest) {
  if (in.operands.empty() || in.operands[0].file!=AsmFile::address) return;
  const auto& to=in.operands[0];
  const bool one=in.lanes==1 && to.type=="uw";
  std::optional<int64_t> from;
  if (one && in.base=="mov" && in.operands.size()==2) from=asm_immediate(in.operands[1]);
  if (one && in.base=="add" && in.operands.size()==3) {
    const auto& x=in.operands[1];
    const auto by=asm_immediate(in.operands[2]);
    if (by && *by>=0 && x.file==AsmFile::address && x.sub==to.sub) return;   // it only grows
    if (by && *by>=0 && x.file==AsmFile::grf && !x.modifier && (x.type=="uw" || x.type=="ud")) from=by;
  }
  // In `uw` units: a `:ud` write covers two subregisters. A predicated write may keep the old value.
  const uint32_t bytes=asm_type_bytes(to.type), first=to.sub*bytes/2, count=std::max(in.lanes*bytes/2,1u);
  const uint32_t value=from && *from>=0 ? uint32_t(*from) : 0;
  for (uint32_t i=first;i<first+count && i<lowest.size();++i)
    lowest[i]=in.predicate=="W" ? value : std::min(lowest[i],value);
}
}

std::vector<uint32_t> asm_indirect_floor(const AsmProgram& program) {
  Lowest unreached;
  unreached.fill(UINT32_MAX);
  std::vector<Lowest> before(program.code.size(),unreached);
  if (!before.empty()) before[0].fill(0);
  // Forwards to a fixed point: a join keeps the lower bound of its ways, and no write makes up a new value.
  for (bool fell=true;fell;) {
    fell=false;
    for (size_t at=0;at<program.code.size();++at) {
      if (before[at]==unreached) continue;
      Lowest after=before[at];
      addressed(program.code[at],after);
      for (const size_t next:asm_successors(program,at))
        for (size_t i=0;i<after.size();++i)
          if (after[i]<before[next][i]) { before[next][i]=after[i]; fell=true; }
    }
  }
  std::vector<uint32_t> floors(program.code.size(),UINT32_MAX);
  for (size_t at=0;at<program.code.size();++at) {
    const auto& in=program.code[at];
    if (in.operands.empty() || !in.operands[0].indirect) continue;
    const auto& to=in.operands[0];
    int64_t offset=0;   // `r[a0.n,offset]`
    if (const auto comma=to.text.find(','); comma<to.text.find(']')) {
      const auto digits=to.text.substr(comma+1,to.text.find(']')-comma-1);
      if (std::from_chars(digits.data(),digits.data()+digits.size(),offset).ec!=std::errc{}) offset=INT32_MIN;
    }
    const uint32_t base=to.sub<16 && before[at][to.sub]!=UINT32_MAX ? before[at][to.sub] : 0;
    floors[at]=uint32_t(std::max<int64_t>(int64_t(base)+offset,0));
  }
  return floors;
}

int8_t AsmCounters::find(uint32_t at, uint32_t bytes) const {
  for (size_t i=0;i<counters_.size();++i)
    if (counters_[i].at==at && counters_[i].bytes==bytes) return int8_t(i);
  return -1;
}

AsmCounters AsmCounters::build(const AsmProgram& program, const std::vector<AsmUse>& uses) {
  AsmCounters counters;
  counters.tests_.resize(program.code.size());
  // `and (eq)f null x mask` under (W) on a scalar x that some constant starts.
  for (size_t at=0;at<program.code.size();++at) {
    const auto& in=program.code[at];
    if (in.base!="and" || in.predicate!="W" || in.operands.size()!=3 ||
        (in.condition!="(eq)" && in.condition!="(ne)") || in.operands[0].file!=AsmFile::null) continue;
    const auto& x=in.operands[1];
    const auto mask=asm_immediate(in.operands[2]);
    const uint32_t bytes=asm_type_bytes(x.type);
    if (!mask || *mask<0 || x.file!=AsmFile::grf || x.indirect || x.modifier || x.region!="0;1,0" || !bytes || !integer(x.type))
      continue;
    const uint32_t where=x.reg*kRegisterBytes+x.sub*bytes;
    if (!std::ranges::any_of(program.code,[&](const AsmInstruction& other) {
          const auto start=asm_constant(other);
          return start && start->at==where && start->bytes==bytes;
        })) continue;
    int8_t counter=counters.find(where,bytes);
    if (counter<0) {
      if (counters.counters_.size()==kCounters) continue;
      counter=int8_t(counters.counters_.size());
      counters.counters_.push_back({where,bytes});
    }
    counters.tests_[at]={counter,in.condition=="(ne)",*mask};
  }
  counters.steps_.resize(program.code.size());
  const auto floors=asm_indirect_floor(program);
  for (size_t at=0;at<program.code.size();++at) {
    const auto& in=program.code[at];
    Step& step=counters.steps_[at];
    for (size_t i=0;i<counters.counters_.size();++i) {
      const Counter& c=counters.counters_[i];
      if (c.at+c.bytes>floors[at] ||
          std::ranges::any_of(uses[at].writes,[&](uint32_t byte) { return byte>=c.at && byte<c.at+c.bytes; }))
        step.writes|=uint8_t(1u<<i);
    }
    if (const auto start=asm_constant(in)) {
      step.counter=counters.find(start->at,start->bytes);
      step.value=int64_t(start->bits);
    } else if (const auto sum=asm_added(in)) {
      step.counter=counters.find(sum->at,sum->bytes);
      step.add=true;
      step.value=sum->by;
    }
  }
  return counters;
}

void AsmCounters::written(Values& values, size_t at) const {
  const Step& step=steps_[at];
  const uint8_t before=step.counter<0 ? 0 : values[size_t(step.counter)];
  for (size_t i=0;i<kCounters;++i)
    if (step.writes>>i&1) values[i]=0;
  if (step.counter<0 || (step.add && !before)) return;
  const int64_t value=step.add ? before-1+step.value : step.value;
  if (value>=0 && value<=kTop) values[size_t(step.counter)]=uint8_t(value+1);
}

std::optional<bool> AsmCounters::tested(const Values& values, size_t at) const {
  const Test& test=tests_[at];
  if (test.counter<0 || !values[size_t(test.counter)]) return {};
  return (((values[size_t(test.counter)]-1)&test.mask)==0)!=test.negated;
}

std::optional<int64_t> AsmCounters::value(const Values& values, uint32_t at, uint32_t bytes) const {
  const int8_t counter=find(at,bytes);
  if (counter<0 || !values[size_t(counter)]) return {};
  return values[size_t(counter)]-1;
}
}
