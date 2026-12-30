#include "check_latency.hpp"
#include "asm_cfg.hpp"
#include "asm_message.hpp"
#include "check_latency_load.hpp"
#include "check_latency_order.hpp"
#include <algorithm>
#include <deque>
#include <format>
#include <limits>
#include <map>

namespace zero {
namespace {
// Local memory answers in about 30 clocks (oneAPI guide, 299-301); not measured here, so a place to look at.
constexpr size_t kLocal=12;

bool local_load(const AsmInstruction& in) {
  const auto message=asm_message(in);
  return message && message->memory==AsmMemory::slm && message->load() && message->response && in.token;
}

// Whether the wait at `at` is for something that takes a while: a global load, a dpas or math. Which message holds a
// token is read off the lines before, back around the end of the file.
bool slow(const AsmProgram& program, size_t at) {
  const size_t size=program.code.size();
  return std::ranges::any_of(program.code[at].result_waits,[&](uint32_t token) {
    for (size_t back=1;back<=size;++back) {
      const auto& in=program.code[(at+size-back)%size];
      if (in.token==token) return in.opcode!="send.slm";
    }
    return false;
  });
}

struct Wait { size_t at=0, work=std::numeric_limits<size_t>::max(); };
// The wait reached with the least work from the load, along ways that stay in loops.
Wait nearest(const AsmProgram& program, const std::vector<bool>& looped, size_t from) {
  const uint32_t token=*program.code[from].token;
  std::vector<size_t> work(program.code.size(),std::numeric_limits<size_t>::max());
  std::deque<std::pair<size_t,size_t>> open;
  const auto go=[&](size_t at, size_t done) {
    for (const size_t next:asm_successors(program,at))
      if (looped[next] && done<work[next]) {
        work[next]=done;
        // Work on a way costs one, everything else nothing: the cheap ways go first.
        if (works(program.code[at])) open.emplace_back(next,done); else open.emplace_front(next,done);
      }
  };
  go(from,0);
  Wait best;
  while (!open.empty()) {
    const auto [at,done]=open.front();
    open.pop_front();
    if (done>work[at] || done>=best.work) continue;
    if (waits_for(program.code[at],token)) { best={at,done}; continue; }
    // A wait for another slow result first: the thread has that to do, so this load was asked for ahead.
    if (slow(program,at)) continue;
    go(at,done+(works(program.code[at]) ? 1 : 0));
  }
  return best;
}
}

Result<std::vector<Finding>> check_latency(const AsmProgram& program, const AsmInfo&) {
  const auto looped=asm_in_loops(program);
  struct Site { size_t last=0, work=0, loads=0; };
  std::vector<Finding> findings;
  size_t near=0, first=0, asked=0;   // local loads waited for soon, the first one and its wait
  for (const bool local:{false,true}) {
    std::map<size_t,Site> sites;   // by the instruction that waits
    for (size_t i=0;i<program.code.size();++i) {
      if (!looped[i] || !(local ? local_load(program.code[i]) : global_load(program.code[i]))) continue;
      const auto wait=nearest(program,looped,i);
      if (wait.work>=(local ? kLocal : kLoadWork)) continue;
      auto& site=sites[wait.at];
      // Of the loads of one wait, the one with the least work behind it is named.
      if (!site.loads || wait.work<=site.work) { site.last=i; site.work=wait.work; }
      ++site.loads;
    }
    for (const auto& [at,site]:sites) {
      // Local loads wait in hundreds of places of an unrolled kernel: one line says how many.
      if (local) {
        const size_t line=program.code[site.last].line;
        if (!near || line<first) first=line, asked=program.code[at].line;
        near+=site.loads;
        continue;
      }
      const auto what=site.loads==1 ? std::string("a load in a loop is") : std::format("{} loads in a loop are",site.loads);
      findings.push_back({program.code[site.last].line,"latency",AsmLevel::speed,
          std::format("{} waited for {} instructions after {} asked for",what,site.work,site.loads==1 ? "it is" : "they are"),
          program.code[at].line,{}});
    }
  }
  if (near)
    findings.push_back({first,"latency",AsmLevel::report,std::format("loads from local memory in loops waited for "
        "within {} instructions: {}, the first here and waited for at line {} (the guide gives one about 30 clocks)",
        kLocal,near,asked),asked,{}});
  ZERO_ASSIGN(order,check_load_order(program));
  findings.insert(findings.end(),order.begin(),order.end());
  std::ranges::sort(findings,{},&Finding::line);
  return findings;
}
}
