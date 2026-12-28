#include "check_pointer.hpp"
#include "asm_access.hpp"
#include <algorithm>
#include <array>
#include <format>

namespace zero {
namespace {
// A float instruction, counted from 1 among the floats, that reads these bytes of a0 and that nothing has waited for.
struct Open { size_t number, line; std::vector<uint32_t> address; };

// Messages, jumps and math: the units and registers they use are not those of the float pipe.
bool apart(std::string_view base) {
  constexpr std::array<std::string_view,7> kOther{"sync","jmpi","goto","join","math","send","sendc"};
  return std::ranges::contains(kOther,base) || base.starts_with("dpas");
}
}

Result<std::vector<Finding>> check_pointer(const AsmProgram& program, const AsmInfo&) {
  std::vector<Finding> findings;
  std::vector<Open> open;
  size_t floats=0;
  // A wait for the k-th last float instruction covers it and all before it.
  const auto cover=[&](uint32_t distance) {
    std::erase_if(open,[&](const Open& o) { return o.number+distance<=floats+1; });
  };
  for (const auto& in:program.code) {
    const auto [unit,distance]=in.wait;
    if (!in.lanes) {
      if (distance && unit!='I') cover(distance);
      continue;
    }
    const bool other=apart(in.base);
    const bool floating=!other && std::ranges::any_of(in.operands,[](const AsmOperand& o) {
      return o.type=="f" || o.type=="hf" || o.type=="bf";
    });
    if (distance && (unit=='A' || unit=='F' || (!unit && floating))) cover(distance);
    if (other) continue;
    auto access=asm_access(in);
    if (!access) return failure("line "+std::to_string(in.line)+": "+access.error().message);
    if (floating) {
      ++floats;
      std::vector<uint32_t> address;
      std::ranges::copy_if(access->reads,std::back_inserter(address),[](uint32_t b) { return b>=kAsmAddress; });
      if (!address.empty()) open.push_back({floats,in.line,std::move(address)});
      continue;
    }
    for (const auto& o:open) {
      const auto moved=std::ranges::find_first_of(access->writes,o.address);
      if (moved==access->writes.end()) continue;
      findings.push_back({in.line,"pointer",AsmLevel::error,std::format("a0.{} changes while line {} may still use it",
          (*moved-kAsmAddress)/2,o.line),o.line,{}});
      break;
    }
  }
  return findings;
}
}
