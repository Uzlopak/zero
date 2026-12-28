#include "check_fill.hpp"
#include "asm_cfg.hpp"
#include "asm_message.hpp"
#include "check_thread.hpp"
#include <algorithm>
#include <unordered_map>

namespace zero {
namespace {
// Whether exactly one thread has the predicate of `at` true, or exactly one has it false: a scalar `eq` or `ne` of the
// thread number with an immediate. Nothing for every other predicate.
Result<std::optional<bool>> one_thread(const AsmProgram& program, const AsmInfo& info, size_t at) {
  const auto set=asm_guard(program,at);
  if (!set) return std::optional<bool>{};
  const auto& cmp=program.code[*set];
  if (cmp.condition!="(eq)" && cmp.condition!="(ne)") return std::optional<bool>{};
  ZERO_ASSIGN(step,asm_thread_step(program,info,*set,cmp.operands[1]));
  if (!step) return std::optional<bool>{};
  const bool inverted=program.code[at].predicate.find('~')!=std::string_view::npos;
  return std::optional<bool>{(cmp.condition=="(eq)")!=inverted};
}

// The instructions reached from the start, without the way on from `jump` (`cut_next`) or its other ways.
std::vector<bool> reached(const AsmProgram& program, size_t jump, bool cut_next) {
  std::vector<bool> seen(program.code.size());
  std::vector<size_t> work{0};
  seen[0]=true;
  while (!work.empty()) {
    const size_t at=work.back();
    work.pop_back();
    for (const size_t next:asm_successors(program,at)) {
      if (next>=program.code.size() || seen[next] || (at==jump && (next==jump+1)==cut_next)) continue;
      seen[next]=true;
      work.push_back(next);
    }
  }
  return seen;
}
}

Result<std::vector<Finding>> check_fill(const AsmProgram& program, const AsmInfo& info) {
  const auto looped=asm_in_loops(program);
  std::vector<size_t> stores;
  for (size_t i=0;i<program.code.size();++i)
    if (const auto message=asm_message(program.code[i]);looped[i] && message && message->memory==AsmMemory::slm &&
        message->store()) stores.push_back(i);
  const uint32_t items=info.group ? (*info.group)[0]*(*info.group)[1]*(*info.group)[2] : 0;
  if (stores.empty() || (items && items<=info.simd)) return std::vector<Finding>{};   // a group of one thread
  std::unordered_map<size_t,size_t> alone;              // the store, and the line that leaves it to one thread
  for (const size_t store:stores) {
    ZERO_ASSIGN(equal,one_thread(program,info,store));
    if (equal && *equal) alone.emplace(store,program.code[store].line);
  }
  const auto all=reached(program,program.code.size(),false);
  for (size_t j=0;j<program.code.size();++j) {
    const auto& jump=program.code[j];
    if (jump.base!="jmpi" && jump.base!="goto") continue;
    ZERO_ASSIGN(equal,one_thread(program,info,j));
    if (!equal) continue;
    // Predicate true: the one thread takes the jump, so what needs that way is its own.
    const auto without=reached(program,j,!*equal);
    for (const size_t store:stores) if (all[store] && !without[store]) alone.emplace(store,jump.line);
  }
  std::vector<Finding> findings;
  for (const size_t store:stores)
    if (alone.contains(store))
      findings.push_back({program.code[store].line,"fill",AsmLevel::report,
          "only one thread of the group runs this SLM store loop: divide the work among the threads",alone.at(store),{}});
  return findings;
}
}
