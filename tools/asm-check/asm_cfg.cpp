#include "asm_cfg.hpp"
#include <algorithm>
#include <array>

namespace zero {
namespace {
bool branch(std::string_view base) {
  constexpr std::array<std::string_view,16> kBranches{"jmpi","goto","join","if","else","endif","while","break","cont","call","calla",
      "ret","brd","brc","halt","switchj"};
  return std::ranges::contains(kBranches,base);
}
}

std::vector<size_t> asm_targets(const AsmProgram& program, size_t at) {
  const auto& in=program.code[at];
  std::vector<size_t> to;
  if (branch(in.base))
    for (const auto& operand:in.operands)
      if (operand.file==AsmFile::label)
        if (const auto found=program.labels.find(operand.text);found!=program.labels.end() && found->second<program.code.size())
          to.push_back(found->second);
  return to;
}

std::vector<size_t> asm_successors(const AsmProgram& program, size_t at) {
  const auto& in=program.code[at];
  if (in.base.starts_with("send") && in.has_tag("EOT")) return {};
  const bool runs_on=in.base=="join" && at<program.may_arrive_empty.size() && !program.may_arrive_empty[at];
  std::vector<size_t> next=runs_on ? std::vector<size_t>{} : asm_targets(program,at);
  const bool leaves=in.base=="jmpi" && in.predicate_flag.empty() && !next.empty();
  if (!leaves && at+1<program.code.size()) next.push_back(at+1);
  return next;
}

std::vector<size_t> asm_lane_successors(const AsmProgram& program, size_t at) {
  const auto& in=program.code[at];
  const bool jumps=in.base=="goto" && in.operands.size()==2;
  if (!jumps && in.base!="join") return asm_successors(program,at);
  std::vector<size_t> next;
  if (jumps)
    if (const auto found=program.labels.find(in.operands[1].text);found!=program.labels.end() && found->second<program.code.size())
      next.push_back(found->second);
  const bool leaves=jumps && in.predicate_flag.empty() && !next.empty();
  if (!leaves && at+1<program.code.size()) next.push_back(at+1);
  return next;
}

bool asm_straight(const AsmProgram& program, size_t from, size_t to) {
  if (from>=to) return false;
  for (size_t i=from+1;i<=to;++i) if (program.code[i].labelled) return false;
  for (size_t i=from+1;i<to;++i) if (branch(program.code[i].base)) return false;
  return true;
}

std::map<size_t,std::set<size_t>> asm_control_dependence(const AsmProgram& program, const std::vector<size_t>& reached,
    AsmSuccessors successors) {
  const size_t end=program.code.size(), words=end/64+1;
  using Mask=std::vector<uint64_t>;
  const auto bit=[](const Mask& m, size_t i) { return (m[i/64]>>(i%64))&1; };
  std::map<size_t,std::vector<size_t>> next;
  std::vector<Mask> pdom(end+1,Mask(words,~uint64_t(0)));
  pdom[end].assign(words,0);
  pdom[end][end/64]|=uint64_t(1)<<(end%64);
  for (const size_t i:reached) {
    next[i]=successors(program,i);
    if (next[i].empty()) next[i]={end};
  }
  for (bool changed=true;changed;) {
    changed=false;
    for (auto at=reached.rbegin();at!=reached.rend();++at) {
      Mask meet(words,~uint64_t(0));
      for (const size_t n:next[*at]) for (size_t w=0;w<words;++w) meet[w]&=pdom[n][w];
      meet[*at/64]|=uint64_t(1)<<(*at%64);
      if (meet!=pdom[*at]) { pdom[*at]=std::move(meet); changed=true; }
    }
  }
  std::map<size_t,std::set<size_t>> depends;
  for (const size_t branch:reached) {
    auto ways=next[branch];
    std::ranges::sort(ways);
    if (std::ranges::unique(ways).begin()-ways.begin()<2) continue;
    for (const size_t n:next[branch])
      for (const size_t node:reached)
        if (bit(pdom[n],node) && (node==branch || !bit(pdom[branch],node))) depends[node].insert(branch);
  }
  return depends;
}

std::map<size_t,AsmLoop> asm_loops(const AsmProgram& program) {
  std::vector<std::vector<size_t>> next(program.code.size()), before(program.code.size());
  for (size_t i=0;i<next.size();++i) {
    next[i]=asm_successors(program,i);
    for (const size_t s:next[i]) if (s<next.size()) before[s].push_back(i);
  }
  std::map<size_t,AsmLoop> loops;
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

std::vector<bool> asm_in_loops(const AsmProgram& program) {
  const size_t size=program.code.size();
  // Blocks begin at a label and behind a branch or the end.
  std::vector<size_t> starts, block(size);
  for (size_t i=0;i<size;++i) {
    const auto* before=i ? &program.code[i-1] : nullptr;
    if (!before || program.code[i].labelled || branch(before->base) || before->has_tag("EOT")) starts.push_back(i);
    block[i]=starts.size()-1;
  }
  std::vector<std::vector<size_t>> next(starts.size());
  for (size_t b=0;b<starts.size();++b) {
    const size_t last=(b+1<starts.size() ? starts[b+1] : size)-1;
    for (const size_t i:asm_successors(program,last)) next[b].push_back(block[i]);
  }
  std::vector<bool> cyclic(starts.size()), result(size);
  for (size_t start=0;start<starts.size();++start) {
    std::vector<bool> seen(starts.size());
    auto open=next[start];
    while (!open.empty() && !cyclic[start]) {
      const size_t at=open.back();
      open.pop_back();
      cyclic[start]=at==start;
      if (seen[at]) continue;
      seen[at]=true;
      open.insert(open.end(),next[at].begin(),next[at].end());
    }
  }
  for (size_t i=0;i<size;++i) result[i]=cyclic[block[i]];
  return result;
}
}
