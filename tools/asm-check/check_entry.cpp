#include "check_entry.hpp"
#include <format>

namespace zero {
Result<std::vector<Finding>> check_entry(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  if (!info.second_entry || program.code.empty()) return findings;
  const uint32_t entry=*info.second_entry;
  // The byte each instruction starts at; `used` is where the first entry's code ends, its trailing nops left out.
  uint32_t at=0, used=0;
  const AsmInstruction* first=nullptr;
  for (const auto& in:program.code) {
    if (at>=entry) { if (at==entry) first=&in; break; }
    at+=in.has_tag("Compacted") ? 8 : 16;
    if (in.base!="nop") used=at;
  }
  if (!first || entry%64) {
    findings.push_back({(first ? *first : program.code.front()).line,"entry",AsmLevel::error,std::format(
        "the second entry (offset_to_skip_per_thread_data_load) at byte {} {}",entry,
        entry%64 ? "is not a multiple of 64" : "is not where an instruction starts"),0,{}});
    return findings;
  }
  const uint32_t least=(used+63)/64*64;
  if (least<entry)
    findings.push_back({first->line,"entry",AsmLevel::speed,std::format(
        "the first entry's code ends at byte {}: the second entry could start at byte {}, not {}, {} nops fewer "
        "(offset_to_skip_per_thread_data_load and _entry move with it)",used,least,entry,(entry-least)/16),0,{}});
  return findings;
}
}
