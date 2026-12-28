#include "check_carry.hpp"
#include <algorithm>

namespace zero {
namespace {
// The instructions behind an addc among which its carry is read.
constexpr size_t kReach=8;

bool into_upper(const AsmInstruction& in) {
  return in.lanes==1 && !in.operands.empty() && in.operands[0].file==AsmFile::grf && in.operands[0].sub;
}
}

Result<std::vector<Finding>> check_carry(const AsmProgram& program, const AsmInfo&) {
  std::vector<Finding> findings;
  size_t recent=0, addc=0;
  for (const auto& in:program.code) {
    const auto say=[&](std::string_view message, size_t other) {
      findings.push_back({in.line,"carry",AsmLevel::error,std::string(message),other,{}});
    };
    if (in.base=="addc" && into_upper(in)) say("addc writes its sum to an element other than .0",0);
    const bool carried=std::ranges::any_of(in.operands,[](const AsmOperand& o) {
      return o.file==AsmFile::acc && !o.reg && (o.type=="ud" || o.type=="d");
    });
    if (recent && carried && (in.base=="add" || in.base=="add3" || in.base=="mov") && into_upper(in))
      say("a carry is read into an element other than .0",addc);
    if (recent) --recent;
    if (in.base=="addc" && in.lanes==1) { recent=kReach; addc=in.line; }
  }
  return findings;
}
}
