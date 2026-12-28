#include "check_code.hpp"
#include "asm_cfg.hpp"
#include "asm_lanes_value.hpp"
#include <algorithm>
#include <array>
#include <format>
#include <unordered_set>

namespace zero {
namespace {
constexpr size_t kShort=3, kLong=16;

// Whether a predicate turns lanes of this instruction off; a `sel` picks by it instead.
bool guarded(const AsmInstruction& in) {
  return !in.predicate_flag.empty() && in.lanes>1 && in.base!="sel" && in.base!="jmpi" && in.base!="goto" && in.base!="join";
}

// Whether a jump on the same flag stands in front of `at`, with no label between.
bool jumped(const AsmProgram& program, size_t at) {
  for (size_t k=at;k>0 && !program.code[k].labelled;--k)
    if (const auto& in=program.code[k-1];(in.base=="jmpi" || in.base=="goto") &&
        in.predicate_flag==program.code[at].predicate_flag) return true;
  return false;
}

bool predicable(const AsmInstruction& in, std::string_view flag) {
  constexpr std::array<std::string_view,13> kNot{"send","sendc","dpas","dpasw","sync","jmpi","goto","join","if","else",
      "endif","while","break"};
  return !std::ranges::contains(kNot,in.base) && in.predicate_flag.empty() && !in.labelled && in.flag!=flag;
}

bool logic(const AsmInstruction& in) {
  return (in.base=="and" || in.base=="or" || in.base=="xor") && in.operands.size()==3 && in.predicate_flag.empty() &&
      in.operands[0].file==AsmFile::grf && !in.operands[0].indirect && in.operands[0].type!="f";
}
// Whether the two share a byte; an indirect operand may reach anything.
Result<bool> overlaps(const AsmInstruction& in, size_t operand, const std::vector<uint32_t>& bytes) {
  const auto& o=in.operands[operand];
  if (o.indirect) return true;
  if (o.file!=AsmFile::grf) return false;
  ZERO_ASSIGN(mine,asm_operand_bytes(o,in.lanes ? in.lanes : 1,!operand));
  return std::ranges::any_of(mine,[&](uint32_t byte) { return std::ranges::binary_search(bytes,byte); });
}
// The next instruction that touches the result of `at`, in the same straight stretch and with the sources of `at`
// unchanged up to it, so that the two could be one.
Result<std::optional<size_t>> next_use(const AsmProgram& program, size_t at) {
  const auto& first=program.code[at];
  ZERO_ASSIGN(result,asm_operand_bytes(first.operands[0],first.lanes,true));
  for (size_t j=at+1;j<program.code.size();++j) {
    const auto& in=program.code[j];
    constexpr std::array<std::string_view,11> kEnds{"send","sendc","dpas","dpasw","jmpi","goto","join","if","else",
        "endif","while"};
    if (in.labelled || std::ranges::contains(kEnds,in.base)) break;
    for (size_t i=0;i<in.operands.size();++i) {
      ZERO_ASSIGN(touches,overlaps(in,i,result));
      if (touches) return std::optional{j};
    }
    if (in.operands.empty()) continue;
    for (size_t source=1;source<first.operands.size();++source) {
      if (first.operands[source].file!=AsmFile::grf) continue;
      ZERO_ASSIGN(read,asm_operand_bytes(first.operands[source],first.lanes,false));
      ZERO_ASSIGN(changes,overlaps(in,0,read));
      if (changes) return std::optional<size_t>{};
    }
  }
  return std::optional<size_t>{};
}
}

Result<std::vector<Finding>> check_jumps(const AsmProgram& program, const AsmInfo&) {
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if ((in.base!="jmpi" && in.base!="goto") || in.predicate_flag.empty() || in.operands.empty()) continue;
    const auto found=program.labels.find(in.operands[0].text);
    if (found==program.labels.end() || found->second<=i+1 || found->second-i-1>kShort) continue;
    bool all=true;
    for (size_t k=i+1;k<found->second;++k) all=all && predicable(program.code[k],in.predicate_flag);
    if (all)
      findings.push_back({in.line,"jumps",AsmLevel::speed,
          std::format("a jump over {} instruction(s): predicate them instead",found->second-i-1),0,{}});
  }
  return findings;
}

