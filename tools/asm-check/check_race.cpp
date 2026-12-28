#include "check_race.hpp"
#include "asm_cfg.hpp"
#include "asm_message.hpp"
#include "check_affine.hpp"
#include "check_reach.hpp"
#include "check_thread.hpp"
#include <format>
#include <map>
#include <set>

namespace zero {
namespace {
constexpr uint32_t kFence=0x1F;
struct Access {
  size_t at=0;
  bool writes=false, reads=false;
  uint32_t bytes=0;                       // a lane
  std::vector<Affine> lanes;
  std::vector<bool> threads;              // those that get here
};

// What runs without a barrier from `start` on, and what a split barrier lets run beside it: the accesses between the
// signal and the wait in front. Not around a loop: addresses are those of its first round, and a later one may take
// another buffer.
std::vector<bool> interval(const AsmProgram& program, size_t start) {
  std::vector<bool> in(program.code.size());
  std::vector<size_t> open{start};
  while (!open.empty()) {
    const size_t i=open.back();
    open.pop_back();
    if (i>=program.code.size() || in[i] || program.code[i].opcode=="sync.bar") continue;
    in[i]=true;
    for (const size_t next:asm_lane_successors(program,i)) if (next>i) open.push_back(next);
  }
  if (start)
    for (size_t i=start-1;i-->0;) {
      if (program.code[i].opcode=="send.gtwy" || program.code[i].opcode=="sync.bar") break;
      in[i]=true;
    }
  return in;
}

// A write and a read of one byte by two threads, among the accesses of one interval.
void races(const AsmProgram& program, const std::vector<Access>& accesses, const std::vector<bool>& in,
    std::map<size_t,Finding>& findings) {
  struct Writers { size_t at=0; std::set<uint32_t> threads; };
  std::map<std::pair<uint64_t,int64_t>,Writers> written;
  for (const Access& access:accesses) {
    if (!access.writes || !in[access.at]) continue;
    for (uint32_t thread=0;thread<access.threads.size();++thread) {
      if (!access.threads[thread]) continue;
      for (const Affine& lane:access.lanes)
        for (uint32_t byte=0;byte<access.bytes;++byte) {
          auto& writers=written[{lane.sym,lane.constant+lane.step*thread+byte}];
          writers.at=access.at;
          writers.threads.insert(thread);
        }
    }
  }
  for (const Access& access:accesses) {
    if (!access.reads || !in[access.at] || findings.contains(access.at)) continue;
    for (uint32_t thread=0;thread<access.threads.size() && !findings.contains(access.at);++thread) {
      if (!access.threads[thread]) continue;
      for (const Affine& lane:access.lanes)
        for (uint32_t byte=0;byte<access.bytes;++byte) {
          const auto found=written.find({lane.sym,lane.constant+lane.step*thread+byte});
          // Where the reader writes the byte too, all write it alike, as far as one can tell.
          if (found==written.end() || found->second.threads.contains(thread)) continue;
          const auto& in_line=program.code[access.at];
          findings.try_emplace(access.at,Finding{in_line.line,"race",AsmLevel::warning,std::format("thread {} reads local "
              "memory that line {} writes for thread {}, with no barrier between",thread,
              program.code[found->second.at].line,*found->second.threads.begin()),program.code[found->second.at].line,{}});
        }
    }
  }
}
}

Result<std::vector<Finding>> check_race(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> result;
  const uint32_t threads=asm_group_threads(info);
  if (threads<2) return result;
  ZERO_ASSIGN(facts,asm_thread_facts(program,info));
  ZERO_ASSIGN(reached,asm_threads_at(program,info,facts));
  auto& addresses=facts.addresses;
  std::vector<Access> accesses;
  for (size_t i=0;i<program.code.size();++i) {
    const auto message=asm_message(program.code[i]);
    if (!message || message->memory!=AsmMemory::slm || message->code==kFence || addresses[i].empty() || !reached[i])
      continue;
    if (std::ranges::any_of(addresses[i],&Affine::joined)) continue;
    accesses.push_back({i,message->store() || message->atomic(),message->load() && message->response,
        message->element_bytes*message->count,std::move(addresses[i]),std::move(*reached[i])});
  }
  std::map<size_t,Finding> findings;
  races(program,accesses,interval(program,0),findings);
  for (size_t i=0;i<program.code.size();++i)
    if (program.code[i].opcode=="sync.bar") races(program,accesses,interval(program,i+1),findings);
  for (auto& [at,finding]:findings) result.push_back(std::move(finding));
  return result;
}
}
