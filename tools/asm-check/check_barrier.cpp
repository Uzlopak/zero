#include "check_barrier.hpp"
#include "asm_cfg.hpp"
#include "asm_message.hpp"
#include "check_reach.hpp"
#include "check_thread.hpp"
#include <format>

namespace zero {
namespace {
constexpr uint32_t kFence=0x1F;
// A barrier that runs or not by a jump which part of the group takes: the threads at it wait for good.
Result<std::vector<Finding>> part_of_group(const AsmProgram& program, const AsmInfo& info,
    const std::vector<size_t>& barriers) {
  std::vector<Finding> findings;
  ZERO_ASSIGN(split,asm_split_by(program,info));
  for (const size_t barrier:barriers)
    if (split[barrier])
      findings.push_back({program.code[barrier].line,"barrier",AsmLevel::warning,std::format("only part of the group "
          "comes here: the jump of line {} splits its {} threads, and a barrier some skip never opens",
          program.code[*split[barrier]].line,asm_group_threads(info)),program.code[*split[barrier]].line,{}});
  return findings;
}

bool global_fence_before(const AsmProgram& program, size_t barrier) {
  for (size_t k=barrier;;--k) {
    const auto message=asm_message(program.code[k]);
    if (message && message->memory==AsmMemory::ugm && message->code==kFence) return true;
    if (!k || program.code[k].labelled) return false;
  }
}

// Whether something in front of the barrier writes global memory, which the others' load after it may be reading.
bool global_stores_before(const AsmProgram& program, size_t barrier) {
  for (size_t k=0;k<barrier;++k) {
    const auto message=asm_message(program.code[k]);
    if (message && message->memory!=AsmMemory::slm && (message->store() || message->atomic())) return true;
  }
  return false;
}

// The first global load of the straight code behind the wait, before anything of the local memory the barrier guards.
std::optional<size_t> load_behind(const AsmProgram& program, size_t barrier) {
  for (size_t k=barrier+1;k<program.code.size() && asm_straight(program,barrier,k);++k) {
    if (program.code[k].opcode=="sync.bar") break;
    const auto message=asm_message(program.code[k]);
    if (!message) continue;
    if (message->memory==AsmMemory::slm && (message->load() || message->store() || message->atomic())) break;
    if (message->memory==AsmMemory::ugm && message->load() && message->response) return k;
  }
  return {};
}
}

Result<std::vector<Finding>> check_barriers(const AsmProgram& program, const AsmInfo& info) {
  const auto looped=asm_in_loops(program);
  std::vector<Finding> findings;
  std::vector<size_t> barriers;
  for (size_t i=0;i<program.code.size();++i) {
    if (program.code[i].opcode!="sync.bar") continue;
    barriers.push_back(i);
    if (looped[i])
      findings.push_back({program.code[i].line,"barrier",AsmLevel::report,
          "a barrier every round: a larger group makes it dearer, try group sizes",0,{}});
    // After a global fence or store the group may share global data: then the load has to stay behind the wait.
    if (global_fence_before(program,i) || global_stores_before(program,i)) continue;
    if (const auto load=load_behind(program,i))
      findings.push_back({program.code[*load].line,"barrier",AsmLevel::report,"a global load sent only after the barrier "
          "wait: sent before the wait it is under way while the others arrive, if no thread writes what it reads",
          program.code[i].line,{}});
  }
  if (!barriers.empty()) {
    ZERO_ASSIGN(parts,part_of_group(program,info,barriers));
    std::ranges::move(parts,std::back_inserter(findings));
  }
  std::ranges::stable_sort(findings,{},&Finding::line);
  return findings;
}
}
