#include "asm_graph.hpp"
#include <algorithm>

namespace zero {
namespace {
constexpr size_t kLeaves=6;                   // the truth table over more would not fit 64 bits
constexpr uint32_t kLogic=~0u;                // the first word of a logic value's key, no name's number
// The place of `leaf` in the sorted list.
uint32_t place(const std::vector<uint32_t>& leaves, uint32_t leaf) {
  return uint32_t(std::ranges::lower_bound(leaves,leaf)-leaves.begin());
}
}

// Input `value` of a logic node: a constant, the function it is, or with `whole` false a value of its own.
AsmGraph::Function AsmGraph::operand(uint32_t value, bool whole) const {
  if (name(value)=="const-byte|0") return {{},0};
  if (name(value)=="const-byte|255") return {{},1};
  if (const auto found=functions_.find(value);whole && found!=functions_.end()) return found->second;
  return {{value},2};
}

// A logic node is one function of the values that are no such functions themselves, over only those it depends on, in
// their numbers' order. So `and` and `and` are the `bfn` that does both, however they are bracketed.
uint32_t AsmGraph::logic(uint32_t n, Table& table) {
  const AsmNode& node=nodes_[n];
  std::vector<Function> inputs;
  std::vector<uint32_t> leaves;
  for (const bool whole:{true,false}) {
    inputs.clear();
    leaves.clear();
    for (const uint32_t input:node.in) {
      inputs.push_back(operand(values_[input],whole));
      leaves.insert(leaves.end(),inputs.back().leaves.begin(),inputs.back().leaves.end());
    }
    std::ranges::sort(leaves);
    leaves.erase(std::ranges::unique(leaves).begin(),leaves.end());
    if (leaves.size()<=kLeaves) break;
  }
  uint64_t bits=0;
  for (uint32_t row=0;row<(1u<<leaves.size());++row) {
    uint32_t index=0;
    for (size_t i=0;i<inputs.size();++i) {
      uint32_t of=0;
      for (size_t j=0;j<inputs[i].leaves.size();++j) of|=(row>>place(leaves,inputs[i].leaves[j])&1)<<j;
      index|=uint32_t(inputs[i].table>>of&1)<<i;
    }
    bits|=uint64_t(node.table>>index&1)<<row;
  }
  // Leaves that the function does not depend on go.
  for (size_t at=leaves.size();at-->0;) {
    const uint32_t rows=1u<<leaves.size(), bit=1u<<at;
    bool used=false;
    for (uint32_t row=0;row<rows && !used;++row) used=(bits>>row&1)!=(bits>>(row^bit)&1);
    if (used) continue;
    uint64_t fewer=0;
    for (uint32_t row=0,next=0;row<rows;++row)
      if (!(row&bit)) fewer|=(bits>>row&1)<<next++;
    bits=fewer;
    leaves.erase(leaves.begin()+std::ptrdiff_t(at));
  }
  if (leaves.size()==1 && bits==2) return leaves[0];
  std::vector<uint32_t> key{kLogic,node.name,uint32_t(bits),uint32_t(bits>>32)};
  key.insert(key.end(),leaves.begin(),leaves.end());
  const uint32_t value=table.try_emplace(std::move(key),n).first->second;
  if (value==n) functions_[n]={std::move(leaves),bits};
  return value;
}
}
