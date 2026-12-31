#include "check_twice.hpp"
#include "asm_uses.hpp"
#include "asm_values.hpp"
#include "check_tokens_access.hpp"
#include <algorithm>
#include <array>
#include <format>
#include <map>

namespace zero {
namespace {
// Arithmetic whose value comes from its sources alone. A `mov` is left out: it is how one value gets into two places.
bool pure(const AsmInstruction& in) {
  constexpr std::array<std::string_view,27> kBases{"add","add3","mul","mad","shl","shr","asr","rol","ror","and","or","xor",
      "not","bfn","bfe","bfi1","bfi2","bfrev","cbit","fbl","lzd","math","frc","rndd","rnde","rndu","rndz"};
  if (!std::ranges::contains(kBases,in.base) || !in.predicate_flag.empty() || !in.flag.empty() || in.has_tag("AccWrEn") ||
      in.operands.size()<2) return false;
  if (in.operands[0].file!=AsmFile::grf || in.operands[0].indirect) return false;
  return std::all_of(in.operands.begin()+1,in.operands.end(),[](const AsmOperand& o) {
    return !o.indirect && (o.file==AsmFile::grf || o.file==AsmFile::immediate);
  });
}

// The `M8` of `(8|M8)`: which bits of the execution mask the lanes take.
std::string_view mask_offset(std::string_view text) {
  const size_t from=text.find("|M");
  if (from==std::string_view::npos) return {};
  return text.substr(from,text.find(')',from)-from);
}

// The bytes that some line reads and writes again: a counter or a pointer that moves on.
std::vector<bool> stepped(const std::vector<AsmUse>& uses) {
  std::vector<bool> out(kSlots,false);
  for (const AsmUse& use:uses)
    for (const AsmRead& read:use.reads)
      for (const uint32_t slot:read.slots)
        if (std::ranges::binary_search(use.writes,slot)) out[slot]=true;
  return out;
}

struct Made {
  size_t line=0;
  uint32_t reg=0;
  std::vector<uint32_t> slots, versions;   // where the value went, and how often each byte had been written then
};
}

Result<std::vector<Finding>> check_twice(const AsmProgram& program, const AsmInfo&) {
  ZERO_ASSIGN(uses,asm_uses(program));
  std::vector<Finding> findings;
  std::vector<uint32_t> written(kSlots,0);
  const auto moving=stepped(uses);
  const auto moves=[&](const std::vector<uint32_t>& slots) {
    return std::ranges::any_of(slots,[&](uint32_t slot) { return moving[slot]; });
  };
  std::map<std::string,Made> held;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    const auto& use=uses[i];
    if (in.labelled) held.clear();
    std::string key;
    if (pure(in) && !use.unknown && !use.writes.empty()) {
      key=asm_shape(in)+std::string(mask_offset(in.text));
      for (const AsmRead& read:use.reads) {
        key+=std::format("|{}",read.operand);
        for (const uint32_t slot:read.slots) key+=std::format(",{}.{}",slot,written[slot]);
      }
      if (const auto found=held.find(key); found!=held.end()) {
        const Made& made=found->second;
        const bool kept=std::ranges::equal(made.slots,made.versions,{},[&](uint32_t slot) { return written[slot]; });
        // Into another register a `mov` would cost what the line does, except for `math`: it saves only where the
        // reader can take the first one, and that needs two registers that stay as they are.
        const bool same=made.slots==use.writes;
        if (kept && (same || in.base=="math" || (!moves(made.slots) && !moves(use.writes))))
          findings.push_back({in.line,"twice",AsmLevel::report,same
              ? std::format("line {} computed this into r{}, which still holds it: drop this line",made.line,made.reg)
              : std::format("line {} computed this, and r{} still holds it: read it from there",made.line,made.reg),
              made.line,{}});
      }
    }
    // A write to a place that is not known may reach any register. A read through `a0` writes nothing of the kind.
    const bool send=in.base=="send" || in.base=="sendc";
    if ((!in.operands.empty() && in.operands[0].indirect) || (send && !asm_descriptor(in))) held.clear();
    for (const uint32_t slot:use.writes) ++written[slot];
    if (!key.empty()) {
      Made made{in.line,in.operands[0].reg,use.writes,{}};
      for (const uint32_t slot:use.writes) made.versions.push_back(written[slot]);
      held[key]=std::move(made);
    }
    if (asm_branch(in.base)) held.clear();
  }
  return findings;
}
}
