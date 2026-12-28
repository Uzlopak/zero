#include "check_unset.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "check_tokens_access.hpp"
#include <algorithm>
#include <array>
#include <format>
#include <set>

namespace zero {
namespace {
constexpr uint32_t kFile=256*kRegisterBytes;
// A bit for each byte of the register file that some way has written; then, for each dword of r0, one for a way on
// which it still holds the header and one for a way on which a one-lane write has replaced it.
constexpr uint32_t kHeader=kFile, kReplaced=kFile+8;
using State=std::bitset<kFile+16>;
constexpr std::array<uint32_t,4> kIds{1,2,6,7};   // group x, the thread id, group y and z

struct Step {
  std::vector<uint32_t> written;                         // bytes
  bool anywhere=false;                                   // a destination nobody can name: indirect, or a length in a register
  std::vector<std::pair<const AsmOperand*,std::vector<uint32_t>>> reads;   // direct register operands
};

bool one_lane(const AsmInstruction& in) { return in.lanes<=1; }
bool message(const AsmInstruction& in) { return in.base=="send" || in.base=="sendc"; }
bool no_operands(const AsmInstruction& in) {
  constexpr std::array<std::string_view,19> kSkipped{"jmpi","goto","join","if","else","endif","while","break","cont","call","calla",
      "ret","brd","brc","halt","switchj","nop","sync","illegal"};
  return std::ranges::contains(kSkipped,in.base);
}

Result<Step> step_of(const AsmInstruction& in) {
  Step step;
  if (no_operands(in) || in.operands.empty()) return step;
  if (message(in) || in.base=="dpas" || in.base=="dpasw") {
    TokenNotes notes;
    ZERO_ASSIGN(access,token_access(in,notes));
    for (const uint32_t u:access.written) for (uint32_t b=u*4;b<u*4+4 && b<kFile;++b) step.written.push_back(b);
    step.anywhere=message(in) && !asm_descriptor(in) && in.operands[0].file==AsmFile::grf;
    return step;
  }
  for (size_t i=0;i<in.operands.size();++i) {
    const auto& operand=in.operands[i];
    if (operand.indirect) { step.anywhere=step.anywhere || i==0; continue; }
    if (operand.file!=AsmFile::grf) continue;
    ZERO_ASSIGN(bytes,asm_operand_bytes(operand,std::max(in.lanes,1u),i==0));
    std::erase_if(bytes,[](uint32_t b) { return b>=kFile; });
    if (i==0) step.written=std::move(bytes);
    else step.reads.emplace_back(&operand,std::move(bytes));
  }
  return step;
}

bool narrow(std::string_view type) { return type=="w" || type=="uw" || type=="b" || type=="ub"; }

// The dword of a name is written and nothing reads it, while its word of the same number is read.
void slips(const AsmProgram& program, const std::vector<Step>& steps, std::vector<Finding>& findings) {
  std::bitset<kFile> read;
  for (const auto& step:steps) for (const auto& [operand,bytes]:step.reads) for (const uint32_t b:bytes) read.set(b);
  for (const auto& in:program.code) {
    TokenNotes notes;
    if (message(in) || in.base=="dpas" || in.base=="dpasw")
      if (const auto access=token_access(in,notes))
        for (const uint32_t u:access->read) for (uint32_t b=u*4;b<u*4+4 && b<kFile;++b) read.set(b);
  }
  for (size_t w=0;w<program.code.size();++w) {
    const auto& write=program.code[w];
    if (!one_lane(write) || steps[w].written.size()!=4 || !write.operands[0].sub) continue;
    if (std::ranges::any_of(steps[w].written,[&](uint32_t b) { return read[b]; })) continue;
    const auto& to=write.operands[0];
    for (size_t at=0;at<program.code.size();++at) {
      if (!one_lane(program.code[at])) continue;
      for (const auto& [from,bytes]:steps[at].reads)
        if (from->reg==to.reg && from->sub==to.sub && narrow(from->type) && !bytes.empty() &&
            !std::ranges::contains(findings,program.code[at].line,&Finding::line))   // already said: nothing writes it
          findings.push_back({program.code[at].line,"unset",AsmLevel::error,std::format(
              "reads r{}.{}:{}, and r{}.{}:{} (line {}) is never read: a :{} subregister counts words, not dwords",
              from->reg,from->sub,from->type,to.reg,to.sub,to.type,write.line,from->type),write.line,{}});
    }
  }
}
}

Result<std::vector<Finding>> check_unset(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Step> steps;
  for (const auto& in:program.code) {
    auto step=step_of(in);
    if (!step) return failure("line "+std::to_string(in.line)+": "+step.error().message);
    steps.push_back(std::move(*step));
  }
  // The thread start fills r0 and r1, and with local ids the registers up to r4.
  State entry;
  for (uint32_t b=0;b<(info.local_ids ? 5u : 2u)*kRegisterBytes;++b) entry.set(b);
  for (const uint32_t id:kIds) entry.set(kHeader+id);
  std::unordered_map<uint64_t,State> states;
  const auto visit=[&](uint64_t at, const State& incoming, const auto& emit) {
    const auto& in=program.code[at];
    const Step& step=steps[at];
    State out=incoming;
    for (const uint32_t b:step.written) out.set(b);
    if (step.anywhere) for (uint32_t b=0;b<kFile;++b) out.set(b);
    const bool every_way=in.predicate.empty() || in.predicate=="W";
    for (const uint32_t id:kIds) {
      if (std::ranges::none_of(step.written,[&](uint32_t b) { return b/4==id; })) continue;
      // A write of more lanes is a copy of the header back into r0.
      const uint32_t gets=one_lane(in) ? kReplaced : kHeader, loses=one_lane(in) ? kHeader : kReplaced;
      out.set(gets+id);
      if (every_way) out.reset(loses+id);
    }
    if (in.has_tag("EOT")) return;
    for (const size_t n:asm_successors(program,at)) emit(n,out);
  };
  if (!program.code.empty()) asm_flow(states,0,entry,visit);

  std::vector<Finding> findings;
  for (size_t at=0;at<program.code.size();++at) {
    const auto& in=program.code[at];
    const auto state=states.find(at);
    if (state==states.end() || !one_lane(in)) continue;
    for (const auto& [from,bytes]:steps[at].reads) {
      if (bytes.empty()) continue;
      if (std::ranges::none_of(bytes,[&](uint32_t b) { return state->second[b]; }))
        findings.push_back({in.line,"unset",AsmLevel::error,std::format("reads {}, which nothing writes",from->text),0,{}});
      else if (std::ranges::any_of(bytes,[&](uint32_t b) {
                 return b<kRegisterBytes && state->second[kHeader+b/4] && state->second[kReplaced+b/4];
               }))
        findings.push_back({in.line,"unset",AsmLevel::error,std::format(
            "reads {}: an id of the header on one way here, what a one-lane write left on another",from->text),0,{}});
    }
  }
  slips(program,steps,findings);
  std::ranges::stable_sort(findings,{},&Finding::line);
  return findings;
}
}
