#include "check_waits.hpp"
#include "asm_access.hpp"
#include "check_tokens_access.hpp"
#include <algorithm>
#include <array>
#include <format>

namespace zero {
namespace {
constexpr size_t kReach=11;

struct Issued { AsmAccess access; size_t line, at, index; };
// The instructions of one unit since the code last could not be run into; the first `covered` of them have been waited for.
struct Queue { AsmUnit unit; char name; std::vector<Issued> issued; size_t covered=0; };

// What a message or a `dpas` sends, as bytes. asm_access leaves them out, as they take no place in a pipe.
Status add_sources(const AsmInstruction& in, AsmAccess& access) {
  if (!in.base.starts_with("send") && !in.base.starts_with("dpas")) return {};
  TokenNotes notes;
  ZERO_ASSIGN(sent,token_access(in,notes));
  for (const uint32_t dword:sent.read)
    for (uint32_t byte=0;byte<4;++byte) access.reads.push_back(dword*4+byte);
  std::ranges::sort(access.reads);
  const auto twice=std::ranges::unique(access.reads);
  access.reads.erase(twice.begin(),twice.end());
  return {};
}

std::vector<uint32_t> shared(const std::vector<uint32_t>& a, const std::vector<uint32_t>& b) {
  std::vector<uint32_t> both;
  std::ranges::set_intersection(a,b,std::back_inserter(both));
  return both;
}

void wait(Queue& q, AsmWait wait, AsmUnit own) {
  const auto [unit,distance]=wait;
  if (!distance || q.issued.size()<distance) return;
  if (unit==q.name || unit=='A' || (!unit && (own==q.unit || own==AsmUnit::none)))
    q.covered=std::max(q.covered,q.issued.size()-distance+1);
}

// A read of a written flag needs no wait from any pipe: Intel's compiler tracks only general registers there (`Only need track
// GRF`, visa/LocalScheduler/SWSB_G4IR.cpp). An accumulator is taken to need one across pipes, as IGA's SWSBSetter.cpp has it.
std::string_view hazard(const AsmAccess& earlier, const AsmAccess& later) {
  const auto used=shared(earlier.writes,later.reads);
  if (!used.empty() && (used.front()<kAsmFlag || (earlier.unit!=later.unit && used.back()>=kAsmAccumulator)))
    return "read after write";
  if (earlier.unit==later.unit) return {};
  // A write of the flag that guards the instruction cannot come first: the instruction is held back for its predicate.
  auto both=shared(earlier.writes,later.writes);
  std::erase_if(both,[&](uint32_t b) { return std::ranges::binary_search(later.guard,b); });
  if (!both.empty()) return "write after write";
  if (later.unit!=AsmUnit::none && (!shared(earlier.reads,later.writes).empty() || !shared(earlier.guard,later.writes).empty()))
    return "write after read";
  return {};
}

// The hardware tracks a0 itself below Xe2; only an a0 write behind the float pipe needs a wait (hasA0WARHWissue in IGC's
// SWSB_G4IR.cpp), which is the pointer rule.
void without_address(std::vector<uint32_t>& bytes) {
  std::erase_if(bytes,[](uint32_t b) { return b>=kAsmAddress; });
}

// What the line reads of an earlier result was written anew in between, so the later write is the one to wait for.
bool replaced(const Queue& q, size_t i, const AsmAccess& access) {
  const auto used=shared(q.issued[i].access.writes,access.reads);
  return !used.empty() && std::any_of(q.issued.begin()+ptrdiff_t(i)+1,q.issued.end(),[&](const Issued& later) {
    return std::ranges::includes(later.access.writes,used);
  });
}
}

Result<std::vector<Finding>> check_waits(const AsmProgram& program, const AsmInfo&) {
  std::vector<Finding> findings;
  std::array<Queue,2> queues{Queue{AsmUnit::integer,'I',{}},Queue{AsmUnit::floating,'F',{}}};
  size_t at=0;
  for (size_t index=0;index<program.code.size();++index) {
    const auto& in=program.code[index];
    auto parsed=asm_access(in);
    if (!parsed) return failure("line "+std::to_string(in.line)+": "+parsed.error().message);
    ZERO_CHECK(add_sources(in,*parsed));
    without_address(parsed->reads);
    without_address(parsed->writes);
    // A jump is an instruction of the integer pipe and takes a place in its count.
    if (parsed->boundary) parsed->unit=AsmUnit::integer;
    const auto& access=*parsed;
    for (auto& q:queues) wait(q,in.wait,access.unit);
    // Messages, dpas, sync and nop take no place in a pipe, but a guarding flag is read like any other.
    const size_t here=at+1;
    if (!access.opaque) at=here;
    for (const auto& q:queues)
      for (size_t i=q.covered;i<q.issued.size();++i) {
        const auto& earlier=q.issued[i];
        if (here-earlier.at>kReach) continue;
        const auto kind=hazard(earlier.access,access);
        if (kind.empty() || replaced(q,i,access)) continue;
        findings.push_back({in.line,"waits",AsmLevel::error,
            std::format("{} without a wait for line {}, {} instructions before",kind,earlier.line,here-earlier.at),earlier.line,{}});
      }
    // A mix of types is counted with the integer instructions.
    if (!access.opaque && access.unit!=AsmUnit::none)
      queues[access.unit==AsmUnit::floating].issued.push_back({std::move(*parsed),in.line,at,index});
    // Nothing runs on from an unpredicated jmpi or from the end of the thread.
    if ((in.base=="jmpi" && in.predicate_flag.empty()) || in.has_tag("EOT"))
      for (auto& q:queues) { q.issued.clear(); q.covered=0; }
  }
  return findings;
}
}
