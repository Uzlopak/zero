#include "asm_a0.hpp"
#include "asm_a0_value.hpp"
#include "asm_cfg.hpp"
#include "asm_uses.hpp"
#include <algorithm>

namespace zero {
namespace {
// How often a bound of an instruction's state may move before it is taken to move for good.
constexpr uint32_t kMoves=4;

uint32_t word_of(uint32_t slot) {
  if (slot<kSlotFlag) return slot/2;
  return slot>=kSlotAddress ? kAsmWordAddress+(slot-kSlotAddress)/2 : kAsmWords;
}

// The words that can flow into a0, a0's own among them: each gets a place in the state.
std::vector<int32_t> followed(const std::vector<AsmUse>& uses) {
  std::vector<int32_t> index(kAsmWords,-1);
  int32_t places=0;
  const auto add=[&](uint32_t word) {
    if (word>=kAsmWords || index[word]>=0) return false;
    index[word]=places++;
    return true;
  };
  for (uint32_t w=kAsmWordAddress;w<kAsmWords;++w) add(w);
  for (bool again=true;again;) {
    again=false;
    for (const AsmUse& use:uses) {
      if (std::ranges::none_of(use.writes,[&](uint32_t s) { return word_of(s)<kAsmWords && index[word_of(s)]>=0; }))
        continue;
      for (const AsmRead& read:use.reads)
        for (const uint32_t s:read.slots) {
          const uint32_t word=word_of(s);
          if (word>=kAsmWords) continue;
          again=add(word) || again;
          if (word<kAsmWordAddress) again=add(word^1) || again;   // the other word of its dword
        }
    }
  }
  return index;
}

// The bytes an indirect operand can touch, clamped to the register file.
Result<AsmA0Reach> reach(const AsmInstruction& in, size_t at, uint32_t operand, const AsmWords& words, uint32_t grf) {
  const AsmOperand& o=in.operands[operand];
  const int64_t end=int64_t(grf)*32-1, size=asm_type_bytes(o.type);
  const uint32_t lanes=std::max(in.lanes,1u);
  int64_t first=end, last=0;
  const auto add=[&](uint32_t sub, int64_t from, int64_t to) {
    AsmRange a=words.get(kAsmWordAddress+sub);
    if (a.whole) a={};
    const int64_t lo=std::clamp<int64_t>(a.lo,0,0xFFFF), hi=std::clamp<int64_t>(a.hi,0,0xFFFF);
    first=std::min(first,lo+o.offset+from);
    last=std::max(last,hi+o.offset+to+size-1);
  };
  const bool message=in.base.starts_with("send") || in.base.starts_with("dpas");
  if (!message && o.region.find(',')!=o.region.npos && o.region.find(';')==o.region.npos) {
    // `w,h`: an address for every `w` lanes, from a0.n on.
    const size_t comma=o.region.find(',');
    ZERO_ASSIGN(width,parse_number<uint32_t>(o.region.substr(0,comma),"region"));
    ZERO_ASSIGN(stride,parse_number<uint32_t>(o.region.substr(comma+1),"region"));
    if (!width) return failure("line "+std::to_string(in.line)+": region of width 0");
    for (uint32_t i=0;i<lanes;++i) add(o.sub+i/width,int64_t(i%width)*stride*size,int64_t(i%width)*stride*size);
  } else if (!message) {
    ZERO_ASSIGN(steps,asm_region_elements(o.region,lanes,operand==0));
    add(o.sub,*std::ranges::min_element(steps)*size,*std::ranges::max_element(steps)*size);
  }
  // A message's length is not followed; nothing left inside the file means a bound that does not hold.
  if (message || first>end || last<0) { first=0; last=end; }
  return AsmA0Reach{at,operand,operand==0,uint32_t(std::max<int64_t>(first,0)),uint32_t(std::min(last,end))};
}

bool indirect(const AsmOperand& o) { return o.indirect; }
}

Result<std::vector<AsmA0Reach>> asm_a0_reaches(const AsmProgram& program, uint32_t grf) {
  std::vector<AsmA0Reach> found;
  if (std::ranges::none_of(program.code,[](const AsmInstruction& in) { return std::ranges::any_of(in.operands,indirect); }))
    return found;
  ZERO_ASSIGN(uses,asm_uses(program));
  const auto index=followed(uses);
  const size_t places=size_t(std::ranges::count_if(index,[](int32_t i) { return i>=0; }));
  std::vector<std::vector<AsmRange>> entry(program.code.size());   // empty: not reached yet
  std::vector<uint32_t> moves(program.code.size());
  entry[0].assign(places,AsmRange{});
  std::vector<size_t> work{0};
  while (!work.empty()) {
    const size_t at=work.back();
    work.pop_back();
    const AsmInstruction& in=program.code[at];
    std::vector<AsmRange> state=entry[at];
    const AsmWords words{index,state};
    // A write through a0 leaves anything in what it can reach, of the words that are followed.
    std::vector<AsmA0Reach> over;
    if (!in.operands.empty() && in.operands[0].indirect) {
      std::vector<AsmRange> before=entry[at];
      ZERO_ASSIGN(to,reach(in,at,0,AsmWords{index,before},grf));
      over.push_back(to);
    }
    ZERO_CHECK(asm_range_step(in,uses[at],words));
    for (const AsmA0Reach& to:over)
      for (uint32_t w=to.first/2;w<=to.last/2;++w) AsmWords{index,state}.set(w,AsmRange{});
    for (const size_t next:asm_successors(program,at)) {
      auto& target=entry[next];
      if (target.empty()) { target=state; work.push_back(next); continue; }
      bool grew=false;
      for (size_t k=0;k<places;++k) {
        AsmRange joined=asm_range_join(target[k],state[k]);
        if (joined==target[k]) continue;
        if (moves[next]>=kMoves) {
          if (joined.lo<target[k].lo) joined.lo=-kAsmUnbounded;
          if (joined.hi>target[k].hi) joined.hi=kAsmUnbounded;
        }
        target[k]=joined;
        grew=true;
      }
      if (grew) { ++moves[next]; work.push_back(next); }
    }
  }
  for (size_t at=0;at<program.code.size();++at) {
    const AsmInstruction& in=program.code[at];
    if (entry[at].empty()) continue;
    for (uint32_t o=0;o<in.operands.size();++o) {
      if (!in.operands[o].indirect) continue;
      ZERO_ASSIGN(one,reach(in,at,o,AsmWords{index,entry[at]},grf));
      found.push_back(one);
    }
  }
  return found;
}
}