Result<std::vector<Finding>> check_bfn(const AsmProgram& program, const AsmInfo&) {
  std::vector<Finding> findings;
  std::unordered_set<size_t> spoken;          // in a pair already
  for (size_t i=0;i<program.code.size();++i) {
    const auto& first=program.code[i];
    if (spoken.contains(i) || !logic(first) || !first.flag.empty()) continue;
    ZERO_ASSIGN(use,next_use(program,i));
    if (!use) continue;
    const auto& second=program.code[*use];
    if (!logic(second) || first.lanes!=second.lanes || first.operands[0].text!=second.operands[0].text) continue;
    const auto& to=first.operands[0];
    const auto reads=[&](const AsmOperand& o) { return o.file==AsmFile::grf && !o.indirect && o.reg==to.reg && o.sub==to.sub; };
    if (reads(second.operands[1])==reads(second.operands[2])) continue;
    const auto& other=second.operands[reads(second.operands[1]) ? 2 : 1];
    // `bfn` takes two immediates of 16 bits at most, as its first and third source.
    size_t immediates=0;
    bool fits=true;
    for (const auto* source:{&first.operands[1],&first.operands[2],&other}) {
      if (source->file!=AsmFile::immediate) continue;
      ++immediates;
      ZERO_ASSIGN(value,asm_lane_source(*source,{},1,4));
      fits=fits && value.constant && *value.constant>=-32768 && *value.constant<=0xFFFF;
    }
    if (!fits || immediates>2) continue;
    findings.push_back({second.line,"bfn",AsmLevel::speed,
        std::format("with line {}, two logic instructions that one bfn does",first.line),first.line,{}});
    spoken.insert(*use);
  }
  return findings;
}

Result<std::vector<Finding>> check_math(const AsmProgram& program, const AsmInfo&) {
  const auto looped=asm_in_loops(program);
  // The registers any instruction of any loop writes.
  std::unordered_set<uint32_t> written;
  bool anywhere=false;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if (!looped[i] || in.operands.empty()) continue;
    const auto& to=in.operands[0];
    anywhere=anywhere || to.indirect;
    if (to.file!=AsmFile::grf || to.indirect) continue;
    if (in.base.starts_with("send") || in.base=="dpas" || in.base=="dpasw") {
      for (uint32_t r=to.reg;r<to.reg+32;++r) written.insert(r);
      continue;
    }
    ZERO_ASSIGN(bytes,asm_operand_bytes(to,in.lanes ? in.lanes : 1,true));
    for (const uint32_t byte:bytes) written.insert(byte/kRegisterBytes);
  }
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size() && !anywhere;++i) {
    const auto& in=program.code[i];
    if (!looped[i] || in.base!="math" || !in.predicate_flag.empty() || in.operands.size()<2) continue;
    const bool same=std::ranges::all_of(in.operands.begin()+1,in.operands.end(),[&](const AsmOperand& o) {
      return o.file==AsmFile::immediate || (o.file==AsmFile::grf && !o.indirect && !written.contains(o.reg));
    });
    if (same)
      findings.push_back({in.line,"math",AsmLevel::speed,
          "extended math with the same result every round: compute it before the loop",0,{}});
  }
  return findings;
}

Result<std::vector<Finding>> check_indirect(const AsmProgram& program, const AsmInfo&) {
  const auto looped=asm_in_loops(program);
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size();++i)
    if (looped[i] && std::ranges::any_of(program.code[i].operands,&AsmOperand::indirect))
      findings.push_back({program.code[i].line,"indirect",AsmLevel::report,
          "indirect register access in a loop: unroll if the index can be known",0,{}});
  return findings;
}

Result<std::vector<Finding>> check_skip(const AsmProgram& program, const AsmInfo&) {
  const auto& code=program.code;
  std::vector<Finding> findings;
  for (size_t i=0;i<code.size();) {
    size_t end=i;
    while (end<code.size() && guarded(code[end]) && code[end].predicate==code[i].predicate &&
        (end==i || (!code[end].labelled && code[end-1].flag!=code[i].predicate_flag))) ++end;
    if (end-i>=kLong && !jumped(program,i))
      findings.push_back({code[i].line,"skip",AsmLevel::report,
          std::format("{} instructions in a row under {}: a jump over them saves them when no lane needs them",end-i,
              code[i].predicate_flag),0,{}});
    i=std::max(end,i+1);
  }
  return findings;
}
}
