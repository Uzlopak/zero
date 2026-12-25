#include "ze/asm_waits.hpp"
#include <algorithm>
#include <array>

namespace zero {
namespace {
constexpr size_t kReach=11;

struct Issued { AsmLine line; size_t number, at; };
// The instructions of one unit since the last boundary; the first `covered` of them have been waited for.
struct Queue { AsmUnit unit; char name; std::vector<Issued> issued; size_t covered=0; };

std::vector<uint32_t> shared(const std::vector<uint32_t>& a, const std::vector<uint32_t>& b) {
  std::vector<uint32_t> both;
  std::ranges::set_intersection(a,b,std::back_inserter(both));
  return both;
}

void wait(Queue& q, const AsmLine& line) {
  const auto [unit,distance]=line.wait;
  if (!distance || q.issued.size()<distance) return;
  if (unit==q.name || unit=='A' || (!unit && (line.unit==q.unit || line.unit==AsmUnit::none)))
    q.covered=std::max(q.covered,q.issued.size()-distance+1);
}

std::string_view hazard(const AsmLine& earlier, const AsmLine& line) {
  if (!shared(earlier.writes,line.reads).empty()) return "read after write";
  if (earlier.unit==line.unit) return {};
  if (!shared(earlier.writes,line.writes).empty()) return "write after write";
  if (line.unit!=AsmUnit::none && !shared(earlier.reads,line.writes).empty()) return "write after read";
  return {};
}

// What the line reads of an earlier result was written anew in between, so the later write is the one to wait for.
bool replaced(const Queue& q, size_t i, const AsmLine& line) {
  const auto used=shared(q.issued[i].line.writes,line.reads);
  return !used.empty() && std::any_of(q.issued.begin()+ptrdiff_t(i)+1,q.issued.end(),[&](const Issued& later) {
    return std::ranges::includes(later.line.writes,used);
  });
}
}

Result<std::vector<MissingWait>> find_missing_waits(std::string_view assembly) {
  std::vector<MissingWait> missing;
  std::array<Queue,2> queues{Queue{AsmUnit::integer,'I',{}},Queue{AsmUnit::floating,'F',{}}};
  size_t at=0;
  for (size_t number=1;!assembly.empty();++number) {
    const size_t end=std::min(assembly.find('\n'),assembly.size());
    auto parsed=parse_asm_line(assembly.substr(0,end));
    assembly.remove_prefix(std::min(end+1,assembly.size()));
    if (!parsed) return failure("line "+std::to_string(number)+": "+parsed.error().message);
    const auto& line=*parsed;
    if (line.kind==AsmKind::boundary) for (auto& q:queues) { q.issued.clear(); q.covered=0; }
    if (line.kind==AsmKind::blank || line.kind==AsmKind::boundary) continue;
    for (auto& q:queues) wait(q,line);
    if (line.kind==AsmKind::opaque) continue;
    ++at;
    for (const auto& q:queues)
      for (size_t i=q.covered;i<q.issued.size();++i) {
        const auto& earlier=q.issued[i];
        if (at-earlier.at>kReach) continue;
        const auto kind=hazard(earlier.line,line);
        if (!kind.empty() && !replaced(q,i,line)) missing.push_back({number,earlier.number,uint32_t(at-earlier.at),kind});
      }
    // A mix of types is counted with the integer instructions.
    if (line.unit!=AsmUnit::none) queues[line.unit==AsmUnit::floating].issued.push_back({std::move(*parsed),number,at});
  }
  return missing;
}
}
