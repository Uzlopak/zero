#include "check_waits.hpp"
#include "asm_access.hpp"
#include "asm_cfg.hpp"
#include "check_tokens_access.hpp"
#include <algorithm>
#include <array>
#include <cstdint>
#include <format>

namespace zero {
namespace {
constexpr size_t kReach=11;

struct Issued { AsmAccess access; size_t line, at; };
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

// a0 is left to the pointer rule: the write behind the float pipe, the one case seen to go wrong. Intel's compiler puts
// `{A@1}` on every write of a0 on this chip (hasA0WARHWissue in IGC's SWSB_G4IR.cpp); that is not reported.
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

// The results under way on one way through the code, and how many instructions that way has issued.
struct Way { std::array<Queue,2> queues{Queue{AsmUnit::integer,'I',{}},Queue{AsmUnit::floating,'F',{}}}; size_t at=0; };
struct Hit { std::string_view kind; size_t line, distance; };
using Seen=std::array<size_t,2>;

// One instruction on a way: its waits, then each of the first `seen` results of a queue that it uses without a wait. It then
// takes its own place.
std::vector<Hit> step(Way& way, const AsmInstruction& in, const AsmAccess& access, Seen seen) {
  for (auto& q:way.queues) wait(q,in.wait,access.unit);
  // Messages, dpas, sync and nop take no place in a pipe, but a guarding flag is read like any other.
  const size_t here=way.at+1;
  if (!access.opaque) way.at=here;
  std::vector<Hit> hits;
  for (size_t unit=0;unit<2;++unit) {
    const auto& q=way.queues[unit];
    for (size_t i=q.covered;i<std::min(seen[unit],q.issued.size());++i) {
      const auto& earlier=q.issued[i];
      if (here-earlier.at>kReach) continue;
      const auto kind=hazard(earlier.access,access);
      if (kind.empty() || replaced(q,i,access)) continue;
      hits.push_back({kind,earlier.line,here-earlier.at});
    }
  }
  // A mix of types is counted with the integer instructions.
  if (!access.opaque && access.unit!=AsmUnit::none)
    way.queues[access.unit==AsmUnit::floating].issued.push_back({access,in.line,way.at});
  return hits;
}

struct Jump { size_t line, at; Seen seen; };

// The results of a way that something behind it can still be held for: those within reach that no wait covers yet.
Way recent(const Way& way) {
  Way near;
  near.at=way.at;
  for (size_t unit=0;unit<2;++unit) {
    const auto& q=way.queues[unit];
    size_t from=q.issued.size();
    while (from && way.at-q.issued[from-1].at<kReach) --from;
    near.queues[unit].issued.assign(q.issued.begin()+ptrdiff_t(from),q.issued.end());
    near.queues[unit].covered=q.covered>from ? q.covered-from : 0;
  }
  return near;
}

// On from the target of a taken jump, for as far as a result from before the jump can still be in a pipe.
void follow(const AsmProgram& program, const std::vector<AsmAccess>& uses, Way way, size_t index, const Jump& jump,
    std::vector<Finding>& findings) {
  if (way.at>=jump.at+kReach) return;
  const auto& in=program.code[index];
  for (const auto& hit:step(way,in,uses[index],jump.seen))
    if (std::ranges::none_of(findings,[&](const Finding& f) { return f.line==in.line && f.other==hit.line; }))
      findings.push_back({in.line,"waits",AsmLevel::report,std::format(
          "{} without a wait for line {}, along the jump at line {}: only the jump gives it time",hit.kind,hit.line,jump.line),
          hit.line,{}});
  if (way.queues[0].covered>=jump.seen[0] && way.queues[1].covered>=jump.seen[1]) return;
  auto next=asm_successors(program,index);
  std::ranges::sort(next);
  next.erase(std::ranges::unique(next).begin(),next.end());
  for (const size_t to:next) follow(program,uses,way,to,jump,findings);
}

Result<std::vector<AsmAccess>> accesses(const AsmProgram& program) {
  std::vector<AsmAccess> uses;
  for (const auto& in:program.code) {
    auto parsed=asm_access(in);
    if (!parsed) return failure("line "+std::to_string(in.line)+": "+parsed.error().message);
    ZERO_CHECK(add_sources(in,*parsed));
    without_address(parsed->reads);
    without_address(parsed->writes);
    // A jump is an instruction of the integer pipe and takes a place in its count.
    if (parsed->boundary) parsed->unit=AsmUnit::integer;
    uses.push_back(std::move(*parsed));
  }
  return uses;
}
}

Result<std::vector<Finding>> check_waits(const AsmProgram& program, const AsmInfo&) {
  ZERO_ASSIGN(uses,accesses(program));
  std::vector<Finding> findings;
  // The ways of the taken jumps, followed after the layout order, so that what is an error there stays one.
  struct Taken { Way way; Jump jump; std::vector<size_t> to; };
  std::vector<Taken> taken;
  Way way;
  for (size_t index=0;index<program.code.size();++index) {
    const auto& in=program.code[index];
    for (const auto& hit:step(way,in,uses[index],{SIZE_MAX,SIZE_MAX}))
      findings.push_back({in.line,"waits",AsmLevel::error,
          std::format("{} without a wait for line {}, {} instructions before",hit.kind,hit.line,hit.distance),hit.line,{}});
    if (auto to=asm_targets(program,index);!to.empty()) {
      Way near=recent(way);
      const Seen seen{near.queues[0].issued.size(),near.queues[1].issued.size()};
      taken.push_back({std::move(near),{in.line,way.at,seen},std::move(to)});
    }
    // Nothing runs on from an unpredicated jmpi or from the end of the thread.
    if ((in.base=="jmpi" && in.predicate_flag.empty()) || in.has_tag("EOT"))
      for (auto& q:way.queues) { q.issued.clear(); q.covered=0; }
  }
  for (const auto& jump:taken)
    for (const size_t to:jump.to) follow(program,uses,jump.way,to,jump.jump,findings);
  return findings;
}
}
