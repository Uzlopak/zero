#include "asm_loops.hpp"
#include <algorithm>
#include <array>
#include <cstddef>
#include <string>
#include <unordered_map>

namespace zero {
namespace {
bool space(char c) { return c==' ' || c=='\t' || c=='\r'; }
std::string_view word(std::string_view& s) {
  while (!s.empty() && space(s.front())) s.remove_prefix(1);
  const auto end=size_t(std::ranges::find_if(s,space)-s.begin());
  const auto w=s.substr(0,end);
  s.remove_prefix(end);
  return w;
}
// A run of lines entered at the top and left at the bottom.
struct Block {
  size_t first=0, last=0;
  bool falls=true;
  std::vector<std::string_view> targets;
  std::vector<size_t> next;
};
}

std::vector<bool> lines_in_loops(std::string_view assembly) {
  std::vector<Block> blocks(1);
  std::unordered_map<std::string_view,size_t> labels;
  size_t lines=0;
  for (;!assembly.empty();++lines) {
    const size_t end=std::min(assembly.find('\n'),assembly.size());
    auto text=assembly.substr(0,end);
    assembly.remove_prefix(std::min(end+1,assembly.size()));
    text=text.substr(0,text.find("//"));
    while (!text.empty() && space(text.back())) text.remove_suffix(1);
    auto rest=text;
    auto op=word(rest);
    if (op.ends_with(':') && rest.empty()) {
      if (lines>blocks.back().first) blocks.push_back({lines,lines,true,{},{}});
      labels.emplace(op.substr(0,op.size()-1),blocks.size()-1);
    }
    // `(W)` alone is no predicate.
    bool predicated=false;
    if (op.starts_with('(')) { predicated=op!="(W)"; op=word(rest); }
    blocks.back().last=lines;
    const auto base=op.substr(0,op.find('.'));
    const bool jump=std::ranges::contains(std::array<std::string_view,14>{"jmpi","goto","join","if","else","endif","break","cont","while",
        "call","calla","ret","brc","brd"},base);
    const bool stops=text.find("{EOT")!=text.npos;
    if (!jump && !stops) continue;
    if (jump)
      for (auto operand=word(rest);!operand.empty();operand=word(rest)) blocks.back().targets.push_back(operand);
    blocks.back().falls=!stops && !(base=="jmpi" && !predicated) && base!="ret";
    blocks.push_back({lines+1,lines+1,true,{},{}});
  }
  for (size_t i=0;i<blocks.size();++i) {
    auto& b=blocks[i];
    if (b.falls && i+1<blocks.size()) b.next.push_back(i+1);
    for (const auto target:b.targets)
      if (const auto found=labels.find(target);found!=labels.end()) b.next.push_back(found->second);
  }
  std::vector<bool> result(lines);
  for (size_t start=0;start<blocks.size();++start) {
    std::vector<bool> seen(blocks.size());
    auto open=blocks[start].next;
    bool returns=false;
    while (!open.empty() && !returns) {
      const size_t at=open.back();
      open.pop_back();
      returns=at==start;
      if (seen[at]) continue;
      seen[at]=true;
      open.insert(open.end(),blocks[at].next.begin(),blocks[at].next.end());
    }
    if (returns)
      for (size_t line=blocks[start].first;line<=blocks[start].last && line<lines;++line) result[line]=true;
  }
  return result;
}
}
