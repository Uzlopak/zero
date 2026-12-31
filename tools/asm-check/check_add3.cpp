#include "check_add3.hpp"
#include "asm_cfg.hpp"
#include "asm_uses.hpp"
#include "asm_values.hpp"
#include <algorithm>
#include <format>

namespace zero {
namespace {
// The first byte each lane of a direct register operand takes; empty for every other operand.
Result<std::vector<uint32_t>> lane_bytes(const AsmOperand& o, uint32_t lanes, bool destination) {
  std::vector<uint32_t> bytes;
  if (o.file!=AsmFile::grf || o.indirect) return bytes;
  ZERO_ASSIGN(elements,asm_region_elements(o.region,lanes,destination));
  for (const uint32_t element:elements) bytes.push_back(o.reg*kRegisterBytes+(o.sub+element)*asm_type_bytes(o.type));
  return bytes;
}

bool reads(const AsmUse& use, const std::vector<uint32_t>& slots) {
  return std::ranges::any_of(use.reads,[&](const AsmRead& read) {
    return std::ranges::any_of(read.slots,[&](uint32_t slot) { return std::ranges::binary_search(slots,slot); });
  });
}

bool plain_add(const AsmInstruction& in, const AsmUse& use) {
  return in.base=="add" && !use.predicated && asm_integer_sum(in);
}

// The line that reads the sum of the `add` at `at` next, with nothing in between that changes what it adds.
size_t reader(const AsmProgram& program, const std::vector<AsmUse>& uses, size_t at) {
  std::vector<uint32_t> kept=uses[at].writes;
  for (const AsmRead& read:uses[at].reads) kept.insert(kept.end(),read.slots.begin(),read.slots.end());
  std::ranges::sort(kept);
  for (size_t next=at+1;next<program.code.size() && asm_straight(program,at,next);++next) {
    if (reads(uses[next],uses[at].writes)) return next;
    if (uses[next].unknown || std::ranges::any_of(uses[next].writes,
        [&](uint32_t slot) { return std::ranges::binary_search(kept,slot); })) break;
  }
  return 0;
}
}

Result<std::vector<Finding>> check_add3(const AsmProgram& program, const AsmInfo&) {
  ZERO_ASSIGN(uses,asm_uses(program));
  const auto looped=asm_in_loops(program);
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size();++i) {
    const AsmInstruction& first=program.code[i];
    if (!plain_add(first,uses[i])) continue;
    const size_t j=reader(program,uses,i);
    if (!j) continue;
    const AsmInstruction& second=program.code[j];
    const AsmOperand& sum=first.operands[0];
    const uint32_t size=asm_type_bytes(sum.type);
    if (!plain_add(second,uses[j]) || second.lanes!=first.lanes || second.predicate!=first.predicate ||
        asm_type_bytes(second.operands[0].type)!=size) continue;
    // One source of the second is the sum, lane for lane, and the other is something else.
    ZERO_ASSIGN(made,lane_bytes(sum,first.lanes,true));
    size_t from=0, taking=0;
    for (size_t s=1;s<3;++s) {
      const AsmOperand& o=second.operands[s];
      ZERO_ASSIGN(bytes,asm_operand_bytes(o,second.lanes,false));
      if (!std::ranges::any_of(bytes,[&](uint32_t b) { return std::ranges::binary_search(uses[i].writes,b); })) continue;
      ++taking;
      ZERO_ASSIGN(taken,lane_bytes(o,second.lanes,false));
      if (taken==made && !o.modifier && asm_type_bytes(o.type)==size) from=s;
    }
    if (taking!=1 || !from || asm_result_read(program,uses,i,j)) continue;
    // add3 holds constants of 16 bits; two of them are one constant of an `add`.
    size_t constants=0;
    bool fits=true;
    for (const AsmOperand* o:{&first.operands[1],&first.operands[2],&second.operands[3-from]}) {
      if (o->file!=AsmFile::immediate) continue;
      ++constants;
      const auto value=int32_t(*asm_sum_constant(*o));
      fits=fits && value>=-32768 && value<=65535;
    }
    if (constants>2 || (constants==1 && !fits)) continue;
    std::string message=constants==2
        ? std::format("only line {} reads this sum, and both add a constant: one `add` of the two constants does both",
            second.line)
        : std::format("only line {} reads this sum: one `add3` does both",second.line);
    if (looped[i]) message+=" (in a loop)";
    findings.push_back({first.line,"add3",AsmLevel::report,std::move(message),second.line,{}});
  }
  return findings;
}
}
