#include "check_lines.hpp"
#include "asm_message.hpp"
#include "check_affine.hpp"
#include "check_reach.hpp"
#include "check_thread.hpp"
#include <format>
#include <map>

namespace zero {
namespace {
constexpr int64_t kLineBytes=64;
}

Result<std::vector<Finding>> check_lines(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  const uint32_t threads=asm_group_threads(info);
  if (threads<2) return findings;
  ZERO_ASSIGN(facts,asm_thread_facts(program,info));
  ZERO_ASSIGN(reached,asm_threads_at(program,info,facts));
  // Every byte of global memory the stores write, by the base it lies behind, and who writes it.
  struct Byte { uint32_t thread=0; size_t at=0; bool moving=false; };
  std::map<std::pair<uint64_t,int64_t>,Byte> bytes;
  for (size_t i=0;i<program.code.size();++i) {
    const auto message=asm_message(program.code[i]);
    if (!message || message->memory!=AsmMemory::ugm || !message->store() || !reached[i]) continue;
    for (const Affine& lane:facts.addresses[i])
      for (uint32_t thread=0;thread<threads;++thread) {
        if (!(*reached[i])[thread] || lane.joined) continue;
        for (uint32_t b=0;b<message->element_bytes*message->count;++b)
          bytes.try_emplace({lane.sym,lane.constant+lane.step*thread+b},Byte{thread,i,lane.step!=0});
      }
  }
  // A line with bytes of two threads and bytes of none or of both halves.
  for (auto at=bytes.begin();at!=bytes.end();) {
    const auto [base,first]=at->first;
    const int64_t line=(first>=0 ? first : first-kLineBytes+1)/kLineBytes;
    const Byte one=at->second;
    std::optional<Byte> other;
    for (;at!=bytes.end() && at->first.first==base && at->first.second<(line+1)*kLineBytes;++at)
      if (at->second.thread!=one.thread && !other) other=at->second;
    if (!other || !one.moving || !other->moving) continue;
    findings.push_back({program.code[other->at].line,"lines",AsmLevel::report,std::format("threads {} and {} write parts "
        "of one 64-byte line (its base taken to be at a line): whole lines a thread",one.thread,other->thread),
        program.code[one.at].line,{}});
    return findings;
  }
  return findings;
}

Result<std::vector<Finding>> check_align(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  const uint32_t threads=std::max(asm_group_threads(info),1u);
  ZERO_ASSIGN(facts,asm_thread_facts(program,info));
  ZERO_ASSIGN(reached,asm_threads_at(program,info,facts));
  for (size_t i=0;i<program.code.size();++i) {
    const auto message=asm_message(program.code[i]);
    if (!message || !message->transposed || !(message->load() || message->store()) || facts.addresses[i].empty()) continue;
    const Affine& address=facts.addresses[i][0];
    if (address.joined) continue;
    const uint32_t size=message->element_bytes*message->count;
    const auto off=[&](int64_t unit) {
      // Only the threads that run the message count; all of them where who runs it cannot be told.
      for (uint32_t thread=0;thread<threads;++thread) {
        if (reached[i] && thread<reached[i]->size() && !(*reached[i])[thread]) continue;
        if (const int64_t rest=(address.constant+address.step*thread)%unit) return rest<0 ? rest+unit : rest;
      }
      return int64_t{0};
    };
    if (const int64_t rest=off(message->element_bytes))
      findings.push_back({program.code[i].line,"align",address.sym ? AsmLevel::report : AsmLevel::warning,std::format(
          "a block of {}-byte elements at an address {} past a multiple of {}{}",message->element_bytes,rest,
          message->element_bytes,address.sym ? " (the rest of the address taken to be aligned)" : ""),0,{}});
    else if (message->memory==AsmMemory::ugm && size>=kLineBytes && off(kLineBytes))
      findings.push_back({program.code[i].line,"align",AsmLevel::report,std::format("a block of {} bytes starting {} into "
          "a 64-byte line{}: it touches one line more",size,off(kLineBytes),
          address.sym ? " (the rest of the address taken to be at one)" : ""),0,{}});
  }
  return findings;
}
}
