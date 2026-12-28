#include "check_renamed.hpp"
#include "asm_values.hpp"
#include <algorithm>
#include <array>
#include <format>
#include <set>

namespace zero {
namespace {
struct Side {
  const AsmProgram& program;
  std::vector<AsmUse> uses;
  std::vector<size_t> kept;   // the instructions with an effect
  std::vector<size_t> id;     // of each instruction its place in `kept`; kAsmNoEffect for those that only compute
  std::vector<bool> copy;
};

bool plain_copy(const AsmInstruction& in, const AsmUse& use) {
  if (in.base!="mov" || in.operands.size()!=2 || !in.predicate_flag.empty() || !in.flag.empty() || in.has_tag("AccWrEn"))
    return false;
  const AsmOperand &to=in.operands[0], &from=in.operands[1];
  return to.file==AsmFile::grf && from.file==AsmFile::grf && to.type==from.type && !to.indirect && !from.indirect &&
      !to.modifier && !from.modifier && use.reads.size()==1 && use.reads[0].slots.size()==use.writes.size();
}

// Messages, jumps, `dpas`, barriers, and what touches a special register or goes through a0.
bool has_effect(const AsmInstruction& in) {
  constexpr std::array<std::string_view,15> kJumps{"jmpi","goto","join","while","if","else","endif","illegal","ret",
      "call","calla","halt","break","cont","brc"};
  constexpr std::array<std::string_view,3> kWaits{"sync.nop","sync.allrd","sync.allwr"};
  if (in.base.starts_with("send") || in.base.starts_with("dpas") || std::ranges::contains(kJumps,in.base)) return true;
  if (in.base=="sync") return !std::ranges::contains(kWaits,in.opcode);
  return std::ranges::any_of(in.operands,[](const AsmOperand& o) { return o.indirect || o.file==AsmFile::special; });
}

Result<Side> side_of(const AsmProgram& program) {
  Side side{program,{},{},{},{}};
  ZERO_ASSIGN(uses,asm_uses(program));
  side.uses=std::move(uses);
  for (size_t i=0;i<program.code.size();++i) {
    const bool effect=has_effect(program.code[i]);
    side.copy.push_back(!effect && plain_copy(program.code[i],side.uses[i]));
    side.id.push_back(effect ? side.kept.size() : kAsmNoEffect);
    if (effect) side.kept.push_back(i);
  }
  return side;
}

// An effect's line but its register numbers. A label is the effect it leads to.
std::string shape(const Side& side, size_t i) {
  const AsmInstruction& in=side.program.code[i];
  std::string out=asm_shape(in);
  std::string predicate(in.predicate);
  if (const size_t at=predicate.find(in.predicate_flag);!in.predicate_flag.empty() && at!=predicate.npos)
    predicate.erase(at,in.predicate_flag.size());
  out+="|"+predicate;
  for (const AsmOperand& o:in.operands) {
    if (o.file!=AsmFile::label) continue;
    const auto found=side.program.labels.find(o.text);
    if (found!=side.program.labels.end())
      out+="|"+std::to_string(std::ranges::lower_bound(side.kept,found->second)-side.kept.begin());
  }
  return out;
}

// Where the value of a node comes from, in words.
void origins(const AsmGraph& graph, uint32_t n, std::set<uint32_t>& seen, std::set<std::string>& out) {
  if (!seen.insert(n).second) return;
  const AsmNode& node=graph.node(n);
  const std::string& name=graph.name(n);
  if (node.kind==AsmNodeKind::phi || node.kind==AsmNodeKind::either) {
    // The first input of a choice by a predicate is its flag.
    for (size_t k=name.starts_with("if|") ? 1 : 0;k<node.in.size();++k) origins(graph,node.in[k],seen,out);
  } else if (name.starts_with("start|")) {
    out.insert(std::format("what r{} held at the start",std::stoul(name.substr(6))/kRegisterBytes));
  } else out.insert(std::format("what line {} wrote",node.line));
}

std::string wrote(const AsmGraph& graph, uint32_t n) {
  std::set<uint32_t> seen;
  std::set<std::string> found;
  origins(graph,n,seen,found);
  std::string out;
  for (const auto& one:found) out+=(out.empty() ? "" : " or ")+one;
  return out;
}
}

Result<RenameReport> check_renamed(const AsmProgram& before, const AsmProgram& after) {
  ZERO_ASSIGN(a,side_of(before));
  ZERO_ASSIGN(b,side_of(after));
  if (a.kept.size()!=b.kept.size())
    return failure(std::format("{} messages, jumps and other effects, {} before",b.kept.size(),a.kept.size()));
  RenameReport report;
  report.effects=a.kept.size();
  report.copies_before=size_t(std::ranges::count(a.copy,true));
  report.copies_after=size_t(std::ranges::count(b.copy,true));
  for (size_t k=0;k<a.kept.size();++k)
    if (shape(a,a.kept[k])!=shape(b,b.kept[k]))
      return failure(std::format("line {} is not line {} before under other registers",after.code[b.kept[k]].line,
          before.code[a.kept[k]].line));
  AsmGraph graph;   // one for both, so that their values compare
  ZERO_ASSIGN(then,asm_source_values({before,a.uses,a.id,a.copy},a.kept.size(),graph));
  ZERO_ASSIGN(now,asm_source_values({after,b.uses,b.id,b.copy},b.kept.size(),graph));
  ZERO_CHECK(graph.number());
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
      const auto differ=std::ranges::mismatch(had->second,has,{},
          [&](uint32_t n) { return graph.value(n); },[&](uint32_t n) { return graph.value(n); });
      if (differ.in1==had->second.end()) continue;
      const std::string name=operand==kReadGuard ? "the predicate's flag" : operand==kReadImplicit ? "an unnamed source" :
          std::format("source {} (r{})",operand,y.operands[operand].reg);
      const std::string is=wrote(graph,*differ.in2), was=wrote(graph,*differ.in1);
      report.findings.push_back({y.line,"renamed",AsmLevel::error,is==was ? std::format("{} has another part of {} than before",name,is) :
          std::format("{} has {}; before, {}",name,is,was),x.line,{}});
    }
  }
  std::ranges::stable_sort(report.findings,{},&Finding::line);
  return report;
}
}
