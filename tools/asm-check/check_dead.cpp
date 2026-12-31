#include "check_dead.hpp"
#include "asm_a0.hpp"
#include "asm_cfg.hpp"
#include "asm_message.hpp"
#include "asm_uses.hpp"
#include <algorithm>
#include <bitset>

namespace zero {
namespace {
// What is still needed: the low half by lines that run on the lanes that are on, the high half by `(W)` lines, which
// also read the lanes that are off.
using Need=std::bitset<size_t(kSlots)*2>;

// Whether the line does something besides giving registers, flags or accumulators a value. A load does too: it may be
// there to fill the cache, and then its result goes unread on purpose.
bool effect(const AsmInstruction& in) {
  if (asm_branch(in.base) || in.base=="sync" || in.base=="send" || in.base=="sendc") return true;
  return !in.operands.empty() && in.operands[0].indirect;   // it may write any register
}

// `mov a0 0`: Intel's compiler sets every address before a write of some lanes, and the others are looked at too.
bool clears_addresses(const AsmInstruction& in) {
  return in.base=="mov" && in.operands.size()==2 && in.operands[0].file==AsmFile::address &&
      in.operands[1].file==AsmFile::immediate && in.operands[1].text.starts_with("0x0:");
}
}

Result<std::vector<Finding>> check_dead(const AsmProgram& program, const AsmInfo&) {
  ZERO_ASSIGN(uses,asm_uses(program));
  const size_t count=program.code.size();
  std::vector<Need> reads(count), writes(count), kills(count), live(count), waiting(count);
  for (size_t i=0;i<count;++i) {
    const bool whole=program.code[i].predicate.find('W')!=std::string_view::npos;
    const size_t half=whole ? kSlots : 0;
    for (const AsmRead& read:uses[i].reads) {
      // One lane spread over all of them may be one that is off.
      const AsmInstruction& in=program.code[i];
      const bool spread=in.lanes>1 && read.operand<in.operands.size() && (in.operands[read.operand].region=="0;1,0" ||
          in.operands[read.operand].region=="0");
      for (const uint32_t slot:read.slots) reads[i].set((spread ? kSlots : half)+slot);
    }
    for (const uint32_t slot:uses[i].writes) {
      writes[i].set(slot).set(kSlots+slot);
      // A compare of fewer than eight lanes leaves the other bits of its flag byte.
      const bool part=slot>=kSlotFlag && slot<kSlotAcc && !program.code[i].flag.empty() && program.code[i].lanes<8;
      if (uses[i].predicated || part) continue;
      kills[i].set(slot);                        // a line over the lanes that are on leaves the others as they were
      if (whole) kills[i].set(kSlots+slot);
    }
    // A message whose length is in a register may take any of them.
    if (uses[i].unknown && program.code[i].base.starts_with("send"))
      for (uint32_t slot=0;slot<kSlotFlag;++slot) reads[i].set(half+slot);
  }
  ZERO_ASSIGN(reaches,asm_a0_reaches(program,kSlotFlag/32));
  for (const AsmA0Reach& reach:reaches) {
    if (reach.write) continue;
    const size_t half=program.code[reach.at].predicate.find('W')!=std::string_view::npos ? kSlots : 0;
    for (uint32_t byte=reach.first;byte<=reach.last;++byte) reads[reach.at].set(half+byte);
  }
  const auto skips=asm_skips(program);
  const auto after=[&](size_t i) {
    Need out=waiting[i];
    for (const size_t next:asm_successors(program,i)) out|=live[next];
    return out;
  };
  const auto needed=[&](size_t i, const Need& later) {
    return effect(program.code[i]) || writes[i].none() || (writes[i]&later).any();
  };
  // What is still needed before each line. The reads of a line count only when the line is needed itself, so lines that
  // feed only each other never start to count.
  for (bool again=true;again;) {
    again=false;
    for (size_t i=count;i-->0;) {
      const Need later=after(i);
      Need here=(later&~kills[i])|waiting[i];
      if (needed(i,later)) here|=reads[i];
      if (here!=live[i]) { live[i]=here; again=true; }
    }
    // Lanes that wait at the end of a skipped stretch keep their own values through it.
    for (const AsmSkip& skip:skips)
      for (size_t i=skip.first;i<=skip.last;++i)
        if (const Need joined=waiting[i]|live[skip.arrival];joined!=waiting[i]) { waiting[i]=joined; again=true; }
  }
  const auto looped=asm_in_loops(program);
  std::vector<Finding> findings;
  for (size_t i=0;i<count;++i) {
    const AsmInstruction& in=program.code[i];
    const Need later=after(i);
    const auto sent=asm_message(in);
    const bool unread=sent && sent->load() && writes[i].any() && (writes[i]&later).none();
    if (!unread && (needed(i,later) || clears_addresses(in))) continue;
    std::string message=unread ? "nothing reads what this loads"
        : asm_result_read(program,uses,i) ? "only lines that nothing needs read this: drop this line"
                                          : "nothing reads this result: drop this line";
    if (looped[i]) message+=" (in a loop)";
    findings.push_back({in.line,"dead",AsmLevel::report,std::move(message),0,{}});
  }
  return findings;
}
}
