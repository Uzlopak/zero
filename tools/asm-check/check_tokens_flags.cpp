#include "check_tokens_flags.hpp"
#include "asm_cfg.hpp"
#include "asm_uses.hpp"
#include <algorithm>

namespace zero {
namespace {
uint32_t written_flags(const AsmInstruction& in) {
  uint32_t bits=0;
  if (in.flag.size()>=4) bits|=1u<<(uint32_t(in.flag[1]-'0')*2+uint32_t(in.flag[3]-'0'))%8;
  if (!in.operands.empty() && in.operands[0].file==AsmFile::flag && !in.operands[0].region.empty())
    bits|=1u<<(in.operands[0].reg*2+in.operands[0].sub)%8;
  return bits;
}
}

std::optional<std::pair<uint32_t,bool>> asm_scalar_guard(const AsmInstruction& in) {
  auto text=in.predicate;
  if (!text.starts_with("W&")) return {};
  text.remove_prefix(2);
  const bool negated=text.starts_with('~');
  if (negated) text.remove_prefix(1);
  if (text.size()!=4 || text[0]!='f' || text[2]!='.') return {};
  return std::pair{uint32_t(text[1]-'0')*2+uint32_t(text[3]-'0'),negated};
}

Result<AsmFlags> AsmFlags::build(const AsmProgram& program) {
  ZERO_ASSIGN(uses,asm_uses(program));
  AsmFlags flags;
  static_cast<void>(flags.number({}));   // 0 is the context that knows nothing
  flags.counters_=AsmCounters::build(program,uses);
  for (const auto& in:program.code) {
    flags.writes_.push_back(written_flags(in));
    flags.makes_.push_back(0);
    // Every lane reads the same scalar, so every bit of the flag is the one answer.
    // Under a scalar flag the compare is made or not, and the walk takes both.
    if (in.base!="cmp" || (in.predicate!="W" && !(in.lanes==1 && asm_scalar_guard(in))) || in.flag.empty() ||
        in.operands.size()!=3) continue;
    const auto& x=in.operands[1];
    const auto bound=asm_immediate(in.operands[2]);
    const auto type=x.type;
    const uint32_t bytes=asm_type_bytes(type);
    if (!bound || x.file!=AsmFile::grf || x.indirect || x.modifier || x.region!="0;1,0" || !bytes ||
        !(type=="ud" || type=="d" || type=="uw" || type=="w")) continue;
    const bool sign=type=="d" || type=="w";
    // A negative or a large immediate means another bound in the other signedness, so take only those both read alike.
    if ((*bound<0 && !sign) || (*bound>=0x8000 && sign)) continue;
    Condition condition{x.reg*kRegisterBytes+x.sub*bytes,bytes,sign,false,*bound};
    bool negated=false;
    const auto relation=in.condition;
    if (relation=="(eq)" || relation=="(ne)") { condition.equal=true; negated=relation=="(ne)"; }
    else if (relation=="(gt)") {}
    else if (relation=="(ge)") condition.bound-=1;
    else if (relation=="(le)") negated=true;
    else if (relation=="(lt)") { negated=true; condition.bound-=1; }
    else continue;
    auto found=std::ranges::find(flags.conditions_,condition);
    if (found==flags.conditions_.end()) {
      if (flags.conditions_.size()==32) continue;
      found=flags.conditions_.insert(found,condition);
    }
    flags.makes_.back()=uint8_t((size_t(found-flags.conditions_.begin())+1)*2+negated);
  }
  // A write of the value, or one through a0 that may reach it, makes the answers about it old.
  const auto floors=asm_indirect_floor(program);
  for (size_t at=0;at<program.code.size();++at) {
    const auto& in=program.code[at];
    uint32_t changes=0;
    for (size_t i=0;i<flags.conditions_.size();++i) {
      const Condition& c=flags.conditions_[i];
      if (c.at+c.bytes>floors[at] ||
          std::ranges::any_of(uses[at].writes,[&](uint32_t byte) { return byte>=c.at && byte<c.at+c.bytes; }))
        changes|=1u<<i;
    }
    flags.changes_.push_back(changes);
    uint32_t answered=0, answers=0;
    if (const auto written=asm_constant(in))
      for (size_t i=0;i<flags.conditions_.size();++i) {
        const Condition& c=flags.conditions_[i];
        if (c.at<written->at || c.at+c.bytes>written->at+written->bytes) continue;
        const uint32_t width=8*c.bytes;
        const uint64_t bits=(written->bits>>(8*(c.at-written->at)))&(~uint64_t(0)>>(64-width));
        const int64_t x=c.sign && (bits>>(width-1)&1) ? int64_t(bits)-(int64_t(1)<<width) : int64_t(bits);
        answered|=1u<<i;
        answers|=uint32_t(c.equal ? x==c.bound : x>c.bound)<<i;
      }
    flags.sets_.push_back({answered,answers});
    auto& steps=flags.steps_.emplace_back();
    if (const auto sum=asm_added(in))
      for (uint32_t from=0;from<flags.conditions_.size();++from) {
        const Condition& b=flags.conditions_[from];
        if (b.equal || b.at!=sum->at || b.bytes!=sum->bytes || b.sign!=sum->sign) continue;
        // Without wrapping: x <= bound gives x + k <= bound + k, and x > bound gives x - m > bound - m.
        const bool above=sum->by<0;
        const int64_t top=(int64_t(1)<<(8*b.bytes-b.sign))-1, bottom=b.sign ? -top-1 : 0, next=b.bound+sum->by;
        if (above ? next<bottom-1 : next>top) continue;
        uint32_t mask=0;
        for (size_t i=0;i<flags.conditions_.size();++i) {
          const Condition& c=flags.conditions_[i];
          if (!c.equal && c.at==b.at && c.bytes==b.bytes && c.sign==b.sign && (above ? c.bound<=next : c.bound>=next))
            mask|=1u<<i;
        }
        if (mask) steps.push_back({from,above,mask});
      }
  }
  // Backwards to a fixed point. Answers about a value nothing asks about again only multiply the contexts.
  flags.live_.assign(program.code.size(),0);
  for (bool grew=true;grew;) {
    grew=false;
    for (size_t at=program.code.size();at-->0;) {
      uint32_t live=0;
      for (const size_t next:asm_successors(program,at)) live|=flags.live_[next];
      uint32_t before=0;   // what the sum is asked about comes from these
      for (const Step& step:flags.steps_[at])
        if (live&step.mask) before|=1u<<step.from;
      live&=~flags.changes_[at];
      live|=before;
      if (flags.makes_[at]) live|=1u<<(flags.makes_[at]/2-1);
      if (live!=flags.live_[at]) { flags.live_[at]=live; grew=true; }
    }
  }
  flags.arrived_.resize(program.code.size());
  return flags;
}

uint32_t AsmFlags::number(const Context& context) {
  const auto [at,added]=numbers_.try_emplace(context,uint32_t(contexts_.size()));
  if (added) contexts_.push_back(context);
  return at->second;
}

std::optional<bool> AsmFlags::answer(const Context& context, uint32_t flag) {
  const uint8_t stands=context.stands[flag%8];
  if (!stands) {
    if (!(context.known>>flag%8&1)) return {};
    return bool(context.values>>flag%8&1);
  }
  const uint32_t condition=stands/2-1;
  if (!(context.asked>>condition&1)) return {};
  return bool(context.answers>>condition&1)!=bool(stands&1);
}

// A flag made from a forgotten answer keeps it, but says nothing about the value any more.
void AsmFlags::forget(Context& context, uint32_t conditions) {
  for (uint32_t flag=0;flag<8;++flag) {
    const uint8_t stands=context.stands[flag];
    if (!stands || !(conditions>>(stands/2-1)&1)) continue;
    if (const auto known=answer(context,flag)) {
      context.known|=uint8_t(1u<<flag);
      context.values|=uint8_t(uint32_t(*known)<<flag);
    }
    context.stands[flag]=0;
  }
  context.asked&=~conditions;
  context.answers&=~conditions;
}

uint32_t AsmFlags::arriving(uint32_t context, size_t at) {
  Context now=contexts_[context];
  uint32_t keep=live_[at];
  for (const uint8_t stands:now.stands)
    if (stands) keep|=1u<<(stands/2-1);   // the flag's own value
  now.asked&=keep;
  now.answers&=keep;
  context=number(now);
  auto& seen=arrived_[at];
  if (std::ranges::contains(seen,context)) return context;
  if (seen.size()<kContexts) { seen.push_back(context); return context; }
  Context fewer=contexts_[context];
  forget(fewer,~0u);
  fewer.counts={};
  return number(fewer);
}

uint32_t AsmFlags::written(uint32_t context, size_t at) {
  const uint32_t bits=writes_[at], changes=changes_[at];
  if (!bits && !changes && !counters_.writes(at)) return context;
  Context next=contexts_[context];
  uint32_t below=0, above=0;           // the conditions the sum answers no, and yes
  for (const Step& step:steps_[at])
    if (next.asked>>step.from&1 && (next.answers>>step.from&1)==uint32_t(step.above))
      (step.above ? above : below)|=step.mask;
  forget(next,changes);
  next.asked|=below|above;
  next.answers|=above;
  next.asked|=sets_[at].first;
  next.answers|=sets_[at].second;
  next.known&=uint8_t(~bits);
  next.values&=next.known;
  for (uint32_t flag=0;flag<8;++flag)
    if (bits>>flag&1) next.stands[flag]=makes_[at];
  // A counter's value answers every compare of it, and a test of its bits.
  if (counters_.writes(at)) {
    counters_.written(next.counts,at);
    for (size_t i=0;i<conditions_.size();++i) {
      const Condition& c=conditions_[i];
      const auto x=counters_.value(next.counts,c.at,c.bytes);
      if (!x) continue;
      next.asked|=1u<<i;
      next.answers=(next.answers&~(1u<<i))|(uint32_t(c.equal ? *x==c.bound : *x>c.bound)<<i);
    }
  }
  if (const auto flag=counters_.tested(next.counts,at))
    for (uint32_t i=0;i<8;++i)
      if (bits>>i&1) {
        next.known|=uint8_t(1u<<i);
        next.values|=uint8_t(uint32_t(*flag)<<i);
      }
  return number(next);
}

std::optional<bool> AsmFlags::value(uint32_t context, uint32_t flag) const { return answer(contexts_[context],flag); }

uint32_t AsmFlags::fixed(uint32_t context, uint32_t flag, bool value) {
  Context next=contexts_[context];
  const uint8_t stands=next.stands[flag%8];
  if (!stands) {
    next.known|=uint8_t(1u<<flag%8);
    next.values=uint8_t((next.values&~(1u<<flag%8))|(uint32_t(value)<<flag%8));
    return number(next);
  }
  const uint32_t made=stands/2-1;
  const Condition& asked=conditions_[made];
  const bool answer=value!=bool(stands&1);
  for (uint32_t i=0;i<conditions_.size();++i) {
    const Condition& other=conditions_[i];
    // Above a bound is above every lower one, and not above a bound is not above any higher one.
    const bool follows=!asked.equal && !other.equal && other.at==asked.at && other.bytes==asked.bytes &&
        other.sign==asked.sign && (answer ? other.bound<asked.bound : other.bound>asked.bound);
    if (i!=made && !follows) continue;
    next.asked|=1u<<i;
    next.answers=(next.answers&~(1u<<i))|(uint32_t(answer)<<i);
  }
  return number(next);
}
}
