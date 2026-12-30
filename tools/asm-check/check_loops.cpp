#include "check_loops.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "asm_lanes_value.hpp"
#include "asm_message.hpp"
#include "asm_uniform.hpp"
#include "asm_units.hpp"
#include "asm_uses.hpp"
#include <algorithm>
#include <array>
#include <format>
#include <unordered_set>

namespace zero {
namespace {
// Instructions a round, besides the counting and the jump, below which unrolling is worth trying.
constexpr size_t kSmall=4;
constexpr int64_t kPage=4096;

// The registers that go into the address of some global message, through any arithmetic.
std::unordered_set<uint32_t> addresses(const AsmProgram& program) {
  std::unordered_set<uint32_t> found;
  for (const auto& in:program.code)
    if (const auto message=asm_message(in);message && message->memory==AsmMemory::ugm && in.operands[1].file==AsmFile::grf)
      for (uint32_t r=0;r<message->payload;++r) found.insert(in.operands[1].reg+r);
  for (size_t before=0;before!=found.size();) {
    before=found.size();
    for (const auto& in:program.code) {
      if (in.base.starts_with("send") || in.operands.empty() || in.operands[0].file!=AsmFile::grf ||
          !found.contains(in.operands[0].reg)) continue;
      for (size_t i=1;i<in.operands.size();++i)
        if (in.operands[i].file==AsmFile::grf) found.insert(in.operands[i].reg);
    }
  }
  return found;
}

bool advance(const AsmInstruction& in) {
  return (in.base=="add" || in.base=="addc") && in.operands.size()==3 && in.operands[0].file==AsmFile::grf &&
      in.operands[1].file==AsmFile::grf && in.operands[2].file==AsmFile::immediate &&
      in.operands[0].reg==in.operands[1].reg && in.operands[0].sub==in.operands[1].sub;
}

// Whether something else in a loop writes the pointer that `by` advances: then it is built anew, not moved along.
Result<bool> rebuilt(const AsmProgram& program, const std::vector<bool>& looped, const AsmInstruction& by) {
  ZERO_ASSIGN(pointer,asm_operand_bytes(by.operands[0],by.lanes,true));
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if (!looped[i] || &in==&by || advance(in) || in.base.starts_with("send") || in.operands.empty() ||
        in.operands[0].file!=AsmFile::grf) continue;
    ZERO_ASSIGN(written,asm_operand_bytes(in.operands[0],in.lanes,true));
    if (std::ranges::any_of(written,[&](uint32_t byte) { return std::ranges::binary_search(pointer,byte); })) return true;
  }
  return false;
}
}

Result<std::vector<Finding>> check_unroll(const AsmProgram& program, const AsmInfo&) {
  std::vector<Finding> findings;
  for (size_t j=0;j<program.code.size();++j) {
    const auto& jump=program.code[j];
    if ((jump.base!="jmpi" && jump.base!="while") || jump.operands.empty()) continue;
    const auto found=program.labels.find(jump.operands[0].text);
    if (found==program.labels.end() || found->second>j) continue;
    size_t work=0;
    bool one=true;
    for (size_t i=found->second;i<j;++i) {
      const auto& in=program.code[i];
      one=one && (i==found->second || !in.labelled) && in.base!="jmpi" && in.base!="goto";
      if (in.base!="cmp" && in.base!="sync" && in.base!="nop") ++work;
    }
    if (one && work && work<=kSmall)
      findings.push_back({program.code[found->second].line,"unroll",AsmLevel::report,
          std::format("a loop of {} instructions: unrolled, it counts and jumps less often",work),jump.line,{}});
  }
  return findings;
}

Result<std::vector<Finding>> check_edges(const AsmProgram& program, const AsmInfo&) {
  const auto looped=asm_in_loops(program);
  ZERO_ASSIGN(uses,asm_uses(program));
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    const auto message=asm_message(in);
    if (looped[i] && !in.predicate_flag.empty() && message && message->memory!=AsmMemory::tgm &&
        (message->store() || (message->load() && asm_result_read(program,uses,i))))
      findings.push_back({in.line,"edges",AsmLevel::report,
          "a predicated message in a loop: buffers padded to the block size need no edge test",0,{}});
  }
  return findings;
}

