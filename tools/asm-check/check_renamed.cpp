#include "check_renamed.hpp"
#include "asm_values.hpp"
#include <algorithm>
#include <array>
#include <format>
#include <map>

namespace zero {
namespace {
struct Side {
  const AsmProgram& program;
  std::vector<AsmUse> uses;
  std::vector<size_t> kept;   // the matched instructions
  std::vector<size_t> id;     // of each instruction its place in `kept`; kAsmUnmatched for copies and waits
  std::vector<bool> copy;
};

bool plain_copy(const AsmInstruction& in, const AsmUse& use) {
  if (in.base!="mov" || in.operands.size()!=2 || !in.predicate_flag.empty() || !in.flag.empty() || in.has_tag("AccWrEn"))
    return false;
  const AsmOperand &to=in.operands[0], &from=in.operands[1];
  return to.file==AsmFile::grf && from.file==AsmFile::grf && to.type==from.type && !to.indirect && !from.indirect &&
      !to.modifier && !from.modifier && use.reads.size()==1 && use.reads[0].slots.size()==use.writes.size();
}

Result<Side> side_of(const AsmProgram& program) {
  Side side{program,{},{},{},{}};
  ZERO_ASSIGN(uses,asm_uses(program));
  side.uses=std::move(uses);
  constexpr std::array<std::string_view,4> kWaits{"sync.nop","sync.allrd","sync.allwr","nop"};
  for (size_t i=0;i<program.code.size();++i) {
    const bool copy=plain_copy(program.code[i],side.uses[i]);
    const bool matched=!copy && !std::ranges::contains(kWaits,program.code[i].opcode);
    side.copy.push_back(copy);
    side.id.push_back(matched ? side.kept.size() : kAsmUnmatched);
    if (matched) side.kept.push_back(i);
  }
  return side;
}

// The matched instructions that write a constant, each mapped to the first that writes the same one.
std::vector<size_t> constants(const Side& side) {
  std::vector<size_t> constant(side.program.code.size(),kAsmUnmatched);
  std::map<std::string,size_t> first;
  for (const size_t i:side.kept) {
    const AsmInstruction& in=side.program.code[i];
    if (in.base!="mov" || in.operands.size()!=2 || !in.predicate_flag.empty() || !in.flag.empty()) continue;
    const AsmOperand &to=in.operands[0], &from=in.operands[1];
    // A vector immediate gives its lanes different values.
    if (to.file!=AsmFile::grf || to.indirect || from.file!=AsmFile::immediate || from.type=="v" || from.type=="uv" ||
        from.type=="vf") continue;
    constant[i]=first.try_emplace(std::format("{}|{}",to.type,from.text),side.id[i]).first->second;
  }
  return constant;
}

// Everything of a line but its register numbers, waits and tokens. A label is the matched instruction it leads to.
std::string shape(const Side& side, size_t i) {
  const AsmInstruction& in=side.program.code[i];
  std::string predicate(in.predicate);
  if (const size_t at=predicate.find(in.predicate_flag);!in.predicate_flag.empty() && at!=predicate.npos)
    predicate.erase(at,in.predicate_flag.size());
  std::string out=std::format("{}|{}|{}|{}|{}{}",predicate,in.opcode,in.lanes,in.condition,in.has_tag("EOT"),in.has_tag("AccWrEn"));
  for (const AsmOperand& o:in.operands) {
    out+=std::format("|{},{},{},{},{}",int(o.file),o.indirect,o.modifier ? o.modifier : ' ',o.type,o.region);
    if (o.indirect || o.file==AsmFile::immediate || o.file==AsmFile::special || o.file==AsmFile::null) out+=o.text;
    if (o.file!=AsmFile::label) continue;
    const auto found=side.program.labels.find(o.text);
    if (found!=side.program.labels.end())
      out+=std::to_string(std::ranges::lower_bound(side.kept,found->second)-side.kept.begin());
  }
  return out;
}

bool renamed(const AsmInstruction& a, const AsmInstruction& b) {
  if (a.predicate_flag!=b.predicate_flag || a.flag!=b.flag) return true;
  for (size_t o=0;o<a.operands.size();++o)
    if (a.operands[o].reg!=b.operands[o].reg || a.operands[o].sub!=b.operands[o].sub) return true;
  return false;
}

std::string wrote(const Side& side, const std::vector<uint64_t>& found) {
  std::string out;
  for (const uint64_t v:found) {
    const std::string one=v&kAsmStart ? std::format("what r{} held at the start",(v&(kAsmStart-1))/32)
                                      : std::format("what line {} wrote",side.program.code[side.kept[size_t(v>>16)]].line);
    if (out.find(one)==out.npos) out+=(out.empty() ? "" : " or ")+one;
  }
  return out;
}
}

Result<RenameReport> check_renamed(const AsmProgram& before, const AsmProgram& after) {
  ZERO_ASSIGN(a,side_of(before));
  ZERO_ASSIGN(b,side_of(after));
  if (a.kept.size()!=b.kept.size())
    return failure(std::format("{} instructions beside plain copies and waits, {} before",b.kept.size(),a.kept.size()));
  RenameReport report;
  report.copies_before=size_t(std::ranges::count(a.copy,true));
  report.copies_after=size_t(std::ranges::count(b.copy,true));
  for (size_t k=0;k<a.kept.size();++k) {
    const AsmInstruction &x=before.code[a.kept[k]], &y=after.code[b.kept[k]];
    if (shape(a,a.kept[k])!=shape(b,b.kept[k]))
      return failure(std::format("line {} is not line {} before under other registers",y.line,x.line));
    report.renamed+=renamed(x,y);
  }
  AsmValueSets sets;   // one for both, so that their numbers compare
  const auto then=asm_source_values({before,a.uses,a.id,a.copy,constants(a)},a.kept.size(),sets);
  const auto now=asm_source_values({after,b.uses,b.id,b.copy,constants(b)},b.kept.size(),sets);
  for (size_t k=0;k<a.kept.size();++k) {
    const AsmInstruction &x=before.code[a.kept[k]], &y=after.code[b.kept[k]];
    if (b.uses[b.kept[k]].unknown)
      report.findings.push_back({y.line,"renamed",AsmLevel::warning,
          "names registers through a0: what goes through them is not compared",x.line,{}});
    for (const auto& [operand,has]:now[k]) {
      const auto had=then[k].find(operand);
      if (had==then[k].end() || had->second.size()!=has.size())
        return failure(std::format("line {}: a source of another width than before",y.line));
      ++report.compared;
      const auto differ=std::ranges::mismatch(had->second,has);
      if (differ.in1==had->second.end()) continue;
      const std::string name=operand==kReadGuard ? "the predicate's flag" : operand==kReadImplicit ? "an unnamed source" :
          std::format("source {} (r{})",operand,y.operands[operand].reg);
      const std::string is=wrote(b,sets.values(*differ.in2)), was=wrote(a,sets.values(*differ.in1));
      report.findings.push_back({y.line,"renamed",AsmLevel::error,is==was ? std::format("{} has another part of {} than before",name,is) :
          std::format("{} has {}; before, {}",name,is,was),x.line,{}});
    }
  }
  std::ranges::stable_sort(report.findings,{},&Finding::line);
  return report;
}
}
