#include "check_contention.hpp"
#include "asm_cfg.hpp"
#include "asm_message.hpp"
#include "check_affine.hpp"
#include "check_reach.hpp"
#include "check_thread.hpp"

namespace zero {
namespace {
constexpr uint32_t kAtomicStore=0x0B, kCompareExchange=0x12;

// The first instruction of the innermost loop that holds `at`.
std::optional<size_t> loop_head(const AsmProgram& program, size_t at) {
  std::optional<size_t> head;
  for (size_t tail=at;tail<program.code.size();++tail)
    for (const size_t next:asm_successors(program,tail))
      if (next<=at && next<=tail && (!head || next>*head)) head=next;
  return head;
}
// Whether the loop computes what the atomic at `at` sends, as an update does; a lock sends constants.
bool computed(const AsmProgram& program, size_t head, size_t at) {
  const auto& data=program.code[at].operands[2];
  if (data.file!=AsmFile::grf) return false;
  const auto message=asm_message(program.code[at]);
  for (size_t k=head;k<at;++k) {
    const auto& in=program.code[k];
    if (in.operands.empty() || in.operands[0].file!=AsmFile::grf) continue;
    if (in.operands[0].reg<data.reg || in.operands[0].reg>=data.reg+message->data) continue;
    if (in.base!="mov" || in.operands.size()!=2 || in.operands[1].file!=AsmFile::immediate) return true;
  }
  return false;
}
bool read_before(const AsmProgram& program, size_t head, size_t at, AsmMemory memory) {
  for (size_t k=head;k<at;++k) {
    const auto message=asm_message(program.code[k]);
    if (message && message->memory==memory && message->load() && message->response) return true;
  }
  return false;
}
}

Result<std::vector<Finding>> check_contention(const AsmProgram& program, const AsmInfo& info) {
  const auto looped=asm_in_loops(program);
  const uint32_t threads=asm_group_threads(info);
  ZERO_ASSIGN(facts,asm_thread_facts(program,info));
  ZERO_ASSIGN(reached,asm_threads_at(program,info,facts));
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    const auto message=asm_message(in);
    if (!message || !message->atomic()) continue;
    if (looped[i] && message->response && (message->code==kCompareExchange || message->code==kAtomicStore)) {
      const auto head=loop_head(program,i);
      if (head && !read_before(program,*head,i,message->memory) && !computed(program,*head,i))
        findings.push_back({in.line,"contention",AsmLevel::report,"an exchange tried every round with no load before it: "
            "if it takes a lock, read the value first and try only when it looks free",0,{}});
    } else if (!looped[i] && message->memory==AsmMemory::ugm && threads>1 && reached[i] &&
        std::ranges::count(*reached[i],true)==threads && !facts.addresses[i].empty() &&
        std::ranges::all_of(facts.addresses[i],[&](const Affine& a) { return !a.step && !a.joined &&
            a==facts.addresses[i][0]; })) {
      findings.push_back({in.line,"contention",AsmLevel::report,
          "every thread of the group updates one global address: add up in the group and update it once",0,{}});
    }
  }
  return findings;
}
}