namespace {
// Whether the ways the lanes part to at the jump `at` hold a loop, which no predicate stands in for.
bool holds_loop(const AsmProgram& program, size_t at) {
  const auto target=[&](size_t i, size_t operand) -> std::optional<size_t> {
    const auto& operands=program.code[i].operands;
    if (operand>=operands.size()) return std::nullopt;
    const auto found=program.labels.find(operands[operand].text);
    if (found==program.labels.end()) return std::nullopt;
    return found->second;
  };
  auto end=target(at,0);
  if (!end) return false;
  for (size_t i=at+1;i<*end && i<program.code.size();++i) {
    // An else: its goto takes the lanes on this way further on.
    if (const auto further=target(i,1); program.code[i].base=="goto" && further && *further>*end) end=further;
    const auto& base=program.code[i].base;
    if (base!="goto" && base!="jmpi" && base!="while") continue;
    for (size_t operand=0;operand<2;++operand)
      if (const auto back=target(i,operand); back && *back>at && *back<=i) return true;
  }
  return false;
}

// Whether the jump at `at` takes its lanes past the jump back of a loop it is in: they leave that loop.
bool leaves_loop(const std::map<size_t,AsmLoop>& loops, const AsmProgram& program, size_t at) {
  const auto targets=asm_targets(program,at);
  return !targets.empty() && std::ranges::any_of(loops,[&](const auto& loop) {
    const auto& [header,found]=loop;
    return found.body.contains(at) && std::ranges::all_of(found.latches,[&](size_t latch) { return targets[0]>latch; });
  });
}
}

Result<std::vector<Finding>> check_diverge(const AsmProgram& program, const AsmInfo&) {
  const auto uniform=asm_uniform_guards(program);
  const auto loops=asm_loops(program);
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if (in.predicate_flag.empty() || uniform[i]) continue;
    const bool parts=in.base=="goto" || in.base=="if";
    const bool leaves=(in.base=="goto" && leaves_loop(loops,program,i)) ||
        in.base=="break" || in.base=="cont" || in.base=="while";
    if (leaves && in.lanes>1)
      findings.push_back({in.line,"diverge",AsmLevel::report,
          "lanes that leave this loop early idle until the last one is done",0,{}});
    else if (parts && !holds_loop(program,i))
      findings.push_back({in.line,"diverge",AsmLevel::report,
          "lanes that differ here run both paths: sel, min, max or a predicate for short pieces",0,{}});
  }
  return findings;
}

Result<std::vector<Finding>> check_stride(const AsmProgram& program, const AsmInfo&) {
  const auto looped=asm_in_loops(program);
  const auto used=addresses(program);
  std::vector<Finding> findings;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if (!looped[i] || !advance(in) || !used.contains(in.operands[0].reg)) continue;
    ZERO_ASSIGN(value,asm_lane_source(in.operands[2],{},1,4));
    if (!value.constant || *value.constant<kPage || (*value.constant&(*value.constant-1))) continue;
    ZERO_ASSIGN(anew,rebuilt(program,looped,in));
    // A report: what the other pointers read between two rounds is not followed.
    if (!anew)
      findings.push_back({in.line,"stride",AsmLevel::report,
          std::format("a global address moves {} bytes a round, a large power of two: rows that far apart share cache sets",
              *value.constant),0,{}});
  }
  // The same step made by shifting a counter into the address each round.
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if (!looped[i] || in.base!="shl" || in.operands.size()!=3 || in.operands[0].file!=AsmFile::grf ||
        in.operands[1].file!=AsmFile::grf || !used.contains(in.operands[0].reg)) continue;
    ZERO_ASSIGN(by,asm_lane_source(in.operands[2],{},1,4));
    if (in.operands[2].file!=AsmFile::immediate || !by.constant || *by.constant<0 || *by.constant>31) continue;
    for (size_t k=0;k<program.code.size();++k) {
      const auto& count=program.code[k];
      if (!looped[k] || !advance(count) || count.operands[0].reg!=in.operands[1].reg ||
          count.operands[0].sub!=in.operands[1].sub) continue;
      ZERO_ASSIGN(value,asm_lane_source(count.operands[2],{},1,4));
      if (!value.constant || *value.constant<=0) continue;
      const int64_t step=int64_t(*value.constant)<<*by.constant;
      if (step<kPage || (step&(step-1))) continue;
      ZERO_ASSIGN(anew,rebuilt(program,looped,count));
      if (!anew)
        findings.push_back({in.line,"stride",AsmLevel::report,std::format("a counter shifted into a global address moves "
            "it {} bytes a round, a large power of two: rows that far apart share cache sets",step),0,{}});
      break;
    }
  }
  return findings;
}
}
