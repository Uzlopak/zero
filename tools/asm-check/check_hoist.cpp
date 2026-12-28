#include "check_hoist.hpp"
#include "asm_cfg.hpp"
#include "check_tokens_access.hpp"
#include <algorithm>
#include <array>
#include <format>
#include <map>
#include <set>

namespace zero {
namespace {
using Bytes=std::vector<uint32_t>;   // of the register file, sorted
// What one instruction reads and writes. `any_read`: through a pointer. `any_write`: a place that is not known here.
struct Use { Bytes read, written; bool any_read=false, any_write=false; };

bool overlap(const Bytes& a, const Bytes& b) {
  return std::ranges::any_of(a,[&](uint32_t byte) { return std::ranges::binary_search(b,byte); });
}

Result<Use> use_of(const AsmInstruction& in) {
  Use use;
  const bool send=in.base=="send" || in.base=="sendc";
  if (send || in.base=="dpas" || in.base=="dpasw") {
    TokenNotes notes;
    ZERO_ASSIGN(access,token_access(in,notes));
    for (const uint32_t dword:access.read) for (uint32_t b=0;b<4;++b) use.read.push_back(dword*4+b);
    for (const uint32_t dword:access.written) for (uint32_t b=0;b<4;++b) use.written.push_back(dword*4+b);
    use.any_write=send && !asm_descriptor(in) && !in.operands.empty() && in.operands[0].file==AsmFile::grf;
    return use;
  }
  for (size_t i=0;i<in.operands.size();++i) {
    const auto& o=in.operands[i];
    if (o.indirect) { (i ? use.any_read : use.any_write)=true; continue; }
    ZERO_ASSIGN(bytes,asm_operand_bytes(o,std::max(in.lanes,1u),!i));
    if (!i) use.written=std::move(bytes);
    else {
      Bytes both;
      std::ranges::set_union(use.read,bytes,std::back_inserter(both));
      use.read=std::move(both);
    }
  }
  return use;
}

// Arithmetic that runs in every lane it is given and leaves nothing but its registers.
bool plain(const AsmInstruction& in) {
  constexpr std::array<std::string_view,16> kBases{"mov","add","add3","mul","mad","shl","shr","asr","and","or","xor","not",
      "bfn","bfe","bfi2","math"};
  if (!std::ranges::contains(kBases,in.base) || !in.predicate_flag.empty() || !in.flag.empty() || in.has_tag("AccWrEn") ||
      in.operands.size()<2 || in.operands[0].file!=AsmFile::grf || in.operands[0].indirect) return false;
  return std::ranges::all_of(in.operands,[](const AsmOperand& o) {
    return !o.indirect && (o.file==AsmFile::grf || o.file==AsmFile::immediate);
  });
}

struct Loop { std::set<size_t> body, latches; };

// The natural loops by header: what reaches a backward jump without passing the place it goes to.
std::map<size_t,Loop> loops_of(const std::vector<std::vector<size_t>>& next) {
  std::vector<std::vector<size_t>> before(next.size());
  for (size_t i=0;i<next.size();++i) for (const size_t s:next[i]) if (s<next.size()) before[s].push_back(i);
  std::map<size_t,Loop> loops;
  for (size_t latch=0;latch<next.size();++latch)
    for (const size_t header:next[latch]) {
      if (header>latch) continue;
      std::set<size_t> body{header};
      std::vector<size_t> open{latch};
      while (!open.empty()) {
        const size_t at=open.back();
        open.pop_back();
        if (body.insert(at).second) open.insert(open.end(),before[at].begin(),before[at].end());
      }
      if (header && body.contains(0)) continue;   // the header is not the only way in
      loops[header].body.merge(body);
      loops[header].latches.insert(latch);
    }
  return loops;
}

// Every way round and out passes `at`, and nothing on the way there reads the result of the round before.
bool every_round(const std::vector<std::vector<size_t>>& next, const std::vector<Use>& uses, size_t header, const Loop& loop,
    size_t at) {
  std::set<size_t> seen{at};
  std::vector<size_t> open{header};
  while (!open.empty()) {
    const size_t i=open.back();
    open.pop_back();
    if (!seen.insert(i).second) continue;
    if (loop.latches.contains(i) || uses[i].any_read || overlap(uses[i].read,uses[at].written)) return false;
    for (const size_t s:next[i]) {
      if (!loop.body.contains(s)) return false;
      if (s!=header) open.push_back(s);
    }
  }
  return true;
}

bool fixed(const std::vector<Use>& uses, const Loop& loop, size_t at) {
  return std::ranges::none_of(loop.body,[&](size_t i) {
    return overlap(uses[at].read,uses[i].written) || (i!=at && overlap(uses[at].written,uses[i].written));
  });
}
}

Result<std::vector<Finding>> check_hoist(const AsmProgram& program, const AsmInfo&) {
  std::vector<std::vector<size_t>> next;
  std::vector<Use> uses;
  for (size_t i=0;i<program.code.size();++i) {
    next.push_back(asm_successors(program,i));
    ZERO_ASSIGN(use,use_of(program.code[i]));
    uses.push_back(std::move(use));
  }
  const auto loops=loops_of(next);
  // Each instruction is judged in the smallest loop that holds it.
  std::map<size_t,size_t> home;
  for (const auto& [header,loop]:loops)
    for (const size_t i:loop.body)
      if (!home.contains(i) || loops.at(home[i]).body.size()>loop.body.size()) home[i]=header;
  std::map<size_t,std::vector<size_t>> found;
  for (const auto& [i,header]:home) {
    const auto& loop=loops.at(header);
    if (std::ranges::any_of(loop.body,[&](size_t at) { return uses[at].any_write; })) continue;
    if (plain(program.code[i]) && !uses[i].written.empty() && fixed(uses,loop,i) && every_round(next,uses,header,loop,i))
      found[header].push_back(i);
  }
  std::vector<Finding> findings;
  for (const auto& [header,at]:found) {
    const size_t end=program.code[*loops.at(header).latches.rbegin()].line;
    findings.push_back({program.code[at.front()].line,"hoist",AsmLevel::report,at.size()==1
        ? std::format("computes the same every round of the loop that line {} closes: do it before the loop",end)
        : std::format("{} instructions of the loop that line {} closes compute the same every round, the first here: "
              "do them before it",at.size(),end),end,{}});
  }
  return findings;
}
}
